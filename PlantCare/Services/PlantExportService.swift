//
//  PlantExportService.swift
//  PlantCare
//
//  Created by Kiro on 20.07.26.
//

import Foundation
import UIKit
import PDFKit

// Service to export plant data as PDF or JSON
class PlantExportService {

    // MARK: - PDF Export (Single Plant)

    static func generatePDF(for plant: SavedPlantData) -> Data {
        let pageWidth: CGFloat = 595.0  // A4
        let pageHeight: CGFloat = 842.0
        let margin: CGFloat = 40.0
        let contentWidth = pageWidth - (margin * 2)

        let pdfMetaData = [
            kCGPDFContextCreator: "Pflanzbar App",
            kCGPDFContextAuthor: "Pflanzbar",
            kCGPDFContextTitle: "Pflanzenkarte: \(plant.displayName)"
        ]

        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = pdfMetaData as [String: Any]

        let renderer = UIGraphicsPDFRenderer(
            bounds: CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight),
            format: format
        )

        let data = renderer.pdfData { context in
            context.beginPage()
            var yOffset: CGFloat = margin

            // Title
            let titleFont = UIFont.systemFont(ofSize: 24, weight: .bold)
            let titleAttributes: [NSAttributedString.Key: Any] = [
                .font: titleFont,
                .foregroundColor: UIColor(named: "DarkGreen") ?? .black
            ]
            let title = plant.displayName
            let titleRect = CGRect(x: margin, y: yOffset, width: contentWidth, height: 30)
            title.draw(in: titleRect, withAttributes: titleAttributes)
            yOffset += 36

            // Scientific name
            let subtitleFont = UIFont.italicSystemFont(ofSize: 14)
            let subtitleAttributes: [NSAttributedString.Key: Any] = [
                .font: subtitleFont,
                .foregroundColor: UIColor.gray
            ]
            plant.scientificName.draw(in: CGRect(x: margin, y: yOffset, width: contentWidth, height: 20), withAttributes: subtitleAttributes)
            yOffset += 28

            // Divider
            yOffset = drawDivider(at: yOffset, margin: margin, width: contentWidth, in: context)

            // Care info section
            yOffset = drawSectionHeader("Pflege-Informationen", at: yOffset, margin: margin)

            // Watering
            yOffset = drawInfoRow("💧 Gieß-Intervall", value: "\(plant.calculatedWateringInterval) Tage", at: yOffset, margin: margin, width: contentWidth)

            if let lastWatered = plant.lastWatered {
                yOffset = drawInfoRow("   Zuletzt gegossen", value: formatDate(lastWatered), at: yOffset, margin: margin, width: contentWidth)
            }

            if let nextDate = plant.nextWateringDate {
                yOffset = drawInfoRow("   Nächstes Gießen", value: formatDate(nextDate), at: yOffset, margin: margin, width: contentWidth)
            }

            // Temperature
            if let minTemp = plant.minTemp, let maxTemp = plant.maxTemp {
                yOffset = drawInfoRow("🌡️ Temperatur", value: "\(minTemp) – \(maxTemp) °C", at: yOffset, margin: margin, width: contentWidth)
            }

            // Humidity
            if let humidity = plant.maxHumidity {
                yOffset = drawInfoRow("💨 Luftfeuchtigkeit", value: "max. \(humidity)%", at: yOffset, margin: margin, width: contentWidth)
            }

            // Light
            if let maxLux = plant.maxLux {
                yOffset = drawInfoRow("☀️ Licht", value: "max. \(maxLux) Lux", at: yOffset, margin: margin, width: contentWidth)
            }

            // Dusting
            if let lastDusted = plant.lastDusted {
                yOffset = drawInfoRow("✨ Zuletzt abgestaubt", value: formatDate(lastDusted), at: yOffset, margin: margin, width: contentWidth)
            }

            // Fertilizing
            if let lastFertilized = plant.lastFertilized {
                yOffset = drawInfoRow("🌿 Zuletzt gedüngt", value: formatDate(lastFertilized), at: yOffset, margin: margin, width: contentWidth)
            }

            yOffset += 10
            yOffset = drawDivider(at: yOffset, margin: margin, width: contentWidth, in: context)

            // Profile section
            yOffset = drawSectionHeader("Steckbrief", at: yOffset, margin: margin)

            if let room = plant.room, !room.isEmpty {
                yOffset = drawInfoRow("📍 Standort", value: room, at: yOffset, margin: margin, width: contentWidth)
            }

            if let potType = plant.potType, !potType.isEmpty {
                let potText = plant.potDiameter != nil ? "\(potType), Ø \(plant.potDiameter!) cm" : potType
                yOffset = drawInfoRow("🪴 Topf", value: potText, at: yOffset, margin: margin, width: contentWidth)
            }

            if let petFriendly = plant.petFriendly, !petFriendly.isEmpty {
                yOffset = drawInfoRow("🐾 Haustierfreundlich", value: petFriendly, at: yOffset, margin: margin, width: contentWidth)
            }

            if let notes = plant.notes, !notes.isEmpty {
                yOffset += 10
                yOffset = drawSectionHeader("Notizen", at: yOffset, margin: margin)
                let notesFont = UIFont.systemFont(ofSize: 12)
                let notesAttributes: [NSAttributedString.Key: Any] = [.font: notesFont, .foregroundColor: UIColor.darkGray]
                let notesRect = CGRect(x: margin, y: yOffset, width: contentWidth, height: 60)
                notes.draw(in: notesRect, withAttributes: notesAttributes)
                yOffset += 65
            }

            // Footer
            yOffset = pageHeight - margin - 20
            let footerFont = UIFont.systemFont(ofSize: 10)
            let footerAttributes: [NSAttributedString.Key: Any] = [.font: footerFont, .foregroundColor: UIColor.lightGray]
            let footer = "Erstellt mit Pflanzbar • \(formatDate(Date()))"
            footer.draw(in: CGRect(x: margin, y: yOffset, width: contentWidth, height: 14), withAttributes: footerAttributes)
        }

        return data
    }

    // MARK: - PDF Export (Collection)

    static func generateCollectionPDF(plants: [SavedPlantData], rooms: [String]) -> Data {
        let pageWidth: CGFloat = 595.0
        let pageHeight: CGFloat = 842.0
        let margin: CGFloat = 40.0
        let contentWidth = pageWidth - (margin * 2)

        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = [
            kCGPDFContextCreator as String: "Pflanzbar App",
            kCGPDFContextTitle as String: "Meine Pflanzensammlung"
        ]

        let renderer = UIGraphicsPDFRenderer(
            bounds: CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight),
            format: format
        )

        let data = renderer.pdfData { context in
            context.beginPage()
            var yOffset: CGFloat = margin

            // Title
            let titleFont = UIFont.systemFont(ofSize: 28, weight: .bold)
            let titleAttributes: [NSAttributedString.Key: Any] = [.font: titleFont, .foregroundColor: UIColor(named: "DarkGreen") ?? .black]
            "Meine Pflanzensammlung".draw(in: CGRect(x: margin, y: yOffset, width: contentWidth, height: 34), withAttributes: titleAttributes)
            yOffset += 40

            let subtitleFont = UIFont.systemFont(ofSize: 13)
            let subtitleAttributes: [NSAttributedString.Key: Any] = [.font: subtitleFont, .foregroundColor: UIColor.gray]
            "\(plants.count) Pflanzen • Erstellt am \(formatDate(Date()))".draw(in: CGRect(x: margin, y: yOffset, width: contentWidth, height: 18), withAttributes: subtitleAttributes)
            yOffset += 30

            yOffset = drawDivider(at: yOffset, margin: margin, width: contentWidth, in: context)

            // Group by room
            let groupedPlants = Dictionary(grouping: plants) { $0.room ?? "Sonstige" }
            let sortedRooms = groupedPlants.keys.sorted()

            for room in sortedRooms {
                guard let roomPlants = groupedPlants[room] else { continue }

                // Check if we need a new page
                if yOffset > pageHeight - 120 {
                    context.beginPage()
                    yOffset = margin
                }

                // Room header
                yOffset = drawSectionHeader("📍 \(room) (\(roomPlants.count))", at: yOffset, margin: margin)

                for plant in roomPlants {
                    if yOffset > pageHeight - 80 {
                        context.beginPage()
                        yOffset = margin
                    }

                    // Plant name
                    let nameFont = UIFont.systemFont(ofSize: 14, weight: .semibold)
                    let nameAttributes: [NSAttributedString.Key: Any] = [.font: nameFont, .foregroundColor: UIColor.black]
                    plant.displayName.draw(in: CGRect(x: margin + 10, y: yOffset, width: contentWidth - 10, height: 18), withAttributes: nameAttributes)
                    yOffset += 18

                    // Watering info
                    let infoFont = UIFont.systemFont(ofSize: 11)
                    let infoAttributes: [NSAttributedString.Key: Any] = [.font: infoFont, .foregroundColor: UIColor.gray]
                    let info = "Gießen alle \(plant.calculatedWateringInterval) Tage • \(plant.wateringStatusLabel)"
                    info.draw(in: CGRect(x: margin + 10, y: yOffset, width: contentWidth - 10, height: 14), withAttributes: infoAttributes)
                    yOffset += 22
                }

                yOffset += 10
            }

            // Footer on last page
            let footerFont = UIFont.systemFont(ofSize: 10)
            let footerAttributes: [NSAttributedString.Key: Any] = [.font: footerFont, .foregroundColor: UIColor.lightGray]
            "Erstellt mit Pflanzbar".draw(in: CGRect(x: margin, y: pageHeight - margin - 14, width: contentWidth, height: 14), withAttributes: footerAttributes)
        }

        return data
    }

    // MARK: - JSON Export

    static func exportJSON(plants: [SavedPlantData]) -> Data? {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try? encoder.encode(plants)
    }

    static func exportJSON(plant: SavedPlantData) -> Data? {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try? encoder.encode(plant)
    }

    // MARK: - Helpers

    private static func drawSectionHeader(_ text: String, at yOffset: CGFloat, margin: CGFloat) -> CGFloat {
        let font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        let attributes: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: UIColor(named: "DarkGreen") ?? .black]
        text.draw(at: CGPoint(x: margin, y: yOffset), withAttributes: attributes)
        return yOffset + 24
    }

    private static func drawInfoRow(_ label: String, value: String, at yOffset: CGFloat, margin: CGFloat, width: CGFloat) -> CGFloat {
        let labelFont = UIFont.systemFont(ofSize: 12, weight: .medium)
        let valueFont = UIFont.systemFont(ofSize: 12)
        let labelAttributes: [NSAttributedString.Key: Any] = [.font: labelFont, .foregroundColor: UIColor.darkGray]
        let valueAttributes: [NSAttributedString.Key: Any] = [.font: valueFont, .foregroundColor: UIColor.black]

        label.draw(at: CGPoint(x: margin, y: yOffset), withAttributes: labelAttributes)
        let valueX = margin + width * 0.5
        value.draw(at: CGPoint(x: valueX, y: yOffset), withAttributes: valueAttributes)
        return yOffset + 18
    }

    private static func drawDivider(at yOffset: CGFloat, margin: CGFloat, width: CGFloat, in context: UIGraphicsPDFRendererContext) -> CGFloat {
        context.cgContext.setStrokeColor(UIColor.lightGray.cgColor)
        context.cgContext.setLineWidth(0.5)
        context.cgContext.move(to: CGPoint(x: margin, y: yOffset))
        context.cgContext.addLine(to: CGPoint(x: margin + width, y: yOffset))
        context.cgContext.strokePath()
        return yOffset + 12
    }

    private static func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd.MM.yyyy"
        return formatter.string(from: date)
    }
}
