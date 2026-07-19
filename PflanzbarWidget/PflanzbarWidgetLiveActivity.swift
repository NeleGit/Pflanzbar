//
//  PflanzbarWidgetLiveActivity.swift
//  PflanzbarWidget
//
//  Created by Omid Mohammad on 09.07.26.
//

import ActivityKit
import WidgetKit
import SwiftUI

// Shared attributes (must match main app's LiveActivityAttributes.swift)
struct PlantWateringAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var status: String
        var plantsCount: Int
    }

    var plantName: String
    var roomName: String
}

struct PflanzbarWidgetLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: PlantWateringAttributes.self) { context in
            // Lock screen / banner UI
            HStack(spacing: 14) {
                Image(systemName: "leaf.fill")
                    .font(.system(size: 22))
                    .foregroundColor(.green)

                VStack(alignment: .leading, spacing: 2) {
                    Text(context.attributes.plantName)
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.white)
                    Text(context.state.status)
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.7))
                }

                Spacer()

                if context.state.plantsCount > 1 {
                    Text("+\(context.state.plantsCount - 1)")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.black)
                        .frame(width: 28, height: 28)
                        .background(Color.green)
                        .clipShape(Circle())
                }

                Image(systemName: "drop.fill")
                    .font(.system(size: 18))
                    .foregroundColor(.cyan)
            }
            .padding(16)
            .activityBackgroundTint(Color(red: 0.06, green: 0.12, blue: 0.1))
            .activitySystemActionForegroundColor(.white)

        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Image(systemName: "leaf.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.green)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Image(systemName: "drop.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.cyan)
                }
                DynamicIslandExpandedRegion(.center) {
                    Text(context.attributes.plantName)
                        .font(.system(size: 14, weight: .bold))
                }
                DynamicIslandExpandedRegion(.bottom) {
                    HStack {
                        Text(context.state.status)
                            .font(.system(size: 13))
                        Spacer()
                        Text(context.attributes.roomName)
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                    }
                }
            } compactLeading: {
                HStack(spacing: 4) {
                    Image(systemName: "leaf.fill")
                        .foregroundColor(.green)
                    Text("\(context.state.plantsCount)")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.green)
                }
            } compactTrailing: {
                HStack(spacing: 3) {
                    Image(systemName: "drop.fill")
                        .font(.system(size: 11))
                        .foregroundColor(.cyan)
                    Text(context.state.status)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.cyan)
                        .lineLimit(1)
                }
            } minimal: {
                ZStack {
                    Image(systemName: "drop.fill")
                        .foregroundColor(.cyan)
                    Text("\(context.state.plantsCount)")
                        .font(.system(size: 8, weight: .bold))
                        .foregroundColor(.white)
                        .offset(y: 2)
                }
            }
            .keylineTint(.green)
        }
    }
}
