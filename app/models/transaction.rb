class Transaction < ApplicationRecord
  self.primary_key = 'transaction_id'
  belongs_to :user

  before_validation :convert_value, on: :create
  
  AVAILABLE_CURRENCIES = %w[BRL USD EUR JPY].freeze
  validates :from_currency, :to_currency, :from_value, presence: true
  validates :from_value, numericality: { greater_than: 0 }

  def convert_value
    errors.add(:from_currency) unless AVAILABLE_CURRENCIES.include?(self.from_currency)
    errors.add(:to_currency) unless AVAILABLE_CURRENCIES.include?(self.to_currency)
    return if errors.any?

    self.rate = CurrencyApiService.get_latest_exchage_rates(self.from_currency, self.to_currency)
    self.to_value = self.from_value * self.rate if self.rate.is_a?(Numeric)
    errors.add(:base, "Currency conversion failed") unless self.to_value
  end
end
