require 'swagger_helper'
require 'webmock/rspec'

RSpec.describe 'Weather API', type: :request do
  let(:openweather_response) do
    {
      'coord' => { 'lon' => -73.9967, 'lat' => 40.7484 },
      'weather' => [{ 'id' => 800, 'main' => 'Clear', 'description' => 'clear sky' }],
      'main' => { 'temp' => 22.5, 'temp_min' => 18.0, 'temp_max' => 28.0, 'humidity' => 60 },
      'wind' => { 'speed' => 2.5 },
      'name' => 'New York'
    }
  end

  let(:nominatim_response) do
    [{
      'lat' => '40.7127281',
      'lon' => '-74.0060152',
      'display_name' => 'New York, New York, United States',
      'address' => {
        'city' => 'New York',
        'state' => 'New York',
        'country' => 'United States',
        'country_code' => 'us',
        'postcode' => '10001'
      }
    }]
  end

  before do
    ENV['OPENWEATHER_API_KEY'] = 'test_api_key_for_swagger'
    
    stub_request(:get, /api\.openweathermap\.org/)
      .to_return(status: 200, body: openweather_response.to_json, headers: { 'Content-Type' => 'application/json' })
    
    stub_request(:get, /nominatim\.openstreetmap\.org/)
      .to_return(status: 200, body: nominatim_response.to_json, headers: { 'Content-Type' => 'application/json' })
  end

  path '/api/v1/weather/search' do
    post 'Search weather by ZIP code or address' do
      tags 'Weather'
      description 'Search for weather data using ZIP code or full address. Supports global locations.'
      consumes 'application/json'
      produces 'application/json'

      parameter name: :search_params, in: :body, schema: {
        type: :object,
        properties: {
          search: {
            type: :object,
            properties: {
              query: { 
                type: :string, 
                example: '10001',
                description: 'ZIP code or address (e.g., "10001", "New York, NY", "London, UK")'
              }
            },
            required: [ 'query' ]
          }
        },
        required: [ 'search' ]
      }

      response '200', 'Weather data retrieved successfully' do
        let(:search_params) { { search: { query: '10001' } } }

        schema type: :object,
               properties: {
                 success: { type: :boolean, example: true },
                 data: {
                   type: :object,
                   properties: {
                     id: { type: :integer, example: 1 },
                     location: {
                       type: :object,
                       properties: {
                         address: { type: :string, example: 'New York, NY, USA' },
                         zipcode: { type: :string, example: '10001' },
                         country_code: { type: :string, example: 'US' },
                         coordinates: {
                           type: :object,
                           properties: {
                             latitude: { type: :number, example: 40.7589 },
                             longitude: { type: :number, example: -73.9851 }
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
                             celsius: { type: :number, example: 22.5 },
                             fahrenheit: { type: :number, example: 72.5 }
                           }
                         },
                         high_temperature: {
                           type: :object,
                           properties: {
                             celsius: { type: :number, example: 28.0 },
                             fahrenheit: { type: :number, example: 82.4 }
                           }
                         },
                         low_temperature: {
                           type: :object,
                           properties: {
                             celsius: { type: :number, example: 18.0 },
                             fahrenheit: { type: :number, example: 64.4 }
                           }
                         },
                         condition: { type: :string, example: 'Clear' },
                         description: { type: :string, example: 'clear sky' },
                         humidity: { type: :integer, example: 60 },
                         wind_speed: { type: :number, example: 2.5 }
                       }
                     },
                     cache: {
                       type: :object,
                       properties: {
                         cached_at: { type: :string, format: :datetime },
                         is_expired: { type: :boolean, example: false }
                       }
                     }
                   }
                 },
                 from_cache: { type: :boolean, example: false },
                 query: { type: :string, example: '10001' }
               }

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['success']).to be_truthy
          expect(data['data']['weather']['current_temperature']['celsius']).to be_a(Numeric)
          expect(data['from_cache']).to be_in([ true, false ])
        end
      end

      response '502', 'External API error' do
        let(:search_params) { { search: { query: 'INVALID_LOCATION_99999' } } }

        before do
          stub_request(:get, /api\.openweathermap\.org/)
            .to_return(status: 404, body: { cod: '404', message: 'city not found' }.to_json)
        end

        schema type: :object,
               properties: {
                 success: { type: :boolean, example: false },
                 error: {
                   type: :object,
                   properties: {
                     code: { type: :string, example: 'WEATHER_API_ERROR' },
                     message: { type: :string, example: 'Failed to fetch weather data' }
                   }
                 }
               }

        run_test!
      end

      response '503', 'API not configured' do
        let(:search_params) { { search: { query: '10001' } } }

        before do
          ENV['OPENWEATHER_API_KEY'] = ''
        end

        schema type: :object,
               properties: {
                 success: { type: :boolean, example: false },
                 error: {
                   type: :object,
                   properties: {
                     code: { type: :string, example: 'API_NOT_CONFIGURED' },
                     message: { type: :string, example: 'Weather API is not properly configured' }
                   }
                 }
               }

        run_test!
      end
    end
  end

  path '/api/v1/weather/zipcode/{zipcode}' do
    get 'Get weather by ZIP code' do
      tags 'Weather'
      description 'Get weather data for a specific ZIP code with optional country code'
      produces 'application/json'
      
      parameter name: :zipcode, in: :path, type: :string, example: '10001', description: 'ZIP code'
      parameter name: :country_code, in: :query, type: :string, required: false, example: 'US', description: 'Country code (default: US)'

      response '200', 'Weather data found' do
        let(:zipcode) { '10001' }
        let(:country_code) { 'US' }

        run_test! do |response|
          data = JSON.parse(response.body)
          expect(data['success']).to be_truthy
          expect(data['query']).to include(zipcode)
        end
      end
    end
  end

  path '/api/v1/weather/recent' do
    get 'Get recent weather searches' do
      tags 'Weather'
      description 'Retrieve the most recent weather searches from cache'
      produces 'application/json'

      response '200', 'Recent searches retrieved' do
        before do
          create_list(:weather_forecast, 2, :fresh)
        end

        schema type: :object,
               properties: {
                 success: { type: :boolean, example: true },
                 data: {
                   type: :array,
                   items: {
                     type: :object,
                     properties: {
                       id: { type: :integer },
                       location: { type: :object },
                       weather: { type: :object },
                       cache: { type: :object }
                     }
                   }
                 }
               }

        run_test!
      end
    end
  end

  path '/api/v1/weather/configuration' do
    get 'Get API configuration status' do
      tags 'Weather'
      description 'Check if the weather API is properly configured and ready to use'
      produces 'application/json'

      response '200', 'Configuration status' do
        schema type: :object,
               properties: {
                 success: { type: :boolean, example: true },
                 data: {
                   type: :object,
                   properties: {
                     api_configured: { type: :boolean, example: true },
                     cache_duration_minutes: { type: :integer, example: 30 },
                     supported_formats: {
                       type: :array,
                       items: { type: :string },
                       example: %w[zipcode address coordinates]
                     }
                   }
                 }
               }

        run_test!
      end
    end
  end
end
