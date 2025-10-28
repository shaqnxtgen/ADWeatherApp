# ADWeatherApp

A modern SwiftUI weather app that mimics Apple's native Weather app, powered by OpenWeather API.

## Features

✅ **Live Weather Data**
- Current weather conditions
- 7-day forecast
- Location-based weather detection
- City search functionality

✅ **Modern UI/UX**
- Animated gradient backgrounds based on weather conditions
- Responsive design (iPhone SE → iPhone 15 Pro Max)
- Pull-to-refresh functionality
- Smooth transitions and animations
- Apple's SF Symbols for weather icons

✅ **Weather Details**
- Temperature (current, feels like, high/low)
- Humidity and wind speed
- Sunrise/sunset times
- Weather descriptions

✅ **Architecture**
- MVVM pattern
- Async/await networking
- Combine framework for reactive programming
- Clean separation of concerns

## Setup Instructions

### 1. Get OpenWeather API Key
1. Visit [OpenWeatherMap](https://openweathermap.org/api)
2. Sign up for a free account
3. Generate an API key

### 2. Configure API Key
1. Open `WeatherService.swift`
2. Replace `YOUR_API_KEY_HERE` with your actual API key:
```swift
private let apiKey = "your_actual_api_key_here"
```

### 3. Build and Run
1. Open `ADWeatherApp.xcodeproj` in Xcode
2. Select your target device/simulator
3. Build and run (⌘+R)

## Project Structure

```
ADWeatherApp/
├── Models/
│   └── WeatherModel.swift          # Data models and Codable structs
├── Views/
│   ├── ContentView.swift           # Main weather display
│   └── WeatherRowView.swift        # Forecast components
├── ViewModels/
│   └── WeatherViewModel.swift      # Business logic and state management
├── Services/
│   ├── WeatherService.swift        # API networking
│   └── LocationManager.swift       # GPS functionality
└── Assets.xcassets                 # App icons and colors
```

## API Integration

### Current Weather Endpoint
```
GET https://api.openweathermap.org/data/2.5/weather
Parameters:
- q: city name OR lat/lon coordinates
- appid: your API key
- units: metric
```

### 5-Day Forecast Endpoint
```
GET https://api.openweathermap.org/data/2.5/forecast
Parameters:
- q: city name OR lat/lon coordinates
- appid: your API key
- units: metric
```

## Example JSON Response

### Current Weather
```json
{
  "coord": {"lon": -80.2264, "lat": 26.2034},
  "weather": [
    {
      "id": 800,
      "main": "Clear",
      "description": "clear sky",
      "icon": "01d"
    }
  ],
  "main": {
    "temp": 24.5,
    "feels_like": 26.2,
    "temp_min": 22.1,
    "temp_max": 27.3,
    "pressure": 1013,
    "humidity": 65
  },
  "wind": {
    "speed": 3.2,
    "deg": 180
  },
  "sys": {
    "country": "US",
    "sunrise": 1635678000,
    "sunset": 1635721200
  },
  "name": "Tamarac"
}
```

## Key Features Implemented

### 🔄 Live Data Integration
- ✅ OpenWeather API integration
- ✅ Location-based weather detection
- ✅ Auto-refresh every 5 minutes
- ✅ Pull-to-refresh gesture

### 📱 UI Improvements
- ✅ Responsive layout across all iPhone sizes
- ✅ Animated gradient backgrounds
- ✅ SF Symbols weather icons
- ✅ Horizontal scrolling forecast cards
- ✅ Modern card design with blur effects

### 💡 Additional Features
- ✅ Search bar for city lookup
- ✅ Location permission handling
- ✅ Weather details (feels like, humidity, wind, sunrise/sunset)
- ✅ Error handling with retry functionality
- ✅ Loading states and shimmer effects

### 🎨 Polish
- ✅ Smooth fade transitions
- ✅ Light/dark mode support
- ✅ Loading spinners
- ✅ Rounded cards with shadows
- ✅ Blur backgrounds

### 🧩 Code Structure
- ✅ MVVM architecture
- ✅ Separate service files
- ✅ Codable models
- ✅ Mock data for previews
- ✅ Comprehensive error handling

## Future Extensions

### Potential Enhancements
- **Widgets**: iOS home screen widgets
- **Hourly Forecast**: 24-hour detailed forecast
- **Background Updates**: Background app refresh
- **Weather Maps**: Radar and satellite imagery
- **Weather Alerts**: Push notifications for severe weather
- **Multiple Locations**: Save and switch between cities
- **Historical Data**: Past weather trends
- **Apple Watch**: Companion watchOS app

### Technical Improvements
- **Offline Caching**: Core Data integration
- **Unit Tests**: Comprehensive test coverage
- **Accessibility**: VoiceOver and accessibility improvements
- **Localization**: Multi-language support
- **Performance**: Image caching and optimization

## Requirements

- iOS 17.0+
- Xcode 15.0+
- Swift 5.9+
- OpenWeather API key (free tier)

## License

This project is for educational purposes. Please respect OpenWeather API terms of service.
