//
//  WeatherModel.swift
//  ADWeatherApp
//
//  Created by Shaquille Nelson on 10/28/25.
//

import Foundation

// MARK: - Current Weather Response
struct WeatherResponse: Codable {
    let coord: Coordinates
    let weather: [Weather]
    let base: String
    let main: Main
    let visibility: Int
    let wind: Wind
    let clouds: Clouds
    let dt: Int
    let sys: Sys
    let timezone: Int
    let id: Int
    let name: String
    let cod: Int
}

// MARK: - Forecast Response
struct ForecastResponse: Codable {
    let cod: String
    let message: Int
    let cnt: Int
    let list: [ForecastItem]
    let city: City
}

struct ForecastItem: Codable {
    let dt: Int
    let main: Main
    let weather: [Weather]
    let clouds: Clouds
    let wind: Wind
    let visibility: Int
    let pop: Double
    let sys: ForecastSys
    let dtTxt: String
    
    enum CodingKeys: String, CodingKey {
        case dt, main, weather, clouds, wind, visibility, pop, sys
        case dtTxt = "dt_txt"
    }
}

// MARK: - Supporting Models
struct Coordinates: Codable {
    let lon: Double
    let lat: Double
}

struct Weather: Codable {
    let id: Int
    let main: String
    let description: String
    let icon: String
}

struct Main: Codable {
    let temp: Double
    let feelsLike: Double
    let tempMin: Double
    let tempMax: Double
    let pressure: Int
    let humidity: Int
    let seaLevel: Int?
    let grndLevel: Int?
    
    enum CodingKeys: String, CodingKey {
        case temp
        case feelsLike = "feels_like"
        case tempMin = "temp_min"
        case tempMax = "temp_max"
        case pressure, humidity
        case seaLevel = "sea_level"
        case grndLevel = "grnd_level"
    }
}

struct Wind: Codable {
    let speed: Double
    let deg: Int
    let gust: Double?
}

struct Clouds: Codable {
    let all: Int
}

struct Sys: Codable {
    let type: Int?
    let id: Int?
    let country: String
    let sunrise: Int
    let sunset: Int
}

struct ForecastSys: Codable {
    let pod: String
}

struct City: Codable {
    let id: Int
    let name: String
    let coord: Coordinates
    let country: String
    let population: Int
    let timezone: Int
    let sunrise: Int
    let sunset: Int
}

// MARK: - View Models
struct WeatherData {
    let cityName: String
    let temperature: Int
    let condition: String
    let description: String
    let feelsLike: Int
    let humidity: Int
    let windSpeed: Double
    let highTemp: Int
    let lowTemp: Int
    let sunrise: Date
    let sunset: Date
    let weatherIcon: String
    let isDay: Bool
    
    // Convert from API response
    init(from response: WeatherResponse) {
        self.cityName = response.name
        self.temperature = Int(response.main.temp.rounded())
        self.condition = response.weather.first?.main ?? "Clear"
        self.description = response.weather.first?.description.capitalized ?? "Clear sky"
        self.feelsLike = Int(response.main.feelsLike.rounded())
        self.humidity = response.main.humidity
        self.windSpeed = response.wind.speed
        self.highTemp = Int(response.main.tempMax.rounded())
        self.lowTemp = Int(response.main.tempMin.rounded())
        self.sunrise = Date(timeIntervalSince1970: TimeInterval(response.sys.sunrise))
        self.sunset = Date(timeIntervalSince1970: TimeInterval(response.sys.sunset))
        self.weatherIcon = response.weather.first?.icon ?? "01d"
        
        // Determine if it's day or night based on icon
        self.isDay = !self.weatherIcon.contains("n")
    }
    
    // Mock data for previews
    static let mock: WeatherData = {
        let mockResponse = WeatherResponse(
            coord: Coordinates(lon: -80.2264, lat: 26.2034),
            weather: [Weather(id: 800, main: "Clear", description: "clear sky", icon: "01d")],
            base: "stations",
            main: Main(temp: 24.0, feelsLike: 26.0, tempMin: 20.0, tempMax: 28.0, pressure: 1013, humidity: 65, seaLevel: nil, grndLevel: nil),
            visibility: 10000,
            wind: Wind(speed: 3.2, deg: 180, gust: nil),
            clouds: Clouds(all: 0),
            dt: Int(Date().timeIntervalSince1970),
            sys: Sys(type: 1, id: 1234, country: "US", sunrise: Int(Date().timeIntervalSince1970), sunset: Int(Date().addingTimeInterval(12*3600).timeIntervalSince1970)),
            timezone: -14400,
            id: 4164138,
            name: "Tamarac",
            cod: 200
        )
        return WeatherData(from: mockResponse)
    }()
}

struct DailyForecast: Identifiable {
    let id = UUID()
    let day: String
    let highTemp: Int
    let lowTemp: Int
    let condition: String
    let weatherIcon: String
    let date: Date
    
    init(from item: ForecastItem) {
        let date = Date(timeIntervalSince1970: TimeInterval(item.dt))
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        
        self.day = formatter.string(from: date).uppercased()
        self.highTemp = Int(item.main.tempMax.rounded())
        self.lowTemp = Int(item.main.tempMin.rounded())
        self.condition = item.weather.first?.main ?? "Clear"
        self.weatherIcon = item.weather.first?.icon ?? "01d"
        self.date = date
    }
    
    // Custom initializer for manual creation
    init(day: String, highTemp: Int, lowTemp: Int, condition: String, weatherIcon: String, date: Date) {
        self.day = day
        self.highTemp = highTemp
        self.lowTemp = lowTemp
        self.condition = condition
        self.weatherIcon = weatherIcon
        self.date = date
    }
    
    // Mock data for previews
    static let mockData: [DailyForecast] = [
        DailyForecast(day: "MON", highTemp: 28, lowTemp: 20, condition: "Clear", weatherIcon: "01d", date: Date()),
        DailyForecast(day: "TUE", highTemp: 25, lowTemp: 18, condition: "Rain", weatherIcon: "10d", date: Date().addingTimeInterval(86400)),
        DailyForecast(day: "WED", highTemp: 22, lowTemp: 15, condition: "Clouds", weatherIcon: "03d", date: Date().addingTimeInterval(172800)),
        DailyForecast(day: "THU", highTemp: 26, lowTemp: 19, condition: "Clear", weatherIcon: "01d", date: Date().addingTimeInterval(259200)),
        DailyForecast(day: "FRI", highTemp: 29, lowTemp: 22, condition: "Clear", weatherIcon: "01d", date: Date().addingTimeInterval(345600)),
        DailyForecast(day: "SAT", highTemp: 27, lowTemp: 21, condition: "Clouds", weatherIcon: "02d", date: Date().addingTimeInterval(432000)),
        DailyForecast(day: "SUN", highTemp: 24, lowTemp: 17, condition: "Rain", weatherIcon: "09d", date: Date().addingTimeInterval(518400))
    ]
}

// MARK: - Weather Icon Mapping
extension String {
    var sfSymbolName: String {
        switch self {
        case "01d": return "sun.max.fill"
        case "01n": return "moon.stars.fill"
        case "02d": return "cloud.sun.fill"
        case "02n": return "cloud.moon.fill"
        case "03d", "03n": return "cloud.fill"
        case "04d", "04n": return "smoke.fill"
        case "09d", "09n": return "cloud.drizzle.fill"
        case "10d": return "cloud.sun.rain.fill"
        case "10n": return "cloud.moon.rain.fill"
        case "11d", "11n": return "cloud.bolt.fill"
        case "13d", "13n": return "snow"
        case "50d", "50n": return "cloud.fog.fill"
        default: return "sun.max.fill"
        }
    }
}
