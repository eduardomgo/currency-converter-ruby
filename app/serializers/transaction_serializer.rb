class TransactionSerializer < ActiveModel::Serializer
  attributes :transaction_id, :user_id, :from_currency, :to_currency, :from_value, :to_value, :rate, :timestamp

  def timestamp
    object.created_at.iso8601
  end
end