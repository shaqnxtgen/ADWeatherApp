//
//  WeatherViewModel.swift
//  ADWeatherApp
//
//  Created by Shaquille Nelson on 10/28/25.
//

import Foundation
import SwiftUI
import CoreLocation
import Combine

@MainActor
class WeatherViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var currentWeather: WeatherData?
    @Published var forecast: [DailyForecast] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var searchText = ""
    @Published var showingError = false
    
    // MARK: - Services
    private let weatherService = WeatherService()
    private let locationManager = LocationManager()
    private var cancellables = Set<AnyCancellable>()
    private var refreshTimer: Timer?
    
    init() {
        setupLocationObserver()
        setupAutoRefresh()
        
        // Load initial data with mock data for preview
        if ProcessInfo.processInfo.environment["XCODE_RUNNING_FOR_PREVIEWS"] == "1" {
            loadMockData()
        } else {
            requestLocationAndLoadWeather()
        }
    }
    
    // MARK: - Public Methods
    func searchWeather(for city: String) {
        guard !city.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return
        }
        
        Task {
            await loadWeatherData(for: city)
        }
    }
    
    func refreshWeather() {
        if let currentWeather = currentWeather {
            Task {
                await loadWeatherData(for: currentWeather.cityName)
            }
        } else {
            requestLocationAndLoadWeather()
        }
    }
    
    func requestLocationAndLoadWeather() {
        locationManager.requestLocation()
    }
    
    // MARK: - Private Methods
    private func setupLocationObserver() {
        locationManager.$location
            .compactMap { $0 }
            .sink { [weak self] location in
                Task {
                    await self?.loadWeatherData(for: location.coordinate)
                }
            }
            .store(in: &cancellables)
        
        locationManager.$locationError
            .compactMap { $0 }
            .sink { [weak self] error in
                self?.handleError(error)
            }
            .store(in: &cancellables)
    }
    
    private func setupAutoRefresh() {
        // Refresh weather data every 5 minutes
        refreshTimer = Timer.scheduledTimer(withTimeInterval: 300, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.refreshWeather()
            }
        }
    }
    
    private func loadWeatherData(for city: String) async {
        isLoading = true
        errorMessage = nil
        
        do {
            // Load current weather and forecast concurrently
            async let currentWeatherTask = weatherService.fetchWeather(for: city)
            async let forecastTask = weatherService.fetchForecast(for: city)
            
            let (weather, forecast) = try await (currentWeatherTask, forecastTask)
            
            self.currentWeather = weather
            self.forecast = forecast
            
        } catch {
            handleError(error.localizedDescription)
        }
        
        isLoading = false
    }
    
    private func loadWeatherData(for coordinate: CLLocationCoordinate2D) async {
        isLoading = true
        errorMessage = nil
        
        do {
            // Load current weather and forecast concurrently
            async let currentWeatherTask = weatherService.fetchWeather(for: coordinate)
            async let forecastTask = weatherService.fetchForecast(for: coordinate)
            
            let (weather, forecast) = try await (currentWeatherTask, forecastTask)
            
            self.currentWeather = weather
            self.forecast = forecast
            
        } catch {
            handleError(error.localizedDescription)
        }
        
        isLoading = false
    }
    
    private func handleError(_ error: String) {
        errorMessage = error
        showingError = true
        
        // If no current data, load mock data for better UX
        if currentWeather == nil {
            loadMockData()
        }
    }
    
    private func loadMockData() {
        currentWeather = WeatherData.mock
        forecast = DailyForecast.mockData
    }
    
    deinit {
        refreshTimer?.invalidate()
    }
}

// MARK: - Weather Background Colors
extension WeatherViewModel {
    var backgroundGradient: [Color] {
        guard let weather = currentWeather else {
            return [.blue, .cyan]
        }
        
        if weather.isDay {
            switch weather.condition.lowercased() {
            case "clear":
                return [.blue, .cyan]
            case "clouds":
                return [.gray, .blue]
            case "rain", "drizzle":
                return [.gray, .blue.opacity(0.8)]
            case "thunderstorm":
                return [.black, .gray]
            case "snow":
                return [.white, .gray]
            case "mist", "fog", "haze":
                return [.gray.opacity(0.7), .white]
            default:
                return [.blue, .cyan]
            }
        } else {
            switch weather.condition.lowercased() {
            case "clear":
                return [.black, .blue.opacity(0.3)]
            case "clouds":
                return [.black, .gray.opacity(0.5)]
            case "rain", "drizzle":
                return [.black, .gray.opacity(0.7)]
            case "thunderstorm":
                return [.black, .purple.opacity(0.3)]
            case "snow":
                return [.black, .white.opacity(0.2)]
            default:
                return [.black, .blue.opacity(0.3)]
            }
        }
    }
}

// MARK: - Color Extension
extension Color {
    static let lightBlue = Color(red: 0.5, green: 0.8, blue: 1.0)
}
