class WeatherController < ApplicationController
  before_action :validate_api_key, except: [ :index ]

  def index
    @recent_searches = WeatherForecast.recent.order(created_at: :desc).limit(5)
    @api_configured = api_configured?
  end

  def show
    query = params[:query]&.strip
    return redirect_with_error("Please enter a valid address or zip code") if query.blank?

    fetch_and_render_weather { weather_service.fetch_weather_by_query(query) }
    @query = query
  end

  def show_by_zipcode
    zipcode = params[:zipcode]
    country_code = params[:country_code] || "US"
    return redirect_with_error("Please provide a valid zip code") if zipcode.blank?

    fetch_and_render_weather { weather_service.fetch_weather_by_zipcode(zipcode, country_code) }
    @query = "#{zipcode}, #{country_code}"
  end

  def show_by_address
    address = params[:address]&.strip
    return redirect_with_error("Please provide a valid address") if address.blank?

    fetch_and_render_weather { weather_service.fetch_weather_by_address(address) }
    @query = address
  rescue WeatherService::LocationNotFoundError => e
    redirect_with_error("Location not found: #{address}. Please try a more specific address.")
  end

  private

  def weather_service
    @weather_service ||= WeatherService.new
  end

  def fetch_and_render_weather
    result = yield

    @weather_forecast = result[:forecast]
    @from_cache = result[:from_cache]

    if @weather_forecast
      render :show
    else
      redirect_with_error("Weather data not found for the provided location")
    end
  rescue WeatherService::WeatherServiceError => e
    Rails.logger.error "Weather API error: #{e.message}"
    redirect_with_error(handle_api_error(e))
  rescue StandardError => e
    Rails.logger.error "Unexpected error: #{e.message}"
    redirect_with_error("An unexpected error occurred. Please try again.")
  end

  def redirect_with_error(message)
    flash[:error] = message
    redirect_to root_path
  end

  def handle_api_error(error)
    case error
    when WeatherService::LocationNotFoundError
      "Location not found. Please check your zip code or address and try again."
    else
      "Unable to fetch weather data at this time. Please try again later."
    end
  end

  def validate_api_key
    return if api_configured?

    flash[:error] = "Weather service is not configured. Please set up your API key."
    redirect_to root_path
  end

  def api_configured?
    ENV["OPENWEATHER_API_KEY"].present? &&
    ENV["OPENWEATHER_API_KEY"] != "demo_api_key_replace_with_real_key"
  end
end
