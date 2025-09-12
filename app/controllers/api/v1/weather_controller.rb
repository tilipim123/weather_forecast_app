class Api::V1::WeatherController < ApplicationController
  protect_from_forgery with: :null_session
  before_action :validate_api_configured

  rescue_from WeatherService::WeatherServiceError, with: :handle_weather_error
  rescue_from WeatherService::LocationNotFoundError, with: :handle_location_error
  rescue_from ActionController::ParameterMissing, with: :handle_parameter_error

  def search
    query = search_params[:query]
    result = weather_service.fetch_weather_by_query(query)

    render json: {
      success: true,
      data: format_weather_response(result[:forecast]),
      from_cache: result[:from_cache],
      query: query
    }
  end

  def by_zipcode
    zipcode = params[:zipcode]
    country_code = params[:country_code] || "US"

    result = weather_service.fetch_weather_by_zipcode(zipcode, country_code)

    render json: {
      success: true,
      data: format_weather_response(result[:forecast]),
      from_cache: result[:from_cache],
      query: "#{zipcode}, #{country_code}"
    }
  end

  def by_coordinates
    latitude = coordinate_params[:latitude].to_f
    longitude = coordinate_params[:longitude].to_f
    address = params[:address]

    result = weather_service.fetch_weather_by_coordinates(latitude, longitude, address: address)

    render json: {
      success: true,
      data: format_weather_response(result[:forecast]),
      from_cache: result[:from_cache],
      query: address || "#{latitude}, #{longitude}"
    }
  end

  def by_address
    address = address_params[:address]

    result = weather_service.fetch_weather_by_address(address)

    render json: {
      success: true,
      data: weather_response_data(result[:forecast]),
      from_cache: result[:from_cache],
      query: address
    }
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

  def format_weather_response(forecast)
    {
      id: forecast.id,
      location: {
        address: forecast.formatted_address,
        zipcode: forecast.zipcode,
        country_code: forecast.country_code,
        coordinates: {
          latitude: forecast.latitude&.to_f,
          longitude: forecast.longitude&.to_f
        }
      },
      weather: {
        current_temperature: {
          celsius: forecast.current_temp&.to_f,
          fahrenheit: forecast.temperature_fahrenheit&.to_f&.round(1)
        },
        high_temperature: {
          celsius: forecast.high_temp&.to_f,
          fahrenheit: forecast.high_temp_fahrenheit&.to_f&.round(1)
        },
        low_temperature: {
          celsius: forecast.low_temp&.to_f,
          fahrenheit: forecast.low_temp_fahrenheit&.to_f&.round(1)
        },
        condition: forecast.condition,
        description: forecast.description,
        humidity: forecast.humidity,
        wind_speed: forecast.wind_speed&.to_f
      },
      cache: {
        cached_at: forecast.cached_at,
        is_expired: forecast.cache_expired?
      }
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
