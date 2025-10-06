FactoryBot.define do
  factory :transaction do
    association :user
    from_currency { 'USD' }
    to_currency   { 'BRL' }
    from_value    { 10.00 }
  end
end
