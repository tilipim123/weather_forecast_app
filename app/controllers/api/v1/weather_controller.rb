class Api::V1::WeatherController < ApplicationController
  protect_from_forgery with: :null_session
  before_action :validate_api_configured

  rescue_from WeatherService::WeatherServiceError, with: :handle_weather_error
  rescue_from WeatherService::LocationNotFoundError, with: :handle_location_error
  rescue_from ActionController::ParameterMissing, with: :handle_parameter_error

  def search
    query = search_params[:query]
    result = weather_service.fetch_weather_by_query(query)
    render_weather_response(result, query)
  end

  def by_zipcode
    zipcode = params[:zipcode]
    country_code = params[:country_code] || "US"
    result = weather_service.fetch_weather_by_zipcode(zipcode, country_code)
    render_weather_response(result, "#{zipcode}, #{country_code}")
  end

  def by_coordinates
    latitude = coordinate_params[:latitude].to_f
    longitude = coordinate_params[:longitude].to_f
    address = params[:address]
    result = weather_service.fetch_weather_by_coordinates(latitude, longitude, address: address)
    render_weather_response(result, address || "#{latitude}, #{longitude}")
  end

  def by_address
    address = address_params[:address]
    result = weather_service.fetch_weather_by_address(address)
    render_weather_response(result, address)
  end

  def recent
    forecasts = WeatherForecast.recent.order(created_at: :desc).limit(10)

    render json: {
      success: true,
      data: forecasts.map { |forecast| format_weather_response(forecast) }
    }
  end

  def configuration
    render json: {
      success: true,
      data: {
        api_configured: api_configured?,
        cache_duration_minutes: WeatherForecast.cache_duration,
        supported_formats: %w[zipcode address coordinates]
      }
    }
  end

  private

  def weather_service
    @weather_service ||= WeatherService.new
  end

  def render_weather_response(result, query)
    render json: {
      success: true,
      data: format_weather_response(result[:forecast]),
      from_cache: result[:from_cache],
      query: query
    }
  end

  def format_weather_response(forecast)
    {
      id: forecast.id,
      location: format_location_data(forecast),
      weather: format_weather_data(forecast),
      cache: format_cache_data(forecast)
    }
  end

  def format_location_data(forecast)
    {
      address: forecast.formatted_address,
      zipcode: forecast.zipcode,
      country_code: forecast.country_code,
      coordinates: {
        latitude: forecast.latitude&.to_f,
        longitude: forecast.longitude&.to_f
      }
    }
  end

  def format_weather_data(forecast)
    {
      current_temperature: format_temperature(forecast.current_temp, forecast.temperature_fahrenheit),
      high_temperature: format_temperature(forecast.high_temp, forecast.high_temp_fahrenheit),
      low_temperature: format_temperature(forecast.low_temp, forecast.low_temp_fahrenheit),
      condition: forecast.condition,
      description: forecast.description,
      humidity: forecast.humidity,
      wind_speed: forecast.wind_speed&.to_f
    }
  end

  def format_temperature(celsius, fahrenheit)
    {
      celsius: celsius&.to_f,
      fahrenheit: fahrenheit&.to_f&.round(1)
    }
  end

  def format_cache_data(forecast)
    {
      cached_at: forecast.cached_at,
      is_expired: forecast.cache_expired?
    }
  end

  def search_params
    params.require(:search).permit(:query)
  end

  def coordinate_params
    params.permit(:latitude, :longitude, :address)
  end

  def address_params
    params.require(:search).permit(:address)
  end

  def validate_api_configured
    unless api_configured?
      render json: {
        success: false,
        error: {
          code: "API_NOT_CONFIGURED",
          message: "Weather API is not properly configured"
        }
      }, status: :service_unavailable
    end
  end

  def api_configured?
    ENV["OPENWEATHER_API_KEY"].present? &&
    ENV["OPENWEATHER_API_KEY"] != "demo_api_key_replace_with_real_key"
  end

  def handle_weather_error(error)
    render json: {
      success: false,
      error: {
        code: "WEATHER_API_ERROR",
        message: error.message
      }
    }, status: :bad_gateway
  end

  def handle_location_error(error)
    render json: {
      success: false,
      error: {
        code: "LOCATION_NOT_FOUND",
        message: error.message
      }
    }, status: :not_found
  end

  def handle_parameter_error(error)
    render json: {
      success: false,
      error: {
        code: "INVALID_PARAMETERS",
        message: error.message
      }
    }, status: :bad_request
  end
end
