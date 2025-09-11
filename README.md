# 🌤️ Global Weather Forecast App

A Ruby on Rails application that provides weather forecasts for any ZIP code or address worldwide using the OpenWeatherMap API.

![Ruby](https://img.shields.io/badge/ruby-3.2+-red.svg)
![Rails](https://img.shields.io/badge/rails-7.2+-red.svg)
![Tests](https://img.shields.io/badge/tests-passing-green.svg)
![Coverage](https://img.shields.io/badge/coverage-90%25-green.svg)

## ✨ Features

- **Global Coverage**: Get weather data for any ZIP code or address worldwide
- **Smart Caching**: Automatic 30-minute caching to reduce API calls and improve performance
- **Cache Indicators**: Visual indicators showing when data comes from cache vs fresh API data
- **Cache Management**: Intelligent cache invalidation and refresh capabilities
- **Responsive Design**: Clean, modern interface that works on all devices
- **API Support**: RESTful JSON API for integration with other applications

## 🚀 Getting Started

### Prerequisites

- Ruby 3.2+
- Rails 7.2+
- OpenWeatherMap API account

### Step 1: Get OpenWeatherMap API Key

1. Visit [OpenWeatherMap](https://openweathermap.org)
2. Create a free account
3. Navigate to API Keys section
4. Generate a new API key or use your default key

### Step 2: Set Up API Key in Rails

Add your API key to Rails credentials:

```bash
EDITOR="code --wait" rails credentials:edit
```

Add the following to your credentials file:

```yaml
openweather:
  api_key: your_api_key_here
```

Or use environment variables by creating a `.env` file:

```env
OPENWEATHER_API_KEY=your_api_key_here
```

### Step 3: Installation

```bash
git clone https://github.com/yourusername/weather_forecast_app.git
cd weather_forecast_app
bundle install
rails db:create db:migrate
rails server
```

### Step 4: Visit the Application

Open http://localhost:3000 in your browser.

## 📚 API Documentation

### Base URL
```
http://localhost:3000/api/v1
```

### Endpoints

#### Search by Query
```http
POST /api/v1/weather/search
Content-Type: application/json

{
  "search": {
    "query": "10001"
  }
}
```

#### Get by ZIP Code
```http
GET /api/v1/weather/zipcode/10001?country_code=US
```

#### Get by Address
```http
POST /api/v1/weather/by_address
Content-Type: application/json

{
  "search": {
    "address": "New York, NY"
  }
}
```

#### Recent Searches
```http
GET /api/v1/weather/recent
```

### Response Format

```json
{
  "success": true,
  "data": {
    "id": 1,
    "location": {
      "address": "New York, NY, USA",
      "zipcode": "10001",
      "country_code": "US",
      "coordinates": {
        "latitude": 40.7589,
        "longitude": -73.9851
      }
    },
    "weather": {
      "current_temperature": {
        "celsius": 22.5,
        "fahrenheit": 72.5
      },
      "high_temperature": {
        "celsius": 28.0,
        "fahrenheit": 82.4
      },
      "low_temperature": {
        "celsius": 18.0,
        "fahrenheit": 64.4
      },
      "condition": "Clear",
      "description": "clear sky",
      "humidity": 60,
      "wind_speed": 2.5
    },
    "cache": {
      "from_cache": true,
      "cached_at": "2023-09-11T10:30:00Z",
      "cache_expires_at": "2023-09-11T11:00:00Z"
    }
  },
  "from_cache": true,
  "query": "10001"
}
```

## 🧪 Testing

Run the test suite:

```bash
bundle exec rspec
```

Run with coverage:

```bash
bundle exec rspec --format documentation
```

## 🔧 Configuration

### Environment Variables

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `OPENWEATHER_API_KEY` | OpenWeatherMap API key | - | Yes |
| `WEATHER_CACHE_DURATION_MINUTES` | Cache duration | 30 | No |

### Cache Configuration

Development uses memory store. For production, configure Redis:

```ruby
# config/environments/production.rb
config.cache_store = :redis_cache_store, { url: ENV['REDIS_URL'] }
```

## 📱 Supported Formats

- **US ZIP Codes**: `10001`, `10001-1234`
- **International Postal Codes**: `SW1A 1AA` (UK), `K1A 0A9` (Canada)
- **Full Addresses**: `New York, NY`, `London, UK`, `Tokyo, Japan`

## 🛠️ Architecture

```
app/
├── controllers/
│   ├── weather_controller.rb       # Web interface
│   └── api/v1/weather_controller.rb # JSON API
├── models/
│   └── weather_forecast.rb         # Data model with caching logic
├── services/
│   ├── weather_service.rb          # Main orchestration service
│   └── weather/                    # Weather-specific services
│       ├── api_client.rb           # OpenWeatherMap integration
│       ├── cache_manager.rb        # Cache management
│       └── geocoding_client.rb     # Address geocoding
├── presenters/
│   └── weather_presenter.rb        # Data formatting
└── views/
    └── weather/                    # User interface templates
```

### Docker

```bash
docker build -t weather-app .
docker run -e OPENWEATHER_API_KEY=your_key -p 3000:3000 weather-app
```