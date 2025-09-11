require 'rails_helper'

RSpec.describe WeatherService do
  let(:service) { described_class.new }

  describe '#fetch_weather_by_zipcode' do
    context 'with cached data' do
      let!(:cached_forecast) { create(:weather_forecast, zipcode: '10001', country_code: 'US') }

      it 'returns cached forecast' do
        result = service.fetch_weather_by_zipcode('10001', 'US')

        expect(result[:forecast]).to eq(cached_forecast)
        expect(result[:from_cache]).to be_truthy
      end
    end
  end

  describe '#zipcode_pattern?' do
    it 'recognizes valid zipcode formats' do
      expect(service.send(:zipcode_pattern?, '10001')).to be_truthy
      expect(service.send(:zipcode_pattern?, 'SW1A 1AA')).to be_truthy
      expect(service.send(:zipcode_pattern?, 'K1A 0A9')).to be_truthy
    end

    it 'rejects address formats' do
      expect(service.send(:zipcode_pattern?, 'New York, NY')).to be_falsey
      expect(service.send(:zipcode_pattern?, '123 Main St')).to be_falsey
    end
  end
end
