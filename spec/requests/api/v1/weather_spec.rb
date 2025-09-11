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
            }
          }
        }
      }

      response '200', 'Weather data retrieved successfully' do
        let(:search_params) { { search: { query: '10001' } } }

        before do
          ENV['OPENWEATHER_API_KEY'] = 'test_key'
          forecast = create(:weather_forecast)
          allow_any_instance_of(WeatherService).to receive(:fetch_weather_by_query)
            .and_return({ forecast: forecast, from_cache: false })
        end

        run_test! do |response|
          expect(JSON.parse(response.body)['success']).to be_truthy
        end
      end
    end
  end

  path '/api/v1/weather/recent' do
    get 'Get recent weather searches' do
      tags 'Weather'
      produces 'application/json'

      response '200', 'Recent searches retrieved' do
        before do
          create_list(:weather_forecast, 2, :fresh)
        end

        run_test!
      end
    end
  end

  path '/api/v1/weather/configuration' do
    get 'Get API configuration status' do
      tags 'Weather'
      produces 'application/json'

      response '200', 'Configuration status' do
        before do
          ENV['OPENWEATHER_API_KEY'] = 'test_key'
        end

        run_test!
      end
    end
  end
end
