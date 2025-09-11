require 'swagger_helper'

RSpec.describe 'Weather API', type: :request do
  path '/api/v1/weather/search' do
    post 'Search weather by ZIP code or address' do
      tags 'Weather'
      consumes 'application/json'
      produces 'application/json'
      parameter name: :search_params, in: :body, schema: {
        type: :object,
        properties: {
          search: {
            type: :object,
            properties: {
              query: { type: :string, example: '10001' }
            },
            required: [ 'query' ]
          }
        },
        required: [ 'search' ]
      }

      response '200', 'Weather data found' do
        let(:search_params) { { search: { query: '10001' } } }

        schema type: :object,
          properties: {
            success: { type: :boolean },
            data: {
              type: :object,
              properties: {
                id: { type: :integer },
                location: {
                  type: :object,
                  properties: {
                    address: { type: :string },
                    zipcode: { type: :string },
                    country_code: { type: :string },
                    coordinates: {
                      type: :object,
                      properties: {
                        latitude: { type: :number },
                        longitude: { type: :number }
                      }
                    }
                  }
                },
                weather: {
                  type: :object,
                  properties: {
                    current_temperature: {
                      type: :object,
                      properties: {
                        celsius: { type: :number },
                        fahrenheit: { type: :number }
                      }
                    },
                    condition: { type: :string },
                    description: { type: :string },
                    humidity: { type: :integer },
                    wind_speed: { type: :number }
                  }
                },
                cache: {
                  type: :object,
                  properties: {
                    cached_at: { type: :string, format: :datetime },
                    is_expired: { type: :boolean }
                  }
                }
              }
            },
            from_cache: { type: :boolean },
            query: { type: :string }
          }

        before do
          ENV['OPENWEATHER_API_KEY'] = 'test_key'
          forecast = create(:weather_forecast)
          allow_any_instance_of(WeatherService).to receive(:fetch_weather_by_query)
            .and_return({
              forecast: forecast,
              from_cache: false
            })
        end

        run_test!
      end

      response '404', 'Location not found' do
        let(:search_params) { { search: { query: 'invalid' } } }

        before do
          ENV['OPENWEATHER_API_KEY'] = 'test_key'
          allow_any_instance_of(WeatherService).to receive(:fetch_weather_by_query)
            .and_raise(WeatherService::LocationNotFoundError, 'Location not found')
        end

        run_test!
      end
    end
  end

  path '/api/v1/weather/zipcode/{zipcode}' do
    get 'Get weather by ZIP code' do
      tags 'Weather'
      produces 'application/json'
      parameter name: :zipcode, in: :path, type: :string, example: '10001'
      parameter name: :country_code, in: :query, type: :string, required: false, example: 'US'

      response '200', 'Weather data found' do
        let(:zipcode) { '10001' }

        before do
          ENV['OPENWEATHER_API_KEY'] = 'test_key'
          forecast = create(:weather_forecast)
          allow_any_instance_of(WeatherService).to receive(:fetch_weather_by_zipcode)
            .and_return({
              forecast: forecast,
              from_cache: false
            })
        end

        run_test!
      end
    end
  end

  path '/api/v1/weather/recent' do
    get 'Get recent weather searches' do
      tags 'Weather'
      produces 'application/json'

      response '200', 'Recent searches' do
        before do
          create_list(:weather_forecast, 3, :fresh)
        end

        run_test!
      end
    end
  end

  path '/api/v1/weather/configuration' do
    get 'Get API configuration' do
      tags 'Weather'
      produces 'application/json'

      response '200', 'Configuration data' do
        before do
          ENV['OPENWEATHER_API_KEY'] = 'test_key'
        end

        run_test!
      end
    end
  end
end
