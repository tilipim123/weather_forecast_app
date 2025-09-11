class WeatherService
  class WeatherServiceError < StandardError; end
  class LocationNotFoundError < WeatherServiceError; end

  DEFAULT_COUNTRY_CODE = "US".freeze

  def initialize(api_client: nil, cache_manager: nil, geocoding_client: nil)
    @api_client = api_client || Weather::ApiClient.new
    @cache_manager = cache_manager || Weather::CacheManager.new
    @geocoding_client = geocoding_client || Weather::GeocodingClient.new
  end

  def fetch_weather_by_query(query)
    query = query.strip

    if zipcode_pattern?(query)
      zipcode, country_code = parse_zipcode_query(query)
      fetch_weather_by_zipcode(zipcode, country_code)
    else
      fetch_weather_by_address(query)
    end
  end

  def fetch_weather_by_zipcode(zipcode, country_code = DEFAULT_COUNTRY_CODE, address: nil)
    cached_forecast = @cache_manager.find_cached_forecast(zipcode, country_code)

    if cached_forecast
      log_cache_hit("#{zipcode}, #{country_code}")
      return { forecast: cached_forecast, from_cache: true }
    end

    log_api_request("#{zipcode}, #{country_code}")
    weather_data = @api_client.fetch_by_zipcode(zipcode, country_code)
    forecast = @cache_manager.store_forecast(
      weather_data,
      zipcode: zipcode,
      country_code: country_code,
      address: address
    )

    { forecast: forecast, from_cache: false }
  rescue Weather::ApiClient::WeatherApiError => e
    Rails.logger.error "Weather API error for #{zipcode}: #{e.message}"
    raise WeatherServiceError, "Failed to fetch weather data: #{e.message}"
  end

  def fetch_weather_by_address(address)
    location_data = geocode_address(address)
    fetch_weather_by_coordinates(
      location_data[:latitude],
      location_data[:longitude],
      address: address
    )
  end

  def fetch_weather_by_coordinates(latitude, longitude, address: nil)
    cached_forecast = @cache_manager.find_cached_by_coordinates(latitude, longitude)

    if cached_forecast
      log_cache_hit("#{latitude}, #{longitude}")
      return { forecast: cached_forecast, from_cache: true }
    end

    log_api_request("#{latitude}, #{longitude}")
    weather_data = @api_client.fetch_by_coordinates(latitude, longitude)
    forecast = @cache_manager.store_forecast(
      weather_data,
      latitude: latitude,
      longitude: longitude,
      address: address
    )

    { forecast: forecast, from_cache: false }
  rescue Weather::ApiClient::WeatherApiError => e
    Rails.logger.error "Weather API error for #{latitude}, #{longitude}: #{e.message}"
    raise WeatherServiceError, "Failed to fetch weather data: #{e.message}"
  end

  private

  def fetch_weather_with_cache(identifier, &api_call)
    cached_forecast = @cache_manager.find_cached(identifier)

    if cached_forecast
      log_cache_hit(identifier)
      return { forecast: cached_forecast, from_cache: true }
    end

    log_api_request(identifier)
    weather_data = api_call.call
    forecast = @cache_manager.store(identifier, weather_data)

    { forecast: forecast, from_cache: false }
  rescue Weather::ApiClient::WeatherApiError => e
    Rails.logger.error "Weather API error: #{e.message}"
    raise WeatherServiceError, "Failed to fetch weather data: #{e.message}"
  end

  def geocode_address(address)
    location_data = @geocoding_client.geocode_address(address)

    if location_data.blank?
      raise LocationNotFoundError, "Could not find location for address: #{address}"
    end

    location_data
  rescue Weather::GeocodingClient::GeocodingError => e
    Rails.logger.error "Geocoding error: #{e.message}"
    raise LocationNotFoundError, "Failed to geocode address: #{address}"
  end

  def log_cache_hit(location)
    Rails.logger.info "Cache hit for location: #{location}"
  end

  def log_api_request(location)
    Rails.logger.info "Fetching fresh weather data for location: #{location}"
  end

  def parse_zipcode_query(query)
    parts = query.split(",").map(&:strip)
    zipcode = parts[0]
    country_code = parts[1]&.upcase || DEFAULT_COUNTRY_CODE
    [ zipcode, country_code ]
  end

  def zipcode_pattern?(query)
    ZIPCODE_PATTERNS.any? { |pattern| query.match?(pattern) }
  end

  ZIPCODE_PATTERNS = [
    /^\d{5}(-\d{4})?$/,
    /^\d{5}(-\d{4})?,\s*(US|USA)$/i,
    /^[A-Z]{1,2}[0-9][A-Z0-9]?\s?[0-9][A-Z]{2}$/i,
    /^[A-Z]\d[A-Z]\s?\d[A-Z]\d$/i
  ].freeze
end
