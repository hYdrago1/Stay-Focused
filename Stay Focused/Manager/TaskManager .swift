//
//  TaskManager .swift
//  Stay Focused
//
//  Created by Ivan Honcharov on 06.12.25.
//


final class TaskManager {
    static let shared = TaskManager()

    private(set) var tasks: [TaskItem] = []

    private init() {}

    func add(_ task: TaskItem) {
        tasks.append(task)
    }

    func update(_ task: TaskItem) {
        if let index = tasks.firstIndex(where: { $0.id == task.id }) {
            tasks[index] = task
        }
    }

    func remove(at index: Int) {
        tasks.remove(at: index)
    }
}
