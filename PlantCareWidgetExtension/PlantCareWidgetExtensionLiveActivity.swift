//
//  PlantCareWidgetExtensionLiveActivity.swift
//  PlantCareWidgetExtension
//
//  Created by Nele Heß on 16.07.26.
//

import ActivityKit
import WidgetKit
import SwiftUI

struct PlantCareWidgetExtensionAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        // Dynamic stateful properties about your activity go here!
        var emoji: String
    }

    // Fixed non-changing properties about your activity go here!
    var name: String
}

struct PlantCareWidgetExtensionLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: PlantCareWidgetExtensionAttributes.self) { context in
            // Lock screen/banner UI goes here
            VStack {
                Text("Hello \(context.state.emoji)")
            }
            .activityBackgroundTint(Color.cyan)
            .activitySystemActionForegroundColor(Color.black)

        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded UI goes here.  Compose the expanded UI through
                // various regions, like leading/trailing/center/bottom
                DynamicIslandExpandedRegion(.leading) {
                    Text("Leading")
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text("Trailing")
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text("Bottom \(context.state.emoji)")
                    // more content
                }
            } compactLeading: {
                Text("L")
            } compactTrailing: {
                Text("T \(context.state.emoji)")
            } minimal: {
                Text(context.state.emoji)
            }
            .widgetURL(URL(string: "http://www.apple.com"))
            .keylineTint(Color.red)
        }
    }
}

extension PlantCareWidgetExtensionAttributes {
    fileprivate static var preview: PlantCareWidgetExtensionAttributes {
        PlantCareWidgetExtensionAttributes(name: "World")
    }
}

extension PlantCareWidgetExtensionAttributes.ContentState {
    fileprivate static var smiley: PlantCareWidgetExtensionAttributes.ContentState {
        PlantCareWidgetExtensionAttributes.ContentState(emoji: "😀")
     }
     
     fileprivate static var starEyes: PlantCareWidgetExtensionAttributes.ContentState {
         PlantCareWidgetExtensionAttributes.ContentState(emoji: "🤩")
     }
}

#Preview("Notification", as: .content, using: PlantCareWidgetExtensionAttributes.preview) {
   PlantCareWidgetExtensionLiveActivity()
} contentStates: {
    PlantCareWidgetExtensionAttributes.ContentState.smiley
    PlantCareWidgetExtensionAttributes.ContentState.starEyes
}
