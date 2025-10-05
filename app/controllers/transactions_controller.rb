class TransactionsController < ApplicationController
  def index
    return render json: { error: 'user_id param is required' }, status: :bad_request unless params[:user_id].present?
    @transactions = Transaction.where(user_id: params[:user_id]) 
    render json: @transactions
  end

  def create
    @transaction = Transaction.new(transaction_params)
    @transaction.user = @current_user
    if @transaction.save
      render json: @transaction, status: :created
    else
      render json: { errors: @transaction.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private
  def transaction_params
    params.require(:transaction).permit(:from_value, :from_currency, :to_currency)
  end
end