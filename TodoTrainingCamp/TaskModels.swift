import Foundation

enum TaskPriority: String, CaseIterable, Codable, Identifiable {
    case high = "高"
    case medium = "中"
    case low = "低"

    var id: String { rawValue }
}

enum TaskCategory: String, CaseIterable, Codable, Identifiable {
    case work = "工作"
    case life = "生活"
    case study = "学习"

    var id: String { rawValue }
}

struct TaskItem: Identifiable, Codable {
    let id: UUID
    var title: String
    var deadline: Date
    var priority: TaskPriority
    var category: TaskCategory
    var isCompleted: Bool

    init(
        id: UUID = UUID(),
        title: String,
        deadline: Date,
        priority: TaskPriority,
        category: TaskCategory,
        isCompleted: Bool = false
    ) {
        self.id = id
        self.title = title
        self.deadline = deadline
        self.priority = priority
        self.category = category
        self.isCompleted = isCompleted
    }
}
