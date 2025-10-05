require "rails_helper"

RSpec.describe "Transactions", type: :request do
  # Helper rápido p/ JSON
  def json
    JSON.parse(response.body)
  end

  # Usuário atual (ajuste os campos conforme seu User)
  let!(:current_user) { User.create!(email: "user@example.com", password: "password") }
  let!(:other_user)   { User.create!(email: "other@example.com", password: "password") }

  before do
    # Ignora before_actions de autorização/autenticação e injeta @current_user
    allow_any_instance_of(ApplicationController).to receive(:authorization).and_return(true)
    allow_any_instance_of(ApplicationController).to receive(:authentication) do |controller|
      controller.instance_variable_set(:@current_user, current_user)
    end
  end

  describe "GET /transactions" do
    context "without user_id" do
      it "retorna 400 com mensagem de erro" do
        get "/transactions"
        expect(response).to have_http_status(:bad_request)
        expect(json).to eq("error" => "user_id param is required")
      end
    end

    context "with user_id" do
      let!(:t1) do
        Transaction.create!(
          user: current_user,
          from_currency: "USD", to_currency: "BRL",
          from_value: 10
        )
      end
      let!(:t2) do
        Transaction.create!(
          user: current_user,
          from_currency: "EUR", to_currency: "USD",
          from_value: 20
        )
      end
      let!(:t3) do
        Transaction.create!(
          user: other_user,
          from_currency: "USD", to_currency: "JPY",
          from_value: 5
        )
      end

      it "list transactions from informed user_id" do
        get "/transactions", params: { user_id: current_user.id }
        expect(response).to have_http_status(:ok)
        ids = json.map { |h| h["transaction_id"] }
        expect(ids).to contain_exactly(t1.transaction_id, t2.transaction_id)
        expect(ids).not_to include(t3.transaction_id)
      end
    end
  end

  describe "POST /transactions" do
    let(:valid_params) do
      {
        transaction: {
          from_value: "10.00",
          from_currency: "USD",
          to_currency: "BRL"
        }
      }
    end

    before do
      # Sucesso: retorna taxa numérica
      allow(CurrencyApiService).to receive(:get_latest_exchage_rates)
        .with("USD", "BRL").and_return(5.25)
    end

    it "create transaction with current user" do
      expect {
        post "/transactions", params: valid_params
      }.to change(Transaction, :count).by(1)

      expect(response).to have_http_status(:created)
      body = json
      tx = Transaction.find(body["transaction_id"])

      expect(tx.user_id).to eq(current_user.id)
      expect(tx.rate.to_f).to eq(5.25)
      expect(tx.to_value.to_f).to eq(52.5)

      # Confere payload retornado
      expect(body["user_id"]).to eq(current_user.id)
      expect(body["from_currency"]).to eq("USD")
      expect(body["to_currency"]).to eq("BRL")
      expect(body["from_value"].to_d).to eq(10.to_d)
      expect(body["to_value"].to_d).to eq(52.5.to_d)
      expect(body["rate"].to_d).to eq(5.25.to_d)
    end

    it "return 422 with invalid currency" do
      params = {
        transaction: { from_value: "10.00", from_currency: "XXX", to_currency: "YYY" }
      }

      # Não deve sequer chamar o serviço quando moedas inválidas
      expect(CurrencyApiService).not_to receive(:get_latest_exchage_rates)

      expect {
        post "/transactions", params: params
      }.not_to change(Transaction, :count)

      expect(response).to have_http_status(:unprocessable_entity)
      # Mensagens padrão do ActiveModel: "From currency is invalid", "To currency is invalid"
      expect(json["errors"].join(" ")).to match(/from currency/i)
      expect(json["errors"].join(" ")).to match(/to currency/i)
    end

    it "return 422 when service fails to recover rate" do
      allow(CurrencyApiService).to receive(:get_latest_exchage_rates)
        .with("USD", "BRL").and_return(nil)

      expect {
        post "/transactions", params: valid_params
      }.not_to change(Transaction, :count)

      expect(response).to have_http_status(:unprocessable_entity)
      expect(json["errors"].join(" ")).to match(/Currency conversion failed/i)
    end
  end
end
