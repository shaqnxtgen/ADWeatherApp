//
//  ContentView.swift
//  ADWeatherApp
//
//  Created by Shaquille Nelson on 10/28/25.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = WeatherViewModel()
    @State private var showingSearch = false
    @State private var searchText = ""
    
    var body: some View {
        ZStack {
            // Animated background gradient
            LinearGradient(
                gradient: Gradient(colors: viewModel.backgroundGradient),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            .animation(.easeInOut(duration: 1.0), value: viewModel.currentWeather?.condition)
            
            ScrollView {
                LazyVStack(spacing: 0) {
                    // Header with search
                    headerView
                    
                    if viewModel.isLoading && viewModel.currentWeather == nil {
                        loadingView
                    } else if let weather = viewModel.currentWeather {
                        // Current weather section
                        currentWeatherView(weather: weather)
                        
                        // Weather details section
                        weatherDetailsView(weather: weather)
                        
                        // 7-day forecast section
                        forecastSectionView
                    }
                }
                .padding(.horizontal, 20)
            }
            .refreshable {
                viewModel.refreshWeather()
            }
        }
        .alert("Weather Error", isPresented: $viewModel.showingError) {
            Button("OK") {
                viewModel.showingError = false
            }
            Button("Retry") {
                viewModel.refreshWeather()
            }
        } message: {
            Text(viewModel.errorMessage ?? "Unknown error occurred")
        }
        .searchable(text: $searchText, isPresented: $showingSearch, prompt: "Search for a city")
        .onSubmit(of: .search) {
            if !searchText.isEmpty {
                viewModel.searchWeather(for: searchText)
                showingSearch = false
            }
        }
    }
    
    // MARK: - Header View
    private var headerView: some View {
        HStack {
            Button(action: {
                viewModel.requestLocationAndLoadWeather()
            }) {
                Image(systemName: "location.fill")
                    .font(.system(size: 20))
                    .foregroundColor(.white)
            }
            
            Spacer()
            
            if let weather = viewModel.currentWeather {
                Text(weather.cityName)
                    .font(.system(size: 28, weight: .medium))
                    .foregroundColor(.white)
                    .animation(.easeInOut, value: weather.cityName)
            }
            
            Spacer()
            
            Button(action: {
                showingSearch = true
            }) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 20))
                    .foregroundColor(.white)
            }
        }
        .padding(.top, 10)
        .padding(.bottom, 20)
    }
    
    // MARK: - Loading View
    private var loadingView: some View {
        VStack(spacing: 20) {
            ProgressView()
                .scaleEffect(1.5)
                .tint(.white)
            
            Text("Loading weather data...")
                .font(.system(size: 18))
                .foregroundColor(.white.opacity(0.8))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.top, 100)
    }
    
    // MARK: - Current Weather View
    private func currentWeatherView(weather: WeatherData) -> some View {
        VStack(spacing: 20) {
            // Main weather icon and temperature
            VStack(spacing: 16) {
                Image(systemName: weather.weatherIcon.sfSymbolName)
                    .renderingMode(.original)
                    .font(.system(size: 120))
                    .shadow(radius: 10)
                    .animation(.spring(response: 0.8, dampingFraction: 0.6), value: weather.weatherIcon)
                
                Text("\(weather.temperature)°")
                    .font(.system(size: 72, weight: .thin))
                    .foregroundColor(.white)
                    .animation(.easeInOut, value: weather.temperature)
            }
            
            // Weather description
            Text(weather.description)
                .font(.system(size: 20, weight: .medium))
                .foregroundColor(.white.opacity(0.9))
                .animation(.easeInOut, value: weather.description)
            
            // High/Low temperatures
            HStack(spacing: 20) {
                Text("H: \(weather.highTemp)°")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.white)
                
                Text("L: \(weather.lowTemp)°")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.white.opacity(0.8))
            }
            .animation(.easeInOut, value: weather.highTemp)
        }
        .padding(.bottom, 40)
    }
    
    // MARK: - Weather Details View
    private func weatherDetailsView(weather: WeatherData) -> some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 16) {
            WeatherDetailCard(
                title: "Feels Like",
                value: "\(weather.feelsLike)°",
                icon: "thermometer"
            )
            
            WeatherDetailCard(
                title: "Humidity",
                value: "\(weather.humidity)%",
                icon: "humidity"
            )
            
            WeatherDetailCard(
                title: "Wind Speed",
                value: String(format: "%.1f m/s", weather.windSpeed),
                icon: "wind"
            )
            
            WeatherDetailCard(
                title: "Sunrise",
                value: DateFormatter.timeFormatter.string(from: weather.sunrise),
                icon: "sunrise"
            )
        }
        .padding(.bottom, 40)
    }
    
    // MARK: - Forecast Section View
    private var forecastSectionView: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("7-Day Forecast")
                .font(.system(size: 22, weight: .semibold))
                .foregroundColor(.white)
                .padding(.horizontal, 4)
            
            if viewModel.isLoading {
                HStack {
                    Spacer()
                    ProgressView()
                        .tint(.white)
                    Spacer()
                }
                .padding(.vertical, 20)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 16) {
                        ForEach(viewModel.forecast) { forecast in
                            ForecastCardView(forecast: forecast)
                        }
                    }
                    .padding(.horizontal, 4)
                }
            }
        }
        .padding(.bottom, 40)
    }
}

// MARK: - Weather Detail Card
struct WeatherDetailCard: View {
    let title: String
    let value: String
    let icon: String
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(.white.opacity(0.8))
                
                Spacer()
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.7))
                
                Text(value)
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(.white)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .opacity(0.3)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(.white.opacity(0.2), lineWidth: 1)
        )
    }
}

// MARK: - DateFormatter Extension
extension DateFormatter {
    static let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter
    }()
}

// MARK: - Preview
#Preview {
    ContentView()
}
