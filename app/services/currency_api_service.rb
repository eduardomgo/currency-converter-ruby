class CurrencyApiService
  require 'net/http'
  require 'uri'
  require 'json'
  
  API_URL = 'https://api.currencyapi.com/v3/latest'.freeze
  AVAILABLE_CURRENCIES = %w[BRL USD EUR JPY].freeze
  API_KEY = ENV['CURRENCY_API_KEY'].freeze

  def self.request(path)
    url = URI(API_URL + path)

    http = Net::HTTP.new(url.host, url.port)
    http.use_ssl = true

    req = Net::HTTP::Get.new(url)
    req['apikey'] = API_KEY
    http.request(req)
  end

  def self.get_latest_exchage_rates(from_currency, to_currency)
    return {"error": "not available currency"} unless AVAILABLE_CURRENCIES.include?(from_currency) && AVAILABLE_CURRENCIES.include?(to_currency)
    begin
      response = request("?base_currency=#{from_currency}&currencies=#{to_currency}")
      data = JSON.parse(response.body)
      return data["data"][to_currency]["value"] if response.code.to_i == 200
    rescue => e
      {"error": e.message}
    end
  end
end