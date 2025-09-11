class WeatherController < ApplicationController
  before_action :validate_api_key, except: [ :index ]

  def index
    @recent_searches = WeatherForecast.recent.order(created_at: :desc).limit(5)
    @api_configured = api_configured?
  end

  def show
    query = params[:query]&.strip

    if query.blank?
      flash[:error] = "Please enter a valid address or zip code"
      redirect_to root_path and return
    end

    begin
      result = determine_query_type_and_fetch(query)

      @weather_forecast = result[:forecast]
      @from_cache = result[:from_cache]
      @query = query

      if @weather_forecast
        render :show
      else
        flash[:error] = "Weather data not found for the provided location"
        redirect_to root_path
      end
    rescue WeatherService::WeatherServiceError => e
      Rails.logger.error "Weather API error: #{e.message}"
      flash[:error] = handle_api_error(e)
      redirect_to root_path
    rescue StandardError => e
      Rails.logger.error "Unexpected error: #{e.message}"
      flash[:error] = "An unexpected error occurred. Please try again."
      redirect_to root_path
    end
  end

  def show_by_zipcode
    zipcode = params[:zipcode]
    country_code = params[:country_code] || "US"

    if zipcode.blank?
      flash[:error] = "Please provide a valid zip code"
      redirect_to root_path and return
    end

    begin
      weather_service = WeatherService.new
      result = weather_service.fetch_weather_by_zipcode(zipcode, country_code)

      @weather_forecast = result[:forecast]
      @from_cache = result[:from_cache]
      @query = "#{zipcode}, #{country_code}"

      render :show
    rescue WeatherService::WeatherServiceError => e
      Rails.logger.error "Weather API error: #{e.message}"
      flash[:error] = handle_api_error(e)
      redirect_to root_path
    rescue StandardError => e
      Rails.logger.error "Unexpected error: #{e.message}"
      flash[:error] = "An unexpected error occurred. Please try again."
      redirect_to root_path
    end
  end

  def show_by_address
    address = params[:address]&.strip

    if address.blank?
      flash[:error] = "Please provide a valid address"
      redirect_to root_path and return
    end

    begin
      weather_service = WeatherService.new
      result = weather_service.fetch_weather_by_address(address)

      @weather_forecast = result[:forecast]
      @from_cache = result[:from_cache]
      @query = address

      render :show
    rescue WeatherService::LocationNotFoundError => e
      flash[:error] = "Location not found: #{address}. Please try a more specific address."
      redirect_to root_path
    rescue WeatherService::WeatherServiceError => e
      Rails.logger.error "Weather API error: #{e.message}"
      flash[:error] = handle_api_error(e)
      redirect_to root_path
    rescue StandardError => e
      Rails.logger.error "Unexpected error: #{e.message}"
      flash[:error] = "An unexpected error occurred. Please try again."
      redirect_to root_path
    end
  end

  private

  def determine_query_type_and_fetch(query)
    weather_service = WeatherService.new
    weather_service.fetch_weather_by_query(query)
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
