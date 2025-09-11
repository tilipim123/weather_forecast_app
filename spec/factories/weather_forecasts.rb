FactoryBot.define do
  factory :weather_forecast do
    sequence(:zipcode) { |n| "1000#{n}" }
    address { 'New York, NY, USA' }
    current_temp { 22.5 }
    high_temp { 28.0 }
    low_temp { 18.0 }
    description { 'clear sky' }
    condition { 'Clear' }
    humidity { 60 }
    wind_speed { 2.5 }
    country_code { 'US' }
    latitude { 40.7589 }
    longitude { -73.9851 }
    cached_at { 15.minutes.ago }
    raw_data do
      {
        'main' => { 'temp' => 22.5, 'humidity' => 60 },
        'weather' => [ { 'main' => 'Clear', 'description' => 'clear sky' } ],
        'coord' => { 'lat' => 40.7589, 'lon' => -73.9851 }
      }
    end

    trait :expired do
      cached_at { 2.hours.ago }
    end

    trait :fresh do
      cached_at { 5.minutes.ago }
    end
  end
end
