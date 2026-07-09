import SwiftUI
import UIKit

struct DiscoverTip: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let text: String
    let category: String
    let readTime: String
    let icon: String
    let accent: Color

    static func == (lhs: DiscoverTip, rhs: DiscoverTip) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    var categoryAccent: Color {
        switch category {
        case "Pflanzen Basics": return .blue
        case "Häufige Fehler": return Color("HTWOrange")
        case "Good to know": return .yellow.opacity(0.82)
        case "Nachhaltig": return Color("HTWGreen")
        default: return Color("HTWGreen")
        }
    }

    var articleSubtitle: String {
        switch category {
        case "Pflanzen Basics": return "Grundlagen einfach erklärt."
        case "Häufige Fehler": return "So vermeidest du typische Pflegeprobleme."
        case "Good to know": return "Wissen, das deine Pflanzenpflege leichter macht."
        case "Nachhaltig": return "Grüner pflegen mit weniger Ressourcen."
        default: return text
        }
    }

    var previewImageCandidates: [String] {
        let explicitNames: [String]

        switch title {
        case "Gießen lernen - weniger nach Plan, mehr nach Gefühl":
            explicitNames = ["gießen lernen", "Gießen lernen", "Giessen lernen", "TipWatering"]
        case "Der richtige Standort für deine Pflanze":
            explicitNames = ["richtiger standort für pflanzen", "richtiger standort für pflanzen", "Der richtige Standort", "TipLocation", "TipLight"]
        case "Erde, Topf und Umtopfen einfach erklärt":
            explicitNames = ["erde, topf umtopfen", "Erde Topf Umtopfen", "Umtopfen", "TipSoil"]
        case "Wie oft sollte ich gießen?":
            explicitNames = ["wie oft gießen", "Wie oft sollte ich gießen", "Tipps&Tricks", "TipWateringFrequency"]
        case "Licht verstehen":
            explicitNames = ["licht verstehen", "Licht verstehen", "TipLight"]
        case "Der richtige Topf":
            explicitNames = ["richtiger topf", "Der richtige Topf", "TipPot"]
        case "Überwässern":
            explicitNames = ["überwässern", "überwässern", "Überwässern", "Ueberwaessern", "TipOverwatering"]
        case "Falscher Standort":
            explicitNames = ["falscher standort", "Falscher Standort", "TipWrongLocation"]
        case "Staub auf Blättern kann Pflanzen schwächen":
            explicitNames = ["staub schwächt pflanzen", "staub auf blättern", "staub schwächt pflanzen", "staub auf blättern", "Staub auf Blättern", "Staub auf Blaettern", "TipDust"]
        case "Pflanzen wachsen nicht das ganze Jahr gleich stark":
            explicitNames = ["pflanzen wachsen nicht das ganze jahr gleich stark", "Pflanzen wachsen nicht das ganze Jahr gleich stark", "TipGrowth"]
        case "Luftfeuchtigkeit ist für viele Zimmerpflanzen wichtig":
            explicitNames = ["Luftfeuchtigkeit wichtig", "Luftfeuchtigkeit", "TipHumidity"]
        case "Dünger ist kein Ersatz für gute Pflege":
            explicitNames = ["dünger ersatz pflege", "dünger ersatz pflege", "Dünger", "Duenger", "TipFertilizer"]
        case "Wasser sparen":
            explicitNames = ["wasser sparen", "Wasser sparen", "TipSaveWater"]
        case "Pflanzen vermehren statt neu kaufen":
            explicitNames = ["pflanzen vermehren statt neu kaufen", "Pflanzen vermehren", "TipPropagation"]
        case "Keine chemischen Pestizide":
            explicitNames = ["keine chemischen pestizide", "Keine chemischen Pestizide", "TipPesticides"]
        case "Ableger richtig bewurzeln":
            explicitNames = ["pflanzen vermehren statt neu kaufen", "Ableger richtig bewurzeln", "TipCuttings"]
        case "Alte Erde sinnvoll wiederverwenden":
            explicitNames = ["erde, topf umtopfen", "Alte Erde sinnvoll wiederverwenden", "TipReuseSoil"]
        case "Schädlinge früh erkennen":
            explicitNames = ["keine chemischen pestizide", "Schädlinge früh erkennen", "Schaedlinge frueh erkennen", "TipPests"]
        case "Wurzelfäule vermeiden":
            explicitNames = ["TipOverwatering", "überwässern", "überwässern", "Wurzelfäule vermeiden", "Wurzelfaeule vermeiden", "TipRootRot"]
        case "Dünger richtig dosieren":
            explicitNames = ["TipFertilizer", "dünger ersatz pflege", "dünger ersatz pflege", "Dünger richtig dosieren", "Duenger richtig dosieren", "TipFertilizerDose"]
        case "Luftzug erkennen":
            explicitNames = ["falscher standort", "Luftzug erkennen", "TipDraft"]
        case "Umtopfen nach dem Kauf":
            explicitNames = ["größerer Topf", "größerer Topf", "erde, topf umtopfen", "Umtopfen nach dem Kauf", "TipRepotAfterBuying"]
        case "Direkte Sonne richtig einschätzen":
            explicitNames = ["licht verstehen", "Direkte Sonne richtig einschätzen", "Direkte Sonne richtig einschaetzen", "TipDirectSun"]
        case "Zimmerpflanzen im Winter":
            explicitNames = ["pflanzen wachsen nicht das ganze jahr gleich stark", "Zimmerpflanzen im Winter", "TipWinter"]
        case "Neue Blätter richtig deuten":
            explicitNames = ["pexels-safari-consoler-3290243-11612595", "Neue Blätter richtig deuten", "Neue Blaetter richtig deuten", "TipNewLeaves"]
        default:
            explicitNames = []
        }

        return explicitNames + [title, title.replacingOccurrences(of: "?", with: "")]
    }

    var articleSections: [(title: String, body: String)] {
        switch title {
        case "Gießen lernen - weniger nach Plan, mehr nach Gefühl":
            return [
                ("Regel 1: Lieber selten, dafür gründlich", "Gieß so lange, bis unten Wasser aus dem Topf läuft. Kurze Schlucke befeuchten nur die obere Schicht und lassen die Wurzeln darunter durstig."),
                ("Regel 2: Staunässe vermeiden", "Überschüssiges Wasser nach 15 Minuten aus dem Übertopf kippen. Wurzeln, die dauerhaft im Wasser stehen, faulen."),
                ("Regel 3: Erde prüfen", "Stecke einen Finger ein bis zwei Zentimeter tief in die Erde. Erst wenn sie dort trocken ist, braucht die Pflanze meistens neues Wasser.")
            ]
        case "Der richtige Standort für deine Pflanze":
            return [
                ("Licht beobachten", "Helle Standorte sind oft gut, direkte Mittagssonne kann empfindliche Blätter aber verbrennen."),
                ("Temperatur stabil halten", "Vermeide Zugluft, kalte Fensterbänke und direkte Heizungsluft. Viele Zimmerpflanzen mögen gleichmäßige Bedingungen."),
                ("Pflanze reagieren lassen", "Blasse Blätter, lange dünne Triebe oder braune Flecken zeigen dir, dass der Standort angepasst werden sollte.")
            ]
        case "Erde, Topf und Umtopfen einfach erklärt":
            return [
                ("Passende Erde wählen", "Lockere Erde mit guter Struktur hält Wasser, ohne die Wurzeln dauerhaft nass zu machen."),
                ("Drainage ermöglichen", "Ein Topf mit Abflussloch verhindert, dass Wasser unten stehen bleibt."),
                ("Schonend umtopfen", "Topfe am besten im Frühling um und wähle nur eine leicht größere Topfgröße.")
            ]
        case "Überwässern":
            return [
                ("Typische Zeichen", "Gelbe, weiche Blätter und muffige Erde sind häufige Hinweise auf zu viel Wasser."),
                ("Sofort reagieren", "Lass die Erde antrocknen, entferne stehendes Wasser und prüfe, ob der Topf ein Abflussloch hat."),
                ("Vorbeugen", "Gieße nach Erdfeuchte statt nach Kalender und passe die Menge an Jahreszeit und Standort an.")
            ]
        case "Falscher Standort":
            return [
                ("Zu wenig Licht", "Lange, dünne Triebe und kleine neue Blätter deuten oft auf Lichtmangel hin."),
                ("Zu viel Sonne", "Braune trockene Flecken können entstehen, wenn Blätter direkte Mittagssonne abbekommen."),
                ("Besser umstellen", "Verändere den Standort schrittweise und beobachte neue Blätter über mehrere Wochen.")
            ]
        case "Wasser sparen":
            return [
                ("Zur richtigen Zeit gießen", "Morgens oder abends verdunstet weniger Wasser und die Pflanze kann Feuchtigkeit besser aufnehmen."),
                ("Gründlich statt häufig", "Selteneres, durchdringendes Gießen stärkt Wurzeln und spart Wasser."),
                ("Regenwasser nutzen", "Wenn möglich, sammle Regenwasser. Es ist weich und für viele Zimmerpflanzen gut verträglich.")
            ]
        default:
            return [
                ("Warum das wichtig ist", text),
                ("So setzt du es um", "Beobachte deine Pflanze regelmäßig und passe Pflege, Standort und Wassermenge an ihre sichtbaren Signale an."),
                ("Woran du Fortschritt erkennst", "Neue gesunde Blätter, stabile Triebe und gleichmäßig feuchte Erde zeigen, dass die Pflege besser passt.")
            ]
        }
    }

    var proTip: String {
        switch title {
        case "Gießen lernen - weniger nach Plan, mehr nach Gefühl": return "Zimmertemperatur-Wasser nutzen. Eiskaltes Wasser ist ein Schock für die Wurzeln."
        case "Licht verstehen": return "Drehe die Pflanze alle paar Wochen leicht, damit sie gleichmäßig wächst."
        case "Dünger ist kein Ersatz für gute Pflege": return "Dünge nur in der Wachstumszeit und nie auf komplett trockene Erde."
        default: return "Kleine Veränderungen wirken besser als radikale Pflegewechsel. Beobachte die Pflanze nach jeder Anpassung ein paar Tage."
        }
    }

    static let sampleTips = [
        DiscoverTip(title: "Der richtige Standort für deine Pflanze", text: "Beobachte Licht, vermeide pralle Mittagssonne und halte Abstand zu Heizung und Zugluft.", category: "Pflanzen Basics", readTime: "4 Min. Lesezeit", icon: "sun.max.fill", accent: Color("HTWOrange")),
        DiscoverTip(title: "Gießen lernen - weniger nach Plan, mehr nach Gefühl", text: "Prüfe zuerst die Erde, gieße gründlich und entferne Wasser aus dem Übertopf.", category: "Pflanzen Basics", readTime: "4 Min. Lesezeit", icon: "drop", accent: .blue),
        DiscoverTip(title: "Erde, Topf und Umtopfen einfach erklärt", text: "Die Erde muss zur Pflanze passen, der Topf braucht Abflusslöcher und Umtopfen gelingt im Frühling am besten.", category: "Pflanzen Basics", readTime: "5 Min. Lesezeit", icon: "leaf.fill", accent: Color("HTWGreen")),
        DiscoverTip(title: "Wie oft sollte ich gießen?", text: "Es gibt keine feste Regel. Finger-Test, Topfgewicht, Licht und Pflanzenart geben bessere Hinweise.", category: "Pflanzen Basics", readTime: "3 Min. Lesezeit", icon: "drop.fill", accent: .blue),
        DiscoverTip(title: "Licht verstehen", text: "Hell indirekt, Halbschatten und volle Sonne bedeuten unterschiedliche Standorte und Risiken für Blattverbrennungen.", category: "Pflanzen Basics", readTime: "3 Min. Lesezeit", icon: "sun.max.fill", accent: Color("HTWOrange")),
        DiscoverTip(title: "Der richtige Topf", text: "Drainagelöcher sind essenziell. Wähle beim Umtopfen nur zwei bis drei Zentimeter mehr Durchmesser.", category: "Pflanzen Basics", readTime: "3 Min. Lesezeit", icon: "shippingbox.fill", accent: Color("HTWGreen")),
        DiscoverTip(title: "Überwässern", text: "Dauerhaft nasse Erde nimmt Wurzeln Sauerstoff und führt oft zu gelben, schlaffen Blättern.", category: "Häufige Fehler", readTime: "3 Min. Lesezeit", icon: "exclamationmark.triangle", accent: Color("HTWOrange")),
        DiscoverTip(title: "Falscher Standort", text: "Zu dunkel führt zu langen schwachen Trieben, direkte Mittagssonne kann Blätter verbrennen.", category: "Häufige Fehler", readTime: "3 Min. Lesezeit", icon: "location.fill", accent: Color("HTWOrange")),
        DiscoverTip(title: "Staub auf Blättern kann Pflanzen schwächen", text: "Staub reduziert die Lichtaufnahme. Wische große Blätter sanft ab und kontrolliere dabei Schädlinge.", category: "Good to know", readTime: "4 Min. Lesezeit", icon: "sparkles", accent: Color("HTWGreen")),
        DiscoverTip(title: "Pflanzen wachsen nicht das ganze Jahr gleich stark", text: "Im Winter brauchen viele Pflanzen weniger Wasser und Dünger, aber weiterhin einen hellen Standort.", category: "Good to know", readTime: "4 Min. Lesezeit", icon: "calendar", accent: Color("HTWGreen")),
        DiscoverTip(title: "Luftfeuchtigkeit ist für viele Zimmerpflanzen wichtig", text: "Braune Blattspitzen können auf trockene Luft hindeuten. Tropische Pflanzen mögen gleichmäßige, feuchtere Luft.", category: "Good to know", readTime: "5 Min. Lesezeit", icon: "humidity", accent: .blue),
        DiscoverTip(title: "Dünger ist kein Ersatz für gute Pflege", text: "Prüfe zuerst Standort, Wasser und Erde. Zu viel Dünger kann Wurzeln belasten.", category: "Good to know", readTime: "4 Min. Lesezeit", icon: "leaf.circle.fill", accent: Color("HTWGreen")),
        DiscoverTip(title: "Wasser sparen", text: "Gieße morgens oder abends, lieber seltener und gründlich, und nutze wenn möglich Regenwasser.", category: "Nachhaltig", readTime: "5 Min. Lesezeit", icon: "drop.fill", accent: .blue),
        DiscoverTip(title: "Pflanzen vermehren statt neu kaufen", text: "Stecklinge, Ableger und Samen sparen Geld, Verpackung und Transportwege.", category: "Nachhaltig", readTime: "4 Min. Lesezeit", icon: "leaf.fill", accent: Color("HTWGreen")),
        DiscoverTip(title: "Keine chemischen Pestizide", text: "Kontrolliere Pflanzen früh, nutze natürliche Mittel gezielt und fördere Nützlinge.", category: "Nachhaltig", readTime: "5 Min. Lesezeit", icon: "shield.fill", accent: Color("HTWGreen")),
        DiscoverTip(title: "Ableger richtig bewurzeln", text: "Viele Pflanzen lassen sich im Wasser oder direkt in Erde vermehren, wenn der Trieb gesund ist.", category: "Nachhaltig", readTime: "4 Min. Lesezeit", icon: "scissors", accent: Color("HTWGreen")),
        DiscoverTip(title: "Alte Erde sinnvoll wiederverwenden", text: "Lockere alte Erde auf, entferne Wurzelreste und mische frische Strukturstoffe unter.", category: "Nachhaltig", readTime: "4 Min. Lesezeit", icon: "arrow.3.trianglepath", accent: Color("HTWGreen")),
        DiscoverTip(title: "Schädlinge früh erkennen", text: "Kontrolliere Blattunterseiten regelmäßig, damit Wollläuse, Thripse oder Spinnmilben nicht unbemerkt bleiben.", category: "Häufige Fehler", readTime: "4 Min. Lesezeit", icon: "magnifyingglass", accent: Color("HTWOrange")),
        DiscoverTip(title: "Wurzelfäule vermeiden", text: "Lockere Erde, Abflusslöcher und vorsichtiges Gießen schützen die Wurzeln vor dauerhafter Nässe.", category: "Häufige Fehler", readTime: "4 Min. Lesezeit", icon: "drop.triangle", accent: Color("HTWOrange")),
        DiscoverTip(title: "Dünger richtig dosieren", text: "Mehr Dünger bedeutet nicht mehr Wachstum. Zu hohe Mengen können Wurzeln und Blätter belasten.", category: "Häufige Fehler", readTime: "3 Min. Lesezeit", icon: "leaf.circle.fill", accent: Color("HTWOrange")),
        DiscoverTip(title: "Luftzug erkennen", text: "Kalte Zugluft stresst viele Zimmerpflanzen und kann zu eingerollten oder braunen Blättern führen.", category: "Häufige Fehler", readTime: "3 Min. Lesezeit", icon: "wind", accent: Color("HTWOrange")),
        DiscoverTip(title: "Umtopfen nach dem Kauf", text: "Neue Pflanzen dürfen erst ankommen. Topfe sie nur sofort um, wenn Erde oder Topf sichtbar problematisch sind.", category: "Pflanzen Basics", readTime: "4 Min. Lesezeit", icon: "shippingbox.fill", accent: Color("HTWGreen")),
        DiscoverTip(title: "Direkte Sonne richtig einschätzen", text: "Ein Südfenster ist nicht für jede Pflanze ideal. Beobachte Hitze, Schattenwurf und Blattreaktionen.", category: "Pflanzen Basics", readTime: "3 Min. Lesezeit", icon: "sun.max.fill", accent: Color("HTWOrange")),
        DiscoverTip(title: "Zimmerpflanzen im Winter", text: "Weniger Licht bedeutet langsameres Wachstum. Viele Pflanzen brauchen dann weniger Wasser und kaum Dünger.", category: "Good to know", readTime: "4 Min. Lesezeit", icon: "snowflake", accent: .blue),
        DiscoverTip(title: "Neue Blätter richtig deuten", text: "Frische Blätter sind oft heller oder weicher. Das ist normal, solange sie später kräftiger werden.", category: "Good to know", readTime: "3 Min. Lesezeit", icon: "leaf.fill", accent: Color("HTWGreen"))
    ]
}

private struct TipArticleImageView: View {
    let tip: DiscoverTip
    var cornerRadius: CGFloat = 8

    var body: some View {
        GeometryReader { proxy in
            Group {
                if let previewImageName {
                    Image(previewImageName)
                        .resizable()
                        .scaledToFill()
                } else {
                    fallback
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .clipped()
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        }
    }

    private var previewImageName: String? {
        tip.previewImageCandidates.first { UIImage(named: $0) != nil }
    }

    private var fallback: some View {
        ZStack {
            LinearGradient(
                colors: [tip.categoryAccent.opacity(0.18), Color("HTWGreen").opacity(0.06)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Image(systemName: tip.icon)
                .font(.system(size: 32, weight: .semibold))
                .foregroundColor(tip.categoryAccent.opacity(0.62))
        }
    }
}

struct FeaturedTipCard: View {
    let tip: DiscoverTip

    var body: some View {
        HStack(spacing: 0) {
            TipArticleImageView(tip: tip, cornerRadius: 0)
                .frame(width: 118, height: 178)

            VStack(alignment: .leading, spacing: 8) {
                tipCategoryLabel

                Text(tip.title)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(Color("DarkGreen"))
                    .lineLimit(4)
                    .fixedSize(horizontal: false, vertical: true)

                Text(tip.text)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(Color("DarkGreen").opacity(0.58))
                    .lineLimit(3)

                HStack(spacing: 5) {
                    Text("Mehr erfahren")
                    Image(systemName: "arrow.right")
                }
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(Color("HTWGreen"))
                .padding(.top, 2)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity, minHeight: 178, maxHeight: 178)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .shadow(color: Color("DarkGreen").opacity(0.08), radius: 12, x: 0, y: 6)
    }

    private var tipCategoryLabel: some View {
        HStack(spacing: 5) {
            Image(systemName: tip.icon)
            Text(tip.category)
        }
        .font(.system(size: 12, weight: .bold))
        .foregroundColor(tip.categoryAccent)
    }
}

struct TipListCard: View {
    let tip: DiscoverTip

    var body: some View {
        HStack(spacing: 12) {
            TipArticleImageView(tip: tip)
                .frame(width: 88, height: 88)

            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 5) {
                    Image(systemName: tip.icon)
                    Text(tip.category)
                }
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(tip.categoryAccent)

                Text(tip.title)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(Color("DarkGreen"))
                    .lineLimit(3)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: 5) {
                    Image(systemName: "clock")
                    Text(tip.readTime)
                }
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(Color("DarkGreen").opacity(0.46))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(12)
        .frame(maxWidth: .infinity, minHeight: 112, alignment: .leading)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay(alignment: .leading) {
            RoundedRectangle(cornerRadius: 8)
                .fill(tip.categoryAccent)
                .frame(width: 4)
        }
        .shadow(color: Color("DarkGreen").opacity(0.06), radius: 10, x: 0, y: 5)
    }
}

struct DiscoverTipCard: View {
    let tip: DiscoverTip

    var body: some View {
        HStack(spacing: 10) {
            TipArticleImageView(tip: tip)
                .frame(width: 58, height: 76)

            VStack(alignment: .leading, spacing: 5) {
                Text(tip.title)
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(Color("DarkGreen"))
                    .lineLimit(3)
                    .fixedSize(horizontal: false, vertical: true)

                Text(tip.text)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(Color("DarkGreen").opacity(0.58))
                    .lineLimit(2)

                HStack(spacing: 4) {
                    Text("Mehr erfahren")
                    Image(systemName: "arrow.right")
                }
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(Color("HTWGreen"))
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassBox(cornerRadius: 8)
    }
}

struct TipFilterDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @State private var selectedTipArticle: DiscoverTip?

    let title: String
    let tips: [DiscoverTip]

    private var displayTitle: String {
        title == "Alle Themen" ? "Alle Tipps" : title
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                header

                VStack(spacing: 12) {
                    ForEach(tips) { tip in
                        Button {
                            selectedTipArticle = tip
                        } label: {
                            TipListCard(tip: tip)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 54)
            .padding(.bottom, 116)
        }
        .background(BackgroundView())
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .navigationDestination(item: $selectedTipArticle) { tip in
            TipArticleDetailView(tip: tip) {
                selectedTipArticle = nil
            }
        }
        .simultaneousGesture(
            DragGesture(minimumDistance: 16)
                .onEnded { value in
                    guard selectedTipArticle == nil,
                          value.startLocation.x < 70,
                          value.translation.width > 80,
                          abs(value.translation.height) < 60 else { return }
                    dismiss()
                }
        )
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 14) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.92) : Color("DarkGreen"))
                    .frame(width: 42, height: 42)
                    .background {
                        Circle()
                            .fill(.ultraThinMaterial)
                        Circle()
                            .fill(colorScheme == .dark ? Color.white.opacity(0.06) : Color.white.opacity(0.4))
                    }
                    .clipShape(Circle())
                    .shadow(color: Color("DarkGreen").opacity(colorScheme == .dark ? 0.18 : 0.08), radius: 8, x: 0, y: 4)
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 6) {
                Text(displayTitle)
                    .font(.system(size: 29, weight: .bold))
                    .foregroundColor(Color("DarkGreen"))
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)

                Text("\(tips.count) Artikel")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(Color("DarkGreen").opacity(0.58))
            }

            Spacer()
        }
    }
}

struct TipArticleDetailView: View {
    @Environment(\.colorScheme) private var colorScheme

    let tip: DiscoverTip
    let onClose: () -> Void

    @State private var helpfulSelection: HelpfulSelection?

    private enum HelpfulSelection {
        case yes
        case okay
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {
                articleHeader

                VStack(alignment: .leading, spacing: 22) {
                    TipArticleImageView(tip: tip)
                        .frame(height: 170)

                    categoryLabel

                    Text(tip.title)
                        .font(.system(size: 27, weight: .bold))
                        .foregroundColor(Color("DarkGreen"))
                        .fixedSize(horizontal: false, vertical: true)

                    metaRow

                    Divider()
                        .background(Color("DarkGreen").opacity(0.12))

                    Text(tip.articleSubtitle)
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(Color("DarkGreen").opacity(0.62))
                        .fixedSize(horizontal: false, vertical: true)

                    Text(tip.text)
                        .font(.system(size: 17, weight: .medium))
                        .lineSpacing(5)
                        .foregroundColor(Color("DarkGreen").opacity(0.66))
                        .fixedSize(horizontal: false, vertical: true)

                    VStack(alignment: .leading, spacing: 20) {
                        ForEach(tip.articleSections, id: \.title) { section in
                            VStack(alignment: .leading, spacing: 9) {
                                Text(section.title)
                                    .font(.system(size: 19, weight: .bold))
                                    .foregroundColor(Color("DarkGreen"))

                                Text(section.body)
                                    .font(.system(size: 16, weight: .medium))
                                    .lineSpacing(5)
                                    .foregroundColor(Color("DarkGreen").opacity(0.66))
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }

                    proTipBox
                    helpfulBox
                }
                .padding(22)
                .background(.ultraThinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .padding(.horizontal, 16)
                .padding(.top, 12)
            }
            .padding(.bottom, 40)
        }
        .background(BackgroundView())
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .contentShape(Rectangle())
        .simultaneousGesture(
            DragGesture(minimumDistance: 16)
                .onEnded { value in
                    guard value.startLocation.x < 70,
                          value.translation.width > 80,
                          abs(value.translation.height) < 70 else { return }
                    onClose()
                }
        )
    }

    private var articleHeader: some View {
        ZStack(alignment: .topLeading) {
            Color.clear
                .frame(height: 96)

            Button {
                onClose()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.92) : Color("DarkGreen"))
                    .frame(width: 42, height: 42)
                    .background {
                        Circle()
                            .fill(.ultraThinMaterial)
                        Circle()
                            .fill(colorScheme == .dark ? Color.white.opacity(0.06) : Color.white.opacity(0.4))
                    }
                    .clipShape(Circle())
                    .shadow(color: Color("DarkGreen").opacity(colorScheme == .dark ? 0.18 : 0.08), radius: 8, x: 0, y: 4)
            }
            .buttonStyle(.plain)
            .padding(.top, 52)
            .padding(.leading, 18)
        }
    }

    private var categoryLabel: some View {
        HStack(spacing: 6) {
            Image(systemName: tip.icon)
            Text(tip.category)
        }
        .font(.system(size: 14, weight: .bold))
        .foregroundColor(tip.categoryAccent)
    }

    private var metaRow: some View {
        HStack(spacing: 16) {
            Label(tip.readTime, systemImage: "clock")
            Label("Pflanzbar Redaktion", systemImage: "leaf")
        }
        .font(.system(size: 14, weight: .semibold))
        .foregroundColor(Color("DarkGreen").opacity(0.44))
    }

    private var proTipBox: some View {
        HStack(alignment: .top, spacing: 13) {
            Image(systemName: "lightbulb")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(Color("HTWGreen"))
                .frame(width: 30, height: 30)

            VStack(alignment: .leading, spacing: 5) {
                Text("PROFI-TIPP")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(Color("HTWGreen"))

                Text(tip.proTip)
                    .font(.system(size: 15, weight: .semibold))
                    .lineSpacing(3)
                    .foregroundColor(Color("DarkGreen").opacity(0.72))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color("HTWGreen").opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }

    private var helpfulBox: some View {
        VStack(spacing: 14) {
            Text("War das hilfreich?")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(Color("DarkGreen"))

            HStack(spacing: 12) {
                helpfulButton(title: "Ja", icon: "heart", selection: .yes)
                helpfulButton(title: "Geht so", icon: nil, selection: .okay)
            }

            if helpfulSelection != nil {
                Text("Danke für dein Feedback.")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(Color("DarkGreen").opacity(0.54))
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .shadow(color: Color("DarkGreen").opacity(0.06), radius: 10, x: 0, y: 5)
    }

    private func helpfulButton(title: String, icon: String?, selection: HelpfulSelection) -> some View {
        let isSelected = helpfulSelection == selection

        return Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                helpfulSelection = selection
            }
        } label: {
            HStack(spacing: 6) {
                if let icon {
                    Image(systemName: icon)
                }
                Text(title)
            }
            .font(.system(size: 14, weight: .bold))
            .foregroundColor(isSelected ? .white : Color("DarkGreen").opacity(0.72))
            .padding(.horizontal, 22)
            .padding(.vertical, 10)
            .background(isSelected ? Color("HTWGreen") : Color.white.opacity(0.86))
            .clipShape(Capsule())
            .overlay {
                Capsule()
                    .stroke(isSelected ? Color("HTWGreen") : Color("DarkGreen").opacity(0.12), lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
    }
}
