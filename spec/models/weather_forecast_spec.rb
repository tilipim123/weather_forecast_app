require 'rails_helper'

RSpec.describe WeatherForecast, type: :model do
  it { should validate_presence_of(:zipcode) }
  it { should validate_presence_of(:current_temp) }
  it { should validate_presence_of(:cached_at) }

  describe '.cache_duration' do
    it 'returns configured duration' do
      expect(WeatherForecast.cache_duration).to eq(30)
    end
  end

  describe '#cached?' do
    it 'returns true for recent forecasts' do
      forecast = build(:weather_forecast, cached_at: 10.minutes.ago)
      expect(forecast).to be_cached
    end

    it 'returns false for old forecasts' do
      forecast = build(:weather_forecast, cached_at: 2.hours.ago)
      expect(forecast).not_to be_cached
    end
  end

  describe '#temperature_fahrenheit' do
    it 'converts celsius to fahrenheit' do
      forecast = build(:weather_forecast, current_temp: 20.0)
      expect(forecast.temperature_fahrenheit).to eq(68.0)
    end
  end
end
