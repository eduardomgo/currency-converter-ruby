class CreateTransactions < ActiveRecord::Migration[8.0]
  def change
    create_table :transactions, primary_key: :transaction_id do |t|
      t.references :user, null: false, foreign_key: true
      t.string :from_currency
      t.string :to_currency
      t.decimal :from_value, precision: 30, scale: 2
      t.decimal :to_value, precision: 30, scale: 2
      t.decimal :rate, precision: 30, scale: 4

      t.timestamps
    end
  end
end
