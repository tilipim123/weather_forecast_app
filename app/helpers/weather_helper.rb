module WeatherHelper
  def weather_icon_class(condition)
    case condition&.downcase
    when 'clear'
      'fas fa-sun text-warning'
    when 'clouds'
      'fas fa-cloud text-secondary'
    when 'rain'
      'fas fa-cloud-rain text-primary'
    when 'drizzle'
      'fas fa-cloud-drizzle text-info'
    when 'thunderstorm'
      'fas fa-bolt text-warning'
    when 'snow'
      'fas fa-snowflake text-light'
    when 'mist', 'smoke', 'haze', 'dust', 'fog', 'sand', 'ash', 'squall', 'tornado'
      'fas fa-smog text-muted'
    else
      'fas fa-question-circle text-muted'
    end
  end

  def format_temperature(temp_celsius)
    return 'N/A' unless temp_celsius
    
    celsius = temp_celsius.round(1)
    fahrenheit = ((temp_celsius * 9/5) + 32).round(1)
    
    "#{celsius}°C (#{fahrenheit}°F)"
  end

  def cache_status_badge(from_cache)
    if from_cache
      content_tag :span, class: 'badge bg-info' do
        content_tag(:i, '', class: 'fas fa-clock me-1') + 'Cached'
      end
    else
      content_tag :span, class: 'badge bg-success' do
        content_tag(:i, '', class: 'fas fa-refresh me-1') + 'Fresh'
      end
    end
  end

  def wind_speed_description(speed_ms)
    return 'Unknown' unless speed_ms

    case speed_ms
    when 0..0.2
      'Calm'
    when 0.3..1.5
      'Light Air'
    when 1.6..3.3
      'Light Breeze'
    when 3.4..5.4
      'Gentle Breeze'
    when 5.5..7.9
      'Moderate Breeze'
    when 8.0..10.7
      'Fresh Breeze'
    when 10.8..13.8
      'Strong Breeze'
    when 13.9..17.1
      'Near Gale'
    when 17.2..20.7
      'Gale'
    when 20.8..24.4
      'Strong Gale'
    when 24.5..28.4
      'Storm'
    when 28.5..32.6
      'Violent Storm'
    else
      'Hurricane'
    end
  end

  def humidity_description(humidity)
    return 'Unknown' unless humidity

    case humidity
    when 0..30
      'Very Low'
    when 31..50
      'Low' 
    when 51..60
      'Moderate'
    when 61..70
      'High'
    else
      'Very High'
    end
  end
end
