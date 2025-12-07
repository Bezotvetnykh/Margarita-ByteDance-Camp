import Foundation
import Combine

final class TaskStore: ObservableObject {

    @Published private(set) var tasks: [TaskItem] = []

    // Фильтрация по статусу
    enum StatusFilter: String, CaseIterable, Identifiable {
        case all = "全部"
        case completed = "已完成"
        case pending = "未完成"

        var id: String { rawValue }
    }

    @Published var statusFilter: StatusFilter = .all

    // Фильтр по категории (all + конкретные категории)
    enum CategoryFilter: String, CaseIterable, Identifiable {
        case all = "全部"
        case work = "工作"
        case life = "生活"
        case study = "学习"

        var id: String { rawValue }

        var asTaskCategory: TaskCategory? {
            switch self {
            case .all: return nil
            case .work: return .work
            case .life: return .life
            case .study: return .study
            }
        }
    }

    @Published var categoryFilter: CategoryFilter = .all

    private let storageKey = "trainingCamp_tasks_storage"

    init() {
        load()
    }

    // Готовый список для отображения: сортировка + фильтры
    func filteredTasks() -> [TaskItem] {
        var result = tasks

        switch statusFilter {
        case .all:
            break
        case .completed:
            result = result.filter { $0.isCompleted }
        case .pending:
            result = result.filter { !$0.isCompleted }
        }

        if let category = categoryFilter.asTaskCategory {
            result = result.filter { $0.category == category }
        }

        // Сортировка по дедлайну по возрастанию
        result.sort { $0.deadline < $1.deadline }
        return result
    }

    // MARK: - CRUD

    @discardableResult
    func addTask(
        title: String,
        deadline: Date,
        priority: TaskPriority,
        category: TaskCategory,
        isCompleted: Bool = false
    ) -> TaskItem {
        let item = TaskItem(
            title: title,
            deadline: deadline,
            priority: priority,
            category: category,
            isCompleted: isCompleted
        )
        tasks.append(item)
        save()
        return item
    }

    func update(task: TaskItem) {
        guard let index = tasks.firstIndex(where: { $0.id == task.id }) else { return }
        tasks[index] = task
        save()
    }

    func delete(task: TaskItem) {
        tasks.removeAll { $0.id == task.id }
        save()
    }

    func toggleCompleted(for task: TaskItem) {
        guard let index = tasks.firstIndex(where: { $0.id == task.id }) else { return }
        tasks[index].isCompleted.toggle()
        save()
    }

    // MARK: - Persistence (UserDefaults)

    private func save() {
        do {
            let data = try JSONEncoder().encode(tasks)
            UserDefaults.standard.set(data, forKey: storageKey)
        } catch {
            print("Failed to save tasks: \(error)")
        }
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey) else { return }
        do {
            tasks = try JSONDecoder().decode([TaskItem].self, from: data)
        } catch {
            print("Failed to load tasks: \(error)")
        }
    }
}
