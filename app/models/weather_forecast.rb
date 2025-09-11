class WeatherForecast < ApplicationRecord
  validates :zipcode, presence: true
  validates :current_temp, presence: true
  validates :cached_at, presence: true

  scope :recent, -> { where('cached_at > ?', cache_duration.minutes.ago) }
  scope :by_zipcode, ->(zipcode) { where(zipcode: zipcode) }

  def self.cache_duration
    ENV.fetch('WEATHER_CACHE_DURATION_MINUTES', 30).to_i
  end

  def self.find_cached(zipcode, country_code = 'US')
    recent.by_zipcode(zipcode).where(country_code: country_code).first
  end

  def cached?
    cached_at && cached_at > self.class.cache_duration.minutes.ago
  end

  def from_cache?
    cached?
  end

  def temperature_fahrenheit
    (current_temp * 9/5) + 32
  end

  def high_temp_fahrenheit
    (high_temp * 9/5) + 32 if high_temp
  end

  def low_temp_fahrenheit
    (low_temp * 9/5) + 32 if low_temp
  end

  def formatted_address
    address.presence || "#{zipcode}, #{country_code}"
  end

  def weather_summary
    "#{current_temp}°C (#{description.capitalize})"
  end

  def cache_expired?
    !cached?
  end

  def refresh_cache!
    update!(cached_at: Time.current)
  end
end
