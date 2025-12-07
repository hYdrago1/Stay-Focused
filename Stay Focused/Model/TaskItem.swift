//
//  TaskItem.swift
//  Stay Focused
//
//  Created by Ivan Honcharov on 06.12.25.
//

import Foundation

struct TaskItem {
    let id = UUID()
    var title: String
    var description: String
    var deadline: Date
    var isCompleted: Bool?
}
