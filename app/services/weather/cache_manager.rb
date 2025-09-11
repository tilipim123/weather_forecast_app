module Weather
  class CacheManager
    def find_cached_forecast(zipcode, country_code = 'US')
      WeatherForecast.recent
                     .find_by(zipcode: zipcode, country_code: country_code)
    end

    def find_cached_by_coordinates(latitude, longitude)
      coordinate_key = build_coordinate_key(latitude, longitude)
      WeatherForecast.recent
                     .find_by(zipcode: coordinate_key, country_code: 'COORD')
    end

    def store_forecast(weather_data, zipcode: nil, country_code: 'US', latitude: nil, longitude: nil, address: nil)
      forecast_params = build_forecast_params(weather_data)
      
      if zipcode
        store_zipcode_forecast(forecast_params, zipcode, country_code, address)
      else
        store_coordinate_forecast(forecast_params, latitude, longitude, address)
      end
    end

    private

    def build_forecast_params(weather_data)
      {
        current_temp: weather_data['main']['temp'],
        high_temp: weather_data['main']['temp_max'],
        low_temp: weather_data['main']['temp_min'],
        description: weather_data['weather'].first['description'],
        condition: weather_data['weather'].first['main'],
        humidity: weather_data['main']['humidity'],
        wind_speed: weather_data.dig('wind', 'speed') || 0,
        latitude: weather_data['coord']['lat'],
        longitude: weather_data['coord']['lon'],
        cached_at: Time.current,
        raw_data: weather_data
      }
    end

    def store_zipcode_forecast(forecast_params, zipcode, country_code, address)
      params = forecast_params.merge(
        zipcode: zipcode,
        country_code: country_code,
        address: address
      )
      
      upsert_forecast(zipcode: zipcode, country_code: country_code, params: params)
    end

    def store_coordinate_forecast(forecast_params, latitude, longitude, address)
      coordinate_key = build_coordinate_key(latitude, longitude)
      
      params = forecast_params.merge(
        zipcode: coordinate_key,
        country_code: 'COORD',
        address: address
      )
      
      upsert_forecast(zipcode: coordinate_key, country_code: 'COORD', params: params)
    end

    def upsert_forecast(zipcode:, country_code:, params:)
      existing = WeatherForecast.find_by(zipcode: zipcode, country_code: country_code)
      
      if existing
        existing.update!(params)
        existing
      else
        WeatherForecast.create!(params)
      end
    end

    def build_coordinate_key(latitude, longitude)
      "#{latitude.round(4)},#{longitude.round(4)}"
    end
  end
end
