require 'rails_helper'

RSpec.describe WeatherController, type: :controller do
  describe 'GET #index' do
    let!(:recent_forecasts) { create_list(:weather_forecast, 2, :fresh) }

    it 'renders successfully' do
      get :index

      expect(response).to have_http_status(:success)
      expect(assigns(:recent_searches)).to match_array(recent_forecasts.reverse)
      expect(assigns(:api_configured)).to be_truthy
    end
  end

  describe 'POST #show' do
    let(:weather_service) { instance_double(WeatherService) }
    let(:forecast) { build(:weather_forecast) }
    let(:result) { { forecast: forecast, from_cache: false } }

    before do
      allow(WeatherService).to receive(:new).and_return(weather_service)
      allow(weather_service).to receive(:fetch_weather_by_query).and_return(result)
    end

    it 'renders weather data for valid query' do
      post :show, params: { query: 'New York, NY' }

      expect(response).to have_http_status(:success)
      expect(assigns(:weather_forecast)).to eq(forecast)
      expect(assigns(:from_cache)).to be_falsey
    end

    it 'redirects for blank query' do
      post :show, params: { query: '' }

      expect(response).to redirect_to(root_path)
      expect(flash[:error]).to match(/Please enter a valid/)
    end
  end
end
