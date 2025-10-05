class ApplicationController < ActionController::API
  include JsonWebToken

  before_action :authorization
  before_action :authentication

  API_FIXED_TOKEN = ENV['API_TOKEN'].freeze

  private

  def authorization
    header = request.headers["X-API-Key"]
    token = header.split(" ").last if header
    
    return render json: {message: "API Token not found"}, status: :forbidden if token.nil?
    valid_token = ActiveSupport::SecurityUtils.secure_compare(
      ::Digest::SHA256.hexdigest(token),
      ::Digest::SHA256.hexdigest(API_FIXED_TOKEN)
    )
    return render json: {message: "Invalid API Token"}, status: :forbidden unless valid_token
  end
    
  def authentication
    header = request.headers['Authentication']
    header = header.split(' ').last if header

    decoded = jwt_decode(header)
  rescue => e
    return render json: {message: "Invalid Token"}, status: :unauthorized
  else
    @current_user = User.find(decoded[:user_id])
    return render json: {message: "Token has expired"}, status: :unauthorized if @current_user.nil?
  end
end
