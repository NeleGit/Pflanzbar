//
//  HomeLocationManager.swift
//  PlantCare
//
//  Created by Omid Mohammad on 23.05.26.
//

import Foundation
import CoreLocation
import Combine

// Simple location manager to get the user's current coordinates
class HomeLocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()

    @Published var latitude: Double?
    @Published var longitude: Double?
    @Published var cityName: String?

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyKilometer
        manager.requestWhenInUseAuthorization()
        manager.startUpdatingLocation()
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        latitude = location.coordinate.latitude
        longitude = location.coordinate.longitude
        manager.stopUpdatingLocation()

        // Reverse geocode to get city and district name
        CLGeocoder().reverseGeocodeLocation(location) { placemarks, _ in
            if let place = placemarks?.first {
                if let district = place.subLocality, let city = place.locality {
                    self.cityName = "\(district), \(city)"
                } else {
                    self.cityName = place.locality
                }
            }
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("[Location] Error: \(error.localizedDescription)")
    }
}
