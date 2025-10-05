class AuthenticationController < ApplicationController
  skip_before_action :authentication, only: [:create]
  
  def create
    @user = User.find_by_email(params[:email])
  
    if @user&.authenticate(params[:password])
      token = jwt_encode(user_id: @user.id)
      render json: {email: @user.email, token: token}, status: :ok
    else
      render json: {message: "Invalid credentials."}, status: :unprocessable_entity
    end
  end
end