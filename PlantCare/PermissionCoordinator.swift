//
//  PermissionCoordinator.swift
//  PlantCare
//
//  Created by Nele Heß on 22.05.26.
//

import AVFoundation
import CoreLocation
import EventKit
import Foundation
import Photos
import UserNotifications

final class PermissionCoordinator: NSObject, CLLocationManagerDelegate {
    private let locationManager = CLLocationManager()
    private let eventStore = EKEventStore()
    private var shouldRequestCalendarAfterLocation = false

    override init() {
        super.init()
        locationManager.delegate = self
    }

    func requestStartupPermissions() {
        prepareNotificationPermissionPrompt()
    }

    func requestCameraPermissionIfNeeded() {
        guard AVCaptureDevice.authorizationStatus(for: .video) == .notDetermined else { return }

        AVCaptureDevice.requestAccess(for: .video) { granted in
            if !granted {
                print("Camera permission was not granted.")
            }
        }
    }

    func requestPhotoLibraryPermissionIfNeeded(completion: @escaping (Bool) -> Void) {
        let status = PHPhotoLibrary.authorizationStatus(for: .readWrite)

        switch status {
        case .authorized, .limited:
            completion(true)
        case .notDetermined:
            PHPhotoLibrary.requestAuthorization(for: .readWrite) { newStatus in
                DispatchQueue.main.async {
                    completion(newStatus == .authorized || newStatus == .limited)
                }
            }
        case .denied, .restricted:
            completion(false)
        @unknown default:
            completion(false)
        }
    }

    private func prepareNotificationPermissionPrompt() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            guard settings.authorizationStatus == .notDetermined else {
                DispatchQueue.main.async {
                    self.prepareLocationPermissionPrompt()
                }
                return
            }

            self.requestNotificationPermission()
        }
    }

    private func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { _, error in
            if let error {
                print("Notification permission request failed: \(error.localizedDescription)")
            }

            DispatchQueue.main.async {
                self.prepareLocationPermissionPrompt()
            }
        }
    }

    private func prepareLocationPermissionPrompt() {
        guard locationManager.authorizationStatus == .notDetermined else {
            prepareCalendarPermissionPrompt()
            return
        }

        shouldRequestCalendarAfterLocation = true
        locationManager.requestWhenInUseAuthorization()
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        guard shouldRequestCalendarAfterLocation else { return }
        guard manager.authorizationStatus != .notDetermined else { return }

        shouldRequestCalendarAfterLocation = false
        prepareCalendarPermissionPrompt()
    }

    private func prepareCalendarPermissionPrompt() {
        guard EKEventStore.authorizationStatus(for: .event) == .notDetermined else { return }

        requestCalendarPermission()
    }

    private func requestCalendarPermission() {
        eventStore.requestWriteOnlyAccessToEvents { _, error in
            if let error {
                print("Calendar permission request failed: \(error.localizedDescription)")
            }
        }
    }
}
