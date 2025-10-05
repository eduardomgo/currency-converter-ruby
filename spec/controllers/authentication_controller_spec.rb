require 'rails_helper'

RSpec.describe AuthenticationController, type: :controller do
  describe "POST #create" do
    let(:user) { User.create!(email: "e@example.com", password: "123123") }
    it "authenticates the user and returns a token" do
      request.headers.merge!(api_key_header)
      post :create, params: { email: user.email, password: "123123" }
      expect(response).to have_http_status(:ok)
      json_response = JSON.parse(response.body)
      expect(json_response).to have_key("token")
      expect(json_response["email"]).to eq(user.email)
    end
  end
end
