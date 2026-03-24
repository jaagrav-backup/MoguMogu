//
//  RelationshipSpanWidgetBundle.swift
//  RelationshipSpanWidget
//
//  Created by Jaagrav Seal on 24/03/26.
//

import WidgetKit
import SwiftUI

@main
struct RelationshipSpanWidgetBundle: WidgetBundle {
    var body: some Widget {
        DaysSinceFirstDateWidget()
        DaysUntilAnniversaryWidget()
    }
}
