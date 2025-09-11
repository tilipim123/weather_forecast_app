require "faraday"

module Weather
  class ApiClient
    BASE_URL = "https://api.openweathermap.org/data/2.5/weather".freeze

    class WeatherApiError < StandardError; end
    class InvalidApiKeyError < WeatherApiError; end
    class LocationNotFoundError < WeatherApiError; end

    def initialize(api_key = nil)
      @api_key = api_key || ENV["OPENWEATHER_API_KEY"]
      validate_api_key!
    end

    def fetch_by_zipcode(zipcode, country_code = "US")
      response = connection.get do |req|
        req.params = build_zipcode_params(zipcode, country_code)
      end

      handle_response(response)
    end

    def fetch_by_coordinates(latitude, longitude)
      response = connection.get do |req|
        req.params = build_coordinates_params(latitude, longitude)
      end

      handle_response(response)
    end

    private

    def validate_api_key!
      raise InvalidApiKeyError, "OpenWeatherMap API key not configured" if @api_key.blank?
    end

    def build_zipcode_params(zipcode, country_code)
      {
        zip: "#{zipcode},#{country_code}",
        appid: @api_key,
        units: "metric"
      }
    end

    def build_coordinates_params(latitude, longitude)
      {
        lat: latitude,
        lon: longitude,
        appid: @api_key,
        units: "metric"
      }
    end

    def handle_response(response)
      case response.status
      when 200
        JSON.parse(response.body)
      when 401
        raise InvalidApiKeyError, "Invalid API key"
      when 404
        raise LocationNotFoundError, "Location not found"
      when 429
        raise WeatherApiError, "API rate limit exceeded"
      else
        raise WeatherApiError, "API returned status #{response.status}: #{response.body}"
      end
    end

    def connection
      @connection ||= Faraday.new(BASE_URL) do |conn|
        conn.request :url_encoded
        conn.adapter Faraday.default_adapter
        conn.options.timeout = 10
        conn.options.open_timeout = 5
      end
    end
  end
end
