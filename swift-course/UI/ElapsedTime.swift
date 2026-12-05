//
//  ElapsedTime.swift
//  swift-course
//
//  Created by mac on 5.12.2026.
//

import SwiftUI

struct ElapsedTime: View {
    // MARK: Data In
    let startTime: Date
    let endTime: Date?
    
    // MARK: - Body
    
    var body: some View {
        if let endTime {
            Text(endTime, format: .offset(to: startTime, allowedFields: [.minute, .second]))
        } else {
            // Date.now would be evaluated once, this data source keeps ticking
            Text(TimeDataSource<Date>.currentDate, format: .offset(to: startTime, allowedFields: [.minute, .second]))
        }
    }
}
