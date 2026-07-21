//
//  PlantCareTaskWidget.swift
//  PlantCareWidgetExtension
//

import AppIntents
import SwiftUI
import WidgetKit

private enum WidgetSharedStore {
    static let appGroupIdentifier = "group.com.omid.pflanzbar-com.omid.pflanzbar"
    static let plantsFileName = "plants.json"
    static let tasksKey = "plantCareWidgetTasks"
    static let collectionURL = URL(string: "plantcare://collection")!
    static let scanURL = URL(string: "plantcare://scan")!
    static let discoverURL = URL(string: "plantcare://discover")!
    static let homeURL = URL(string: "plantcare://home")!
}

private struct PlantCareWidgetTask: Codable, Hashable, Identifiable {
    enum Kind: String, Codable {
        case watering
        case fertilizing
        case dusting
    }

    let id: String
    let plantName: String
    let title: String
    let subtitle: String
    let kind: Kind
    let isDueToday: Bool
}

private struct PlantCareWidgetSnapshot: Codable {
    let generatedAt: Date
    let tasks: [PlantCareWidgetTask]
}

private struct WidgetSavedPlantData: Codable, Identifiable {
    var id: UUID = UUID()
    let name: String
    let scientificName: String
    var nickname: String?
    var room: String?
    var potType: String?
    var potDiameter: String?
    var notes: String?
    let imageURL: String?
    var localImagePath: String?
    var maxLux: Int?
    var maxSoilMoist: Int?
    var minTemp: Int?
    var maxTemp: Int?
    var maxHumidity: Int?
    var petFriendly: String?
    var lastWatered: Date?
    var wateringIntervalDays: Int?
    var lastDusted: Date?
    var lastFertilized: Date?
    let addedAt: Date

    var displayName: String {
        if let nickname, !nickname.isEmpty {
            return nickname
        }
        return name
    }

    var calculatedWateringInterval: Int {
        if let wateringIntervalDays, wateringIntervalDays > 0 {
            return wateringIntervalDays
        }
        guard let maxSoilMoist else { return 7 }
        switch maxSoilMoist {
        case 0..<20: return 14
        case 20..<40: return 7
        case 40..<60: return 5
        default: return 3
        }
    }

    var nextWateringDate: Date? {
        guard let lastWatered else { return nil }
        return Calendar.current.date(byAdding: .day, value: calculatedWateringInterval, to: lastWatered)
    }
}

private struct PlantCareWidgetEntry: TimelineEntry {
    let date: Date
    let tasks: [PlantCareWidgetTask]
}

private struct PlantCareWidgetProvider: TimelineProvider {
    func placeholder(in context: Context) -> PlantCareWidgetEntry {
        PlantCareWidgetEntry(date: Date(), tasks: Self.placeholderTasks)
    }

    func getSnapshot(in context: Context, completion: @escaping (PlantCareWidgetEntry) -> Void) {
        completion(PlantCareWidgetEntry(date: Date(), tasks: loadTasks()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<PlantCareWidgetEntry>) -> Void) {
        let entry = PlantCareWidgetEntry(date: Date(), tasks: loadTasks())
        let refreshDate = Calendar.current.date(byAdding: .minute, value: 30, to: Date()) ?? Date().addingTimeInterval(1800)
        completion(Timeline(entries: [entry], policy: .after(refreshDate)))
    }

    private func loadTasks() -> [PlantCareWidgetTask] {
        if
            let defaults = UserDefaults(suiteName: WidgetSharedStore.appGroupIdentifier),
            let data = defaults.data(forKey: WidgetSharedStore.tasksKey),
            let snapshot = try? JSONDecoder().decode(PlantCareWidgetSnapshot.self, from: data) {
            return snapshot.tasks.filter { $0.kind == .watering && $0.isDueToday }
        }

        return loadTasksFromPlantsFile()
    }

    private func loadTasksFromPlantsFile() -> [PlantCareWidgetTask] {
        guard let sharedPath = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: WidgetSharedStore.appGroupIdentifier) else {
            return []
        }

        let plantsURL = sharedPath.appendingPathComponent(WidgetSharedStore.plantsFileName)
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        guard
            let data = try? Data(contentsOf: plantsURL),
            let plants = try? decoder.decode([WidgetSavedPlantData].self, from: data)
        else {
            return []
        }

        let today = Calendar.current.startOfDay(for: Date())
        return plants
            .flatMap { widgetTasks(for: $0, today: today) }
            .filter { $0.kind == .watering && $0.isDueToday }
            .sorted { lhs, rhs in
                if dueRank(lhs.subtitle) == dueRank(rhs.subtitle) {
                    return lhs.title < rhs.title
                }
                return dueRank(lhs.subtitle) < dueRank(rhs.subtitle)
            }
            .prefix(5)
            .map { $0 }
    }

    private func widgetTasks(for plant: WidgetSavedPlantData, today: Date) -> [PlantCareWidgetTask] {
        let displayName = plant.displayName
        let wateringDate = plant.nextWateringDate ?? today
        let fertilizingDate = Calendar.current.date(byAdding: .day, value: 14, to: plant.lastFertilized ?? plant.addedAt) ?? today
        let dustingDate = Calendar.current.date(byAdding: .day, value: 5, to: plant.lastDusted ?? plant.addedAt) ?? today

        return [
            PlantCareWidgetTask(
                id: "\(plant.id.uuidString)-watering",
                plantName: displayName,
                title: "\(displayName) gießen",
                subtitle: widgetSubtitle(for: wateringDate, today: today),
                kind: .watering,
                isDueToday: Calendar.current.isDate(wateringDate, inSameDayAs: today) || wateringDate < today
            ),
            PlantCareWidgetTask(
                id: "\(plant.id.uuidString)-fertilizing",
                plantName: displayName,
                title: "\(displayName) düngen",
                subtitle: widgetSubtitle(for: fertilizingDate, today: today),
                kind: .fertilizing,
                isDueToday: Calendar.current.isDate(fertilizingDate, inSameDayAs: today) || fertilizingDate < today
            ),
            PlantCareWidgetTask(
                id: "\(plant.id.uuidString)-dusting",
                plantName: displayName,
                title: "\(displayName) Blätter abwischen",
                subtitle: widgetSubtitle(for: dustingDate, today: today),
                kind: .dusting,
                isDueToday: Calendar.current.isDate(dustingDate, inSameDayAs: today) || dustingDate < today
            )
        ]
    }

    private func widgetSubtitle(for dueDate: Date, today: Date) -> String {
        let dueDay = Calendar.current.startOfDay(for: dueDate)
        let days = Calendar.current.dateComponents([.day], from: today, to: dueDay).day ?? 0

        switch days {
        case ..<0: return "Heute"
        case 0: return "Heute"
        case 1: return "Morgen"
        default: return "In \(days) Tagen"
        }
    }

    private func dueRank(_ subtitle: String) -> Int {
        if subtitle == "Heute" { return 0 }
        if subtitle == "Morgen" { return 1 }
        let number = subtitle
            .split(separator: " ")
            .compactMap { Int($0) }
            .first
        return number ?? 999
    }

    fileprivate static let placeholderTasks: [PlantCareWidgetTask] = [
        PlantCareWidgetTask(id: "sample-water", plantName: "Monstera", title: "Monstera gießen", subtitle: "Heute", kind: .watering, isDueToday: true),
        PlantCareWidgetTask(id: "sample-fertilize", plantName: "Maranta", title: "Maranta düngen", subtitle: "In 2 Tagen", kind: .fertilizing, isDueToday: false),
        PlantCareWidgetTask(id: "sample-dust", plantName: "Ficus", title: "Ficus Blätter abwischen", subtitle: "In 5 Tagen", kind: .dusting, isDueToday: false),
        PlantCareWidgetTask(id: "sample-cactus", plantName: "Kaktus", title: "Kaktus gießen", subtitle: "Morgen", kind: .watering, isDueToday: false),
        PlantCareWidgetTask(id: "sample-alocasia", plantName: "Alocasia", title: "Alocasia gießen", subtitle: "In 7 Tagen", kind: .watering, isDueToday: false)
    ]
}

fileprivate struct PlantCareTaskWidgetEntryView: View {
    let entry: PlantCareWidgetEntry
    @Environment(\.widgetFamily) private var widgetFamily

    var body: some View {
        switch widgetFamily {
        case .systemSmall:
            SmallPlantTaskWidget(task: entry.tasks.first)
        case .systemMedium:
            TaskListWidget(tasks: Array(entry.tasks.prefix(2)), count: entry.tasks.count, maxRows: 2, showsHeader: false)
        case .systemLarge:
            TaskListWidget(tasks: Array(entry.tasks.prefix(5)), count: entry.tasks.count, maxRows: 5)
        default:
            TaskListWidget(tasks: Array(entry.tasks.prefix(3)), count: entry.tasks.count, maxRows: 3)
        }
    }
}

private struct SmallPlantTaskWidget: View {
    let task: PlantCareWidgetTask?

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            if let task {
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 4) {
                        Image(systemName: iconName(for: task.kind))
                            .font(.system(size: 10, weight: .semibold))
                        Text(task.subtitle)
                            .font(.system(size: 11, weight: .semibold))
                    }
                    .foregroundStyle(task.isDueToday ? Color.widgetGreen : Color.widgetTextMuted)

                    Spacer(minLength: 4)

                    TaskIcon(kind: task.kind, size: 38)

                    Text(task.title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Color.widgetText)
                        .lineLimit(2)
                        .minimumScaleFactor(0.82)
                        .frame(maxWidth: 82, alignment: .leading)

                    Text(task.subtitle)
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(task.isDueToday ? Color.widgetDueRed : Color.widgetTextMuted)
                }
                .padding(14)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)

                Button(intent: CompletePlantTaskIntent(taskID: task.id)) {
                    Circle()
                        .stroke(Color.widgetCheck.opacity(0.65), lineWidth: 1.5)
                        .frame(width: 22, height: 22)
                }
                .buttonStyle(.plain)
                .padding(14)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
            } else {
                EmptyWidgetState(compact: true, large: false)
                    .padding(16)
            }
        }
        .containerBackground(for: .widget) {
            WidgetCardBackground(showLeafPattern: true)
        }
    }
}

private struct TaskListWidget: View {
    let tasks: [PlantCareWidgetTask]
    let count: Int
    let maxRows: Int
    var showsHeader: Bool = true

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            if tasks.isEmpty {
                EmptyWidgetState(compact: false, large: maxRows > 3)
                    .padding(.horizontal, maxRows > 3 ? 22 : 18)
                    .padding(.top, maxRows > 3 ? 36 : 20)
                    .padding(.bottom, maxRows > 3 ? 22 : 20)
            } else {
                VStack(alignment: .leading, spacing: maxRows > 3 ? 10 : 8) {
                    if showsHeader {
                        header
                    }

                    VStack(spacing: maxRows > 3 ? 8 : 7) {
                        ForEach(tasks.prefix(maxRows)) { task in
                            TaskRow(task: task, compact: maxRows <= 3)
                        }
                    }

                    Spacer(minLength: 0)

                    Link(destination: WidgetSharedStore.collectionURL) {
                        HStack(spacing: 5) {
                            Spacer()
                            Text("Alle Aufgaben ansehen")
                                .font(.system(size: 11, weight: .semibold))
                            Image(systemName: "chevron.right")
                                .font(.system(size: 9, weight: .bold))
                        }
                        .foregroundStyle(Color.widgetGreen)
                        .frame(maxWidth: .infinity, minHeight: maxRows > 3 ? 24 : 18)
                        .contentShape(Rectangle())
                    }
                }
                .padding(.horizontal, maxRows > 3 ? 18 : 14)
                .padding(.top, maxRows > 3 ? 36 : 14)
                .padding(.bottom, maxRows > 3 ? 18 : 14)
            }
        }
        .containerBackground(for: .widget) {
            WidgetCardBackground(showLeafPattern: true)
        }
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "leaf.fill")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Color.widgetGreen)
                .padding(.top, 1)

            VStack(alignment: .leading, spacing: 2) {
                Text("Heute zu erledigen")
                    .font(.system(size: maxRows > 3 ? 14 : 14, weight: .bold))
                    .foregroundStyle(Color.widgetText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                if maxRows > 3 {
                    Text("\(count) Aufgaben offen")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(Color.widgetTextMuted)
                        .lineLimit(1)
                }
            }

            Spacer()

            Text("\(count)")
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(Color.widgetGreen)
                .frame(width: 26, height: 26)
                .background(Color.widgetGreen.opacity(0.12), in: Circle())
        }
    }
}

private struct TaskRow: View {
    let task: PlantCareWidgetTask
    let compact: Bool
    @Environment(\.widgetRenderingMode) private var widgetRenderingMode

    var body: some View {
        Button(intent: CompletePlantTaskIntent(taskID: task.id)) {
            HStack(spacing: compact ? 8 : 10) {
                TaskIcon(kind: task.kind, size: compact ? 34 : 36)

                VStack(alignment: .leading, spacing: 2) {
                    Text(task.title)
                        .font(.system(size: compact ? 11 : 12, weight: .semibold))
                        .foregroundStyle(Color.widgetText)
                        .lineLimit(1)
                    Text(task.subtitle)
                        .font(.system(size: compact ? 10 : 11, weight: .semibold))
                        .foregroundStyle(task.isDueToday ? Color.widgetDueRed : Color.widgetTextMuted)
                        .lineLimit(1)
                }

                Spacer(minLength: 4)

                Circle()
                    .stroke(Color.widgetCheck.opacity(0.65), lineWidth: 1.5)
                    .frame(width: compact ? 18 : 20, height: compact ? 18 : 20)
            }
            .padding(.horizontal, compact ? 9 : 10)
            .padding(.vertical, compact ? 7 : 8)
            .background(rowBackground, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
        .shadow(color: Color.widgetText.opacity(0.05), radius: 7, x: 0, y: 4)
    }

    private var rowBackground: Color {
        widgetRenderingMode == .accented ? .clear : Color.widgetRowBackground
    }
}

private struct EmptyWidgetState: View {
    let compact: Bool
    let large: Bool

    var body: some View {
        if compact {
            compactLayout
        } else {
            expandedLayout
        }
    }

    private var compactLayout: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(Color.widgetGreen)

            Text("Alles erledigt")
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(Color.widgetText)
                .lineLimit(1)
                .minimumScaleFactor(0.82)

            Text("Heute ist nichts mehr fällig.")
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(Color.widgetTextMuted)
                .lineLimit(2)
                .minimumScaleFactor(0.82)

            Spacer(minLength: 2)

            EmptyStateLink(title: "Pflanze scannen", icon: "camera.fill", destination: WidgetSharedStore.scanURL, compact: true, fullWidth: true)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private var expandedLayout: some View {
        if large {
            VStack(alignment: .leading, spacing: 20) {
                HStack(alignment: .center, spacing: 14) {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 36, weight: .semibold))
                        .foregroundStyle(Color.widgetGreen)

                    VStack(alignment: .leading, spacing: 5) {
                        Text("Alles erledigt")
                            .font(.system(size: 25, weight: .bold))
                            .foregroundStyle(Color.widgetText)
                            .lineLimit(1)
                            .minimumScaleFactor(0.9)

                        Text("Heute ist nichts mehr fällig.")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(Color.widgetTextMuted)
                            .lineLimit(1)
                            .minimumScaleFactor(0.9)
                    }
                }

                LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                    EmptyStateTile(title: "Übersicht", icon: "house.fill", destination: WidgetSharedStore.homeURL)
                    EmptyStateTile(title: "Pflanze scannen", icon: "camera.fill", destination: WidgetSharedStore.scanURL)
                    EmptyStateTile(title: "Sammlung ansehen", icon: "camera.macro", destination: WidgetSharedStore.collectionURL)
                    EmptyStateTile(title: "Pflanzen entdecken", icon: "safari.fill", destination: WidgetSharedStore.discoverURL)
                }
                .frame(maxHeight: .infinity, alignment: .top)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        } else {
            HStack(alignment: .center, spacing: 18) {
                VStack(alignment: .leading, spacing: 10) {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 28, weight: .semibold))
                        .foregroundStyle(Color.widgetGreen)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Alles erledigt")
                            .font(.system(size: 21, weight: .bold))
                            .foregroundStyle(Color.widgetText)
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)

                        Text("Heute ist nichts mehr fällig.")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(Color.widgetTextMuted)
                            .lineLimit(2)
                            .minimumScaleFactor(0.85)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                VStack(spacing: 10) {
                    EmptyStateLink(title: "Pflanze scannen", icon: "camera.fill", destination: WidgetSharedStore.scanURL, compact: false, fullWidth: true)
                    EmptyStateLink(title: "Sammlung ansehen", icon: "camera.macro", destination: WidgetSharedStore.collectionURL, compact: false, fullWidth: true)
                }
                .frame(width: 180)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        }
    }
}

private struct EmptyStateLink: View {
    let title: String
    let icon: String
    let destination: URL
    let compact: Bool
    var fullWidth: Bool = false

    var body: some View {
        Link(destination: destination) {
            HStack(spacing: compact ? 6 : 8) {
                Image(systemName: icon)
                    .font(.system(size: compact ? 10 : 14, weight: .bold))
                Text(title)
                    .font(.system(size: compact ? 10 : 14, weight: .semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
            .frame(maxWidth: fullWidth ? .infinity : nil, minHeight: compact ? 28 : 42)
            .foregroundStyle(Color.widgetGreen)
            .padding(.horizontal, compact ? 8 : 14)
            .background(Color.widgetGreen.opacity(0.14), in: Capsule())
        }
    }
}

private struct EmptyStateTile: View {
    let title: String
    let icon: String
    let destination: URL

    var body: some View {
        Link(destination: destination) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 22, weight: .bold))
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)
            }
            .foregroundStyle(Color.widgetGreen)
            .frame(maxWidth: .infinity, minHeight: 82)
            .background(Color.widgetGreen.opacity(0.14), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
    }
}

private struct TaskIcon: View {
    let kind: PlantCareWidgetTask.Kind
    let size: CGFloat
    @Environment(\.widgetRenderingMode) private var widgetRenderingMode

    var body: some View {
        Image(systemName: iconName(for: kind))
            .font(.system(size: size * 0.42, weight: .medium))
            .foregroundStyle(kind == .watering ? Color.widgetGreen : Color.widgetGreen)
            .frame(width: size, height: size)
            .background(iconBackground, in: Circle())
    }

    private var iconBackground: Color {
        widgetRenderingMode == .accented ? .clear : Color.widgetGreen.opacity(0.10)
    }
}

private struct WidgetCardBackground: View {
    let showLeafPattern: Bool

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            LinearGradient(
                colors: [Color.widgetCream, Color.widgetBackgroundHighlight],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            if showLeafPattern {
                Image(systemName: "leaf.fill")
                    .font(.system(size: 92, weight: .light))
                    .foregroundStyle(Color.widgetGreen.opacity(0.08))
                    .rotationEffect(.degrees(-24))
                    .offset(x: 24, y: 25)
            }
        }
    }
}

private func iconName(for kind: PlantCareWidgetTask.Kind) -> String {
    switch kind {
    case .watering: return "drop"
    case .fertilizing: return "leaf.fill"
    case .dusting: return "sparkles"
    }
}

private extension Color {
    static let widgetCream = Color("Background")
    static let widgetBackgroundHighlight = Color("Sand")
    static let widgetRowBackground = Color("Sand").opacity(0.78)
    static let widgetGreen = Color("HTWGreen")
    static let widgetDueRed = Color("Warning")
    static let widgetText = Color("DarkGreen")
    static let widgetTextMuted = Color("SecondaryText")
    static let widgetCheck = Color("Separator")
}

struct PlantCareTaskWidget: Widget {
    let kind: String = "PlantCareTaskWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: PlantCareWidgetProvider()) { entry in
            PlantCareTaskWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Pflanzbar Aufgaben")
        .description("Zeigt deine nächsten Pflanzen-Aufgaben.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
        .contentMarginsDisabled()
    }
}


#Preview(as: .systemMedium) {
    PlantCareTaskWidget()
} timeline: {
    PlantCareWidgetEntry(date: Date(), tasks: PlantCareWidgetProvider.placeholderTasks)
}
