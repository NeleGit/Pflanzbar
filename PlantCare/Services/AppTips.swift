//
//  AppTips.swift
//  PlantCare
//
//  Created by Omid Mohammad on 02.07.26.
//

import TipKit

// Tip shown on the Home screen
struct HomeTip: Tip {
    @Parameter
    static var hasBeenSeen: Bool = false

    var title: Text {
        Text("Willkommen bei Pflanzbar!")
    }
    var message: Text? {
        Text("Hier siehst du deine täglichen Pflegeaufgaben und das aktuelle Wetter.")
    }
    var image: Image? {
        Image(systemName: "leaf.fill")
    }
    var rules: [Rule] {
        [#Rule(Self.$hasBeenSeen) { $0 == false }]
    }
}

// Tip shown on the Scan screen
struct ScanTip: Tip {
    @Parameter
    static var hasBeenSeen: Bool = false

    var title: Text {
        Text("Pflanze erkennen")
    }
    var message: Text? {
        Text("Richte die Kamera auf eine Pflanze oder nutze die manuelle Suche über 'Eintippen'.")
    }
    var image: Image? {
        Image(systemName: "camera.viewfinder")
    }
    var rules: [Rule] {
        [#Rule(Self.$hasBeenSeen) { $0 == false }]
    }
}

// Tip shown on the Collection screen
struct CollectionTip: Tip {
    @Parameter
    static var hasBeenSeen: Bool = false

    var title: Text {
        Text("Deine Sammlung")
    }
    var message: Text? {
        Text("Hier findest du alle gespeicherten Pflanzen. Wische nach links zum Löschen oder tippe für Details.")
    }
    var image: Image? {
        Image(systemName: "leaf.circle")
    }
    var rules: [Rule] {
        [#Rule(Self.$hasBeenSeen) { $0 == false }]
    }
}

// Tip shown on the first plant card
struct PlantCardTip: Tip {
    var title: Text {
        Text("Pflanzenkarte")
    }
    var message: Text? {
        Text("Tippe auf 'Sammlung' um die Pflanze zu speichern, oder auf das Lesezeichen für die Wunschliste.")
    }
    var image: Image? {
        Image(systemName: "plus.circle")
    }
}
