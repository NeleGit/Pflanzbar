//
//  FormattedWikiText.swift
//  PlantCare
//
//  Created by Omid Mohammad on 22.05.26.
//

import SwiftUI

// Renders Wikipedia plain text with section headers formatted as bold
struct FormattedWikiText: View {
    let text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(parseText(), id: \.id) { block in
                switch block.type {
                case .heading:
                    Text(block.content)
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(Color("DarkGreen"))
                        .padding(.top, 6)
                case .body:
                    Text(block.content)
                        .font(.system(size: 20))
                        .foregroundColor(Color("DarkGreen").opacity(0.8))
                        .lineSpacing(5)
                }
            }
        }
    }

    // Parse Wikipedia text into heading and body blocks
    private func parseText() -> [TextBlock] {
        var blocks: [TextBlock] = []
        let lines = text.components(separatedBy: "\n")
        var currentBody = ""

        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespaces)

            // Check for === Subsection === or == Section ==
            if let heading = extractHeading(from: trimmed) {
                // Save accumulated body text
                if !currentBody.isEmpty {
                    blocks.append(TextBlock(type: .body, content: currentBody.trimmingCharacters(in: .whitespacesAndNewlines)))
                    currentBody = ""
                }
                blocks.append(TextBlock(type: .heading, content: heading))
            } else if let boldText = extractBold(from: trimmed) {
                // Check for **bold** lines used as headers
                if !currentBody.isEmpty {
                    blocks.append(TextBlock(type: .body, content: currentBody.trimmingCharacters(in: .whitespacesAndNewlines)))
                    currentBody = ""
                }
                blocks.append(TextBlock(type: .heading, content: boldText))
            } else if !trimmed.isEmpty {
                currentBody += (currentBody.isEmpty ? "" : "\n") + trimmed
            }
        }

        // Add remaining body text
        if !currentBody.isEmpty {
            blocks.append(TextBlock(type: .body, content: currentBody.trimmingCharacters(in: .whitespacesAndNewlines)))
        }

        return blocks
    }

    // Extract heading from === text === or == text ==
    private func extractHeading(from line: String) -> String? {
        // Match === heading === (subsection)
        if line.hasPrefix("===") && line.hasSuffix("===") {
            let cleaned = line.replacingOccurrences(of: "=", with: "").trimmingCharacters(in: .whitespaces)
            return cleaned.isEmpty ? nil : cleaned
        }
        // Match == heading == (section)
        if line.hasPrefix("==") && line.hasSuffix("==") {
            let cleaned = line.replacingOccurrences(of: "=", with: "").trimmingCharacters(in: .whitespaces)
            return cleaned.isEmpty ? nil : cleaned
        }
        return nil
    }

    // Extract bold text from **text**
    private func extractBold(from line: String) -> String? {
        if line.hasPrefix("**") && line.hasSuffix("**") && line.count > 4 {
            let cleaned = line.replacingOccurrences(of: "**", with: "").trimmingCharacters(in: .whitespaces)
            return cleaned.isEmpty ? nil : cleaned
        }
        return nil
    }
}

// A block of text (either a heading or body text)
private struct TextBlock: Identifiable {
    let id = UUID()
    let type: BlockType
    let content: String

    enum BlockType {
        case heading
        case body
    }
}

#Preview {
    ScrollView {
        FormattedWikiText(text: """
        Monstera deliciosa is a species of flowering plant native to tropical forests.

        == Cultivation ==
        The plant is grown as a houseplant in cooler climates. It prefers bright, indirect light.

        === Watering ===
        Water when the top inch of soil is dry. Reduce watering in winter.

        === Light ===
        Bright indirect light is ideal. Direct sun can burn the leaves.

        **Propagation:**
        Can be propagated by stem cuttings with at least one node.
        """)
        .padding()
    }
}
