class WeatherPresenter
  def initialize(forecast, from_cache: false)
    @forecast = forecast
    @from_cache = from_cache
  end

  def as_json
    {
      id: @forecast.id,
      location: location_data,
      weather: weather_data,
      cache: cache_data,
      meta: meta_data
    }
  end

  def as_html_summary
    "#{@forecast.current_temp}°C in #{@forecast.formatted_address} (#{@forecast.description})"
  end

  def cache_status
    @from_cache ? "cached" : "fresh"
  end

  def cache_badge_class
    @from_cache ? "badge-info" : "badge-success"
  end

  def weather_icon_class
    case @forecast.condition&.downcase
    when "clear" then "fas fa-sun text-warning"
    when "clouds" then "fas fa-cloud text-secondary"
    when "rain" then "fas fa-cloud-rain text-primary"
    when "drizzle" then "fas fa-cloud-drizzle text-info"
    when "thunderstorm" then "fas fa-bolt text-warning"
    when "snow" then "fas fa-snowflake text-light"
    when "mist", "smoke", "haze", "dust", "fog", "sand", "ash", "squall", "tornado"
      "fas fa-smog text-muted"
    else "fas fa-question-circle text-muted"
    end
  end

  def temperature_range
    if @forecast.high_temp && @forecast.low_temp
      "#{@forecast.low_temp}°C - #{@forecast.high_temp}°C"
    else
      "Current: #{@forecast.current_temp}°C"
    end
  end

  def detailed_weather_info
    {
      temperature: {
        current: format_temperature(@forecast.current_temp),
        high: @forecast.high_temp ? format_temperature(@forecast.high_temp) : nil,
        low: @forecast.low_temp ? format_temperature(@forecast.low_temp) : nil,
        fahrenheit: {
          current: format_temperature(@forecast.temperature_fahrenheit),
          high: @forecast.high_temp_fahrenheit ? format_temperature(@forecast.high_temp_fahrenheit) : nil,
          low: @forecast.low_temp_fahrenheit ? format_temperature(@forecast.low_temp_fahrenheit) : nil
        }
      },
      conditions: {
        main: @forecast.condition,
        description: @forecast.description&.titleize,
        humidity: "#{@forecast.humidity}%",
        wind_speed: "#{@forecast.wind_speed || 0} m/s"
      },
      location: {
        formatted_address: @forecast.formatted_address,
        coordinates: format_coordinates
      },
      cache: {
        status: cache_status,
        cached_at: @forecast.cached_at&.strftime("%Y-%m-%d %H:%M:%S"),
        expires_at: cache_expires_at,
        age_in_minutes: cache_age_minutes
      }
    }
  end

  private

  def location_data
    {
      address: @forecast.formatted_address,
      zipcode: @forecast.zipcode,
      country_code: @forecast.country_code,
      coordinates: {
        latitude: @forecast.latitude,
        longitude: @forecast.longitude
      }
    }
  end

  def weather_data
    {
      current_temperature: temperature_with_units(@forecast.current_temp),
      high_temperature: @forecast.high_temp ? temperature_with_units(@forecast.high_temp) : nil,
      low_temperature: @forecast.low_temp ? temperature_with_units(@forecast.low_temp) : nil,
      condition: @forecast.condition,
      description: @forecast.description,
      humidity: @forecast.humidity,
      wind_speed: @forecast.wind_speed
    }
  end

  def cache_data
    {
      from_cache: @from_cache,
      cached_at: @forecast.cached_at,
      cache_expires_at: cache_expires_at,
      is_expired: @forecast.cache_expired?,
      age_minutes: cache_age_minutes
    }
  end

  def meta_data
    {
      created_at: @forecast.created_at,
      updated_at: @forecast.updated_at,
      data_source: @from_cache ? "cache" : "api"
    }
  end

  def temperature_with_units(celsius_temp)
    return nil unless celsius_temp

    {
      celsius: celsius_temp,
      fahrenheit: ((celsius_temp * 9/5) + 32).round(1)
    }
  end

  def format_temperature(temp)
    return "N/A" unless temp
    "#{temp.round(1)}°"
  end

  def format_coordinates
    if @forecast.latitude && @forecast.longitude
      "#{@forecast.latitude.round(4)}, #{@forecast.longitude.round(4)}"
    else
      "N/A"
    end
  end

  def cache_expires_at
    if @forecast.cached_at
      @forecast.cached_at + WeatherForecast.cache_duration.minutes
    end
  end

  def cache_age_minutes
    if @forecast.cached_at
      ((Time.current - @forecast.cached_at) / 1.minute).round
    end
  end
end
