//
//  PlantNetService.swift
//  PlantCare
//
//  Created by Omid Mohammad on 22.05.26.
//

import Foundation
import UIKit

// Service for plant identification via photo using PlantNet API
class PlantNetService {
    private let baseURL = "https://my-api.plantnet.org/v2/identify/all"

    // Identify a plant from a photo
    func identify(image: UIImage, organ: String = "leaf") async throws -> PlantModel? {
        guard let imageData = image.jpegData(compressionQuality: 0.8) else { return nil }

        let urlString = "\(baseURL)?include-related-images=true&no-reject=false&lang=de&api-key=\(APIKeys.plantNetKey)"
        guard let url = URL(string: urlString) else { return nil }

        // Build multipart form data
        let boundary = UUID().uuidString
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        var body = Data()

        // Add image
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"images\"; filename=\"plant.jpg\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
        body.append(imageData)
        body.append("\r\n".data(using: .utf8)!)

        // Add organ parameter
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"organs\"\r\n\r\n".data(using: .utf8)!)
        body.append("\(organ)\r\n".data(using: .utf8)!)

        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        request.httpBody = body

        let (data, _) = try await URLSession.shared.data(for: request)
        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]

        // Parse the best result
        guard let results = json?["results"] as? [[String: Any]],
              let first = results.first,
              let species = first["species"] as? [String: Any] else {
            return nil
        }

        let score = first["score"] as? Double ?? 0
        let scientificName = species["scientificNameWithoutAuthor"] as? String ?? ""
        let commonNames = species["commonNames"] as? [String] ?? []
        let family = (species["family"] as? [String: Any])?["scientificNameWithoutAuthor"] as? String ?? ""

        // Get image URL from result
        var resultImageURL: String?
        if let images = first["images"] as? [[String: Any]],
           let firstImage = images.first,
           let urlDict = firstImage["url"] as? [String: String] {
            resultImageURL = urlDict["m"]
        }

        return PlantModel(
            scientificName: scientificName,
            commonName: commonNames.first ?? scientificName,
            commonNames: commonNames,
            family: family,
            confidence: score,
            imageURL: resultImageURL
        )
    }
}
