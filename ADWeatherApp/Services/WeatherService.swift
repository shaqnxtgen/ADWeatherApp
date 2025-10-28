//
//  WeatherService.swift
//  ADWeatherApp
//
//  Created by Shaquille Nelson on 10/28/25.
//

import Foundation
import CoreLocation

class WeatherService: ObservableObject {
    // API key from secure config file
    private let apiKey = Config.openWeatherAPIKey
    private let baseURL = "https://api.openweathermap.org/data/2.5"
    
    private let session = URLSession.shared
    
    // MARK: - Fetch Current Weather by City Name
    func fetchWeather(for city: String) async throws -> WeatherData {
        let encodedCity = city.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? city
        let urlString = "\(baseURL)/weather?q=\(encodedCity)&appid=\(apiKey)&units=metric"
        
        guard let url = URL(string: urlString) else {
            throw WeatherError.invalidURL
        }
        
        do {
            let (data, response) = try await session.data(from: url)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw WeatherError.invalidResponse
            }
            
            guard httpResponse.statusCode == 200 else {
                throw WeatherError.httpError(httpResponse.statusCode)
            }
            
            let weatherResponse = try JSONDecoder().decode(WeatherResponse.self, from: data)
            return WeatherData(from: weatherResponse)
            
        } catch let error as DecodingError {
            print("Decoding error: \(error)")
            throw WeatherError.decodingError
        } catch {
            print("Network error: \(error)")
            throw WeatherError.networkError
        }
    }
    
    // MARK: - Fetch Current Weather by Coordinates
    func fetchWeather(for coordinate: CLLocationCoordinate2D) async throws -> WeatherData {
        let urlString = "\(baseURL)/weather?lat=\(coordinate.latitude)&lon=\(coordinate.longitude)&appid=\(apiKey)&units=metric"
        
        guard let url = URL(string: urlString) else {
            throw WeatherError.invalidURL
        }
        
        do {
            let (data, response) = try await session.data(from: url)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw WeatherError.invalidResponse
            }
            
            guard httpResponse.statusCode == 200 else {
                throw WeatherError.httpError(httpResponse.statusCode)
            }
            
            let weatherResponse = try JSONDecoder().decode(WeatherResponse.self, from: data)
            return WeatherData(from: weatherResponse)
            
        } catch let error as DecodingError {
            print("Decoding error: \(error)")
            throw WeatherError.decodingError
        } catch {
            print("Network error: \(error)")
            throw WeatherError.networkError
        }
    }
    
    // MARK: - Fetch 7-Day Forecast
    func fetchForecast(for city: String) async throws -> [DailyForecast] {
        let encodedCity = city.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? city
        let urlString = "\(baseURL)/forecast?q=\(encodedCity)&appid=\(apiKey)&units=metric"
        
        guard let url = URL(string: urlString) else {
            throw WeatherError.invalidURL
        }
        
        do {
            let (data, response) = try await session.data(from: url)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw WeatherError.invalidResponse
            }
            
            guard httpResponse.statusCode == 200 else {
                throw WeatherError.httpError(httpResponse.statusCode)
            }
            
            let forecastResponse = try JSONDecoder().decode(ForecastResponse.self, from: data)
            return processForecastData(forecastResponse.list)
            
        } catch let error as DecodingError {
            print("Decoding error: \(error)")
            throw WeatherError.decodingError
        } catch {
            print("Network error: \(error)")
            throw WeatherError.networkError
        }
    }
    
    // MARK: - Fetch 7-Day Forecast by Coordinates
    func fetchForecast(for coordinate: CLLocationCoordinate2D) async throws -> [DailyForecast] {
        let urlString = "\(baseURL)/forecast?lat=\(coordinate.latitude)&lon=\(coordinate.longitude)&appid=\(apiKey)&units=metric"
        
        guard let url = URL(string: urlString) else {
            throw WeatherError.invalidURL
        }
        
        do {
            let (data, response) = try await session.data(from: url)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw WeatherError.invalidResponse
            }
            
            guard httpResponse.statusCode == 200 else {
                throw WeatherError.httpError(httpResponse.statusCode)
            }
            
            let forecastResponse = try JSONDecoder().decode(ForecastResponse.self, from: data)
            return processForecastData(forecastResponse.list)
            
        } catch let error as DecodingError {
            print("Decoding error: \(error)")
            throw WeatherError.decodingError
        } catch {
            print("Network error: \(error)")
            throw WeatherError.networkError
        }
    }
    
    // MARK: - Process Forecast Data
    private func processForecastData(_ items: [ForecastItem]) -> [DailyForecast] {
        let calendar = Calendar.current
        var dailyForecasts: [String: (min: Double, max: Double, weather: Weather, date: Date)] = [:]
        
        // Group by day and find min/max temperatures
        for item in items {
            let date = Date(timeIntervalSince1970: TimeInterval(item.dt))
            let dayKey = calendar.dateInterval(of: .day, for: date)?.start ?? date
            let dayString = DateFormatter.dayFormatter.string(from: dayKey)
            
            if let existing = dailyForecasts[dayString] {
                dailyForecasts[dayString] = (
                    min: min(existing.min, item.main.tempMin),
                    max: max(existing.max, item.main.tempMax),
                    weather: existing.weather,
                    date: existing.date
                )
            } else {
                dailyForecasts[dayString] = (
                    min: item.main.tempMin,
                    max: item.main.tempMax,
                    weather: item.weather.first ?? Weather(id: 800, main: "Clear", description: "clear sky", icon: "01d"),
                    date: dayKey
                )
            }
        }
        
        // Convert to DailyForecast objects and sort by date
        let forecasts = dailyForecasts.compactMap { (key, value) in
            let formatter = DateFormatter()
            formatter.dateFormat = "EEE"
            let dayName = formatter.string(from: value.date).uppercased()
            
            return DailyForecast(
                day: dayName,
                highTemp: Int(value.max.rounded()),
                lowTemp: Int(value.min.rounded()),
                condition: value.weather.main,
                weatherIcon: value.weather.icon,
                date: value.date
            )
        }
        
        let sortedForecasts = forecasts.sorted { $0.date < $1.date }
        return Array(sortedForecasts.prefix(7))
    }
}

// MARK: - Weather Errors
enum WeatherError: LocalizedError {
    case invalidURL
    case invalidResponse
    case networkError
    case decodingError
    case httpError(Int)
    case locationError
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .invalidResponse:
            return "Invalid response"
        case .networkError:
            return "Network error occurred"
        case .decodingError:
            return "Failed to decode weather data"
        case .httpError(let code):
            return "HTTP error: \(code)"
        case .locationError:
            return "Location access denied"
        }
    }
}

// MARK: - DateFormatter Extension
extension DateFormatter {
    static let dayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()
}
