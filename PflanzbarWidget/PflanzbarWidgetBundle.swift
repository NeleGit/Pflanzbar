//
//  PflanzbarWidgetBundle.swift
//  PflanzbarWidget
//
//  Created by Omid Mohammad on 09.07.26.
//

import WidgetKit
import SwiftUI

@main
struct PflanzbarWidgetBundle: WidgetBundle {
    var body: some Widget {
        PflanzbarWidget()
        PflanzbarWidgetControl()
        PflanzbarWidgetLiveActivity()
    }
}
