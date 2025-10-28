//
//  WeatherRowView.swift
//  ADWeatherApp
//
//  Created by Shaquille Nelson on 10/28/25.
//

import SwiftUI

struct WeatherRowView: View {
    let forecast: DailyForecast
    
    var body: some View {
        VStack(spacing: 8) {
            // Day name
            Text(forecast.day)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.white)
            
            // Weather icon
            Image(systemName: forecast.weatherIcon.sfSymbolName)
                .renderingMode(.original)
                .font(.system(size: 24))
                .frame(width: 30, height: 30)
            
            // Temperature range
            VStack(spacing: 2) {
                Text("\(forecast.highTemp)°")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                
                Text("\(forecast.lowTemp)°")
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.7))
            }
        }
        .frame(width: 50)
    }
}

// MARK: - Forecast Card View
struct ForecastCardView: View {
    let forecast: DailyForecast
    
    var body: some View {
        VStack(spacing: 12) {
            // Day and date
            VStack(spacing: 4) {
                Text(forecast.day)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                
                Text(forecast.date, style: .date)
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.8))
            }
            
            // Weather icon
            Image(systemName: forecast.weatherIcon.sfSymbolName)
                .renderingMode(.original)
                .font(.system(size: 40))
                .frame(height: 50)
            
            // Condition
            Text(forecast.condition)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.white.opacity(0.9))
                .multilineTextAlignment(.center)
            
            // Temperature range
            HStack(spacing: 8) {
                VStack(spacing: 2) {
                    Text("High")
                        .font(.system(size: 10))
                        .foregroundColor(.white.opacity(0.7))
                    Text("\(forecast.highTemp)°")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                }
                
                VStack(spacing: 2) {
                    Text("Low")
                        .font(.system(size: 10))
                        .foregroundColor(.white.opacity(0.7))
                    Text("\(forecast.lowTemp)°")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white.opacity(0.8))
                }
            }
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
        .frame(width: 140, height: 200)
    }
}

// MARK: - Preview
#Preview {
    ZStack {
        LinearGradient(
            colors: [.blue, .cyan],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
        
        HStack(spacing: 20) {
            WeatherRowView(forecast: DailyForecast.mockData[0])
            ForecastCardView(forecast: DailyForecast.mockData[0])
        }
    }
}
