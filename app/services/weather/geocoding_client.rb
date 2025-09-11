require "faraday"

module Weather
  class GeocodingClient
    BASE_URL = "https://nominatim.openstreetmap.org".freeze

    class GeocodingError < StandardError; end

    def geocode_address(address)
      response = search_connection.get do |req|
        req.params = build_search_params(address)
        req.headers["User-Agent"] = user_agent
      end

      process_geocoding_response(response, address)
    end

    def reverse_geocode(latitude, longitude)
      response = reverse_connection.get do |req|
        req.params = build_reverse_params(latitude, longitude)
        req.headers["User-Agent"] = user_agent
      end

      process_reverse_geocoding_response(response, latitude, longitude)
    end

    private

    def build_search_params(address)
      {
        q: address,
        format: "json",
        limit: 1,
        addressdetails: 1
      }
    end

    def build_reverse_params(latitude, longitude)
      {
        lat: latitude,
        lon: longitude,
        format: "json",
        addressdetails: 1
      }
    end

    def process_geocoding_response(response, address)
      raise GeocodingError, "Request failed: #{response.status}" unless response.success?

      data = parse_json_response(response.body)
      return nil if data.blank?

      build_location_data(data.first)
    rescue JSON::ParserError => e
      Rails.logger.error "Failed to parse geocoding response: #{e.message}"
      raise GeocodingError, "Invalid response from geocoding service"
    end

    def process_reverse_geocoding_response(response, latitude, longitude)
      raise GeocodingError, "Request failed: #{response.status}" unless response.success?

      data = parse_json_response(response.body)
      return nil if data.blank?

      build_reverse_location_data(data)
    rescue JSON::ParserError => e
      Rails.logger.error "Failed to parse reverse geocoding response: #{e.message}"
      raise GeocodingError, "Invalid response from reverse geocoding service"
    end

    def build_location_data(result)
      {
        latitude: result["lat"].to_f,
        longitude: result["lon"].to_f,
        formatted_address: result["display_name"],
        postal_code: extract_postal_code(result),
        country_code: extract_country_code(result)
      }
    end

    def build_reverse_location_data(data)
      {
        formatted_address: data["display_name"],
        postal_code: extract_postal_code(data),
        country_code: extract_country_code(data)
      }
    end

    def extract_postal_code(result)
      address = result["address"] || {}
      address["postcode"] || address["postal_code"]
    end

    def extract_country_code(result)
      address = result["address"] || {}
      country_code = address["country_code"]
      country_code&.upcase || "US"
    end

    def parse_json_response(body)
      JSON.parse(body)
    end

    def user_agent
      "WeatherForecastApp/2.0"
    end

    def search_connection
      @search_connection ||= build_connection("/search")
    end

    def reverse_connection
      @reverse_connection ||= build_connection("/reverse")
    end

    def build_connection(path)
      Faraday.new("#{BASE_URL}#{path}") do |conn|
        conn.request :url_encoded
        conn.adapter Faraday.default_adapter
        conn.options.timeout = 10
        conn.options.open_timeout = 5
      end
    end
  end
end
