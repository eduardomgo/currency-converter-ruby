require 'rails_helper'

RSpec.describe Transaction, type: :model do
  let(:user) { User.create!(email: 'test@example.com', password: '123456') }

  it 'belongs to user' do
    assoc = described_class.reflect_on_association(:user)
    expect(assoc.macro).to eq(:belongs_to)
  end

  it 'requires from_currency, to_currency and from_value' do
    tx = described_class.new(user: user)
    expect(tx).not_to be_valid
    expect(tx.errors[:from_currency]).to be_present
    expect(tx.errors[:to_currency]).to be_present
    expect(tx.errors[:from_value]).to be_present
  end

  it 'requires from_value to be > 0' do
    tx = described_class.new(user: user, from_currency: 'USD', to_currency: 'BRL', from_value: 0)
    tx.validate
    expect(tx.errors[:from_value]).to be_present
  end

  it 'defines correct available currencies' do
    expect(described_class::AVAILABLE_CURRENCIES).to eq(%w[BRL USD EUR JPY])
  end

  describe '#convert_value' do
    it 'adds error for unsupported currencies' do
      tx = described_class.new(user: user, from_currency: 'AAA', to_currency: 'BRL', from_value: 10)
      tx.validate
      expect(tx.errors[:from_currency]).to be_present
      expect(tx.errors[:to_currency]).to be_empty
    end

    it 'calls CurrencyApiService when currencies are valid' do
      tx = described_class.new(user: user, from_currency: 'USD', to_currency: 'BRL', from_value: 10)
      expect(CurrencyApiService).to receive(:get_latest_exchage_rates).and_return(5.0)
      tx.validate
      expect(tx.rate).to eq(5.0)
      expect(tx.to_value).to eq(50.0)
    end

    it 'adds base error when conversion fails' do
      allow(CurrencyApiService).to receive(:get_latest_exchage_rates).and_return(nil)
      tx = described_class.new(user: user, from_currency: 'USD', to_currency: 'EUR', from_value: 10)
      tx.validate
      expect(tx.errors[:base]).to include('Currency conversion failed')
    end
  end

  it 'executes convert_value before validation on create only' do
    tx = described_class.new(user: user, from_currency: 'USD', to_currency: 'BRL', from_value: 10)
    expect(tx).to receive(:convert_value).and_call_original
    allow(CurrencyApiService).to receive(:get_latest_exchage_rates).and_return(4.0)
    tx.valid?

    persisted = described_class.create!(user: user, from_currency: 'USD', to_currency: 'BRL', from_value: 10, rate: 4.0, to_value: 40.0)
    expect(persisted).not_to receive(:convert_value)
    persisted.update!(from_value: 20)
  end

  it 'saves correctly when everything is valid' do
    allow(CurrencyApiService).to receive(:get_latest_exchage_rates).and_return(4.0)
    tx = described_class.create(user: user, from_currency: 'USD', to_currency: 'BRL', from_value: 10)
    expect(tx.persisted?).to be true
    expect(tx.to_value).to eq(40.0)
  end
end
