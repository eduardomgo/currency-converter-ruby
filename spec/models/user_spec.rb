require 'rails_helper'

RSpec.describe User, type: :model do
  describe 'associations' do
    it 'has many transactions' do
      assoc = described_class.reflect_on_association(:transactions)
      expect(assoc.macro).to eq(:has_many)
    end
  end

  describe 'validations' do
    it 'requires email' do
      user = described_class.new(password: '123456')
      expect(user).not_to be_valid
      expect(user.errors[:email]).to be_present
    end

    it 'requires unique email' do
      described_class.create!(email: 'test@example.com', password: '123456')
      dup = described_class.new(email: 'test@example.com', password: 'abcdef')
      expect(dup).not_to be_valid
      expect(dup.errors[:email]).to include('has already been taken')
    end

    it 'requires password with minimum length' do
      user = described_class.new(email: 'a@a.com', password: '123')
      user.validate
      expect(user.errors[:password]).to be_present
    end

    it 'is valid with correct attributes' do
      user = described_class.new(email: 'user@example.com', password: '123456')
      expect(user).to be_valid
    end
  end

  describe 'callbacks' do
    it 'downcases email before save' do
      user = described_class.create!(email: 'TEST@Example.COM', password: '123456')
      expect(user.reload.email).to eq('test@example.com')
    end
  end

  describe 'has_secure_password' do
    it 'authenticates with valid password' do
      user = described_class.create!(email: 'auth@example.com', password: 'password123')
      expect(user.authenticate('password123')).to eq(user)
    end

    it 'fails authentication with wrong password' do
      user = described_class.create!(email: 'auth2@example.com', password: 'password123')
      expect(user.authenticate('wrongpass')).to be_falsey
    end
  end
end
