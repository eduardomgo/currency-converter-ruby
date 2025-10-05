module AuthHelper
  def set_authorization()
    request.headers.merge!(api_key_header)
  end

  def api_key_header(value = ENV.fetch('API_TOKEN', 'test-api-token'))
    { 'X-API-Key' => value }
  end

  def bearer_token_for(user)
    token = JsonWebToken.encode(user_id: user.id)
    "Bearer #{token}"
  end

  def authentication_headers_for(user)
    api_key_header.merge('Authentication' => bearer_token_for(user))
  end
end
