import SwiftUI

struct AddEditTaskView: View {

    @EnvironmentObject var store: TaskStore
    @Environment(\.dismiss) private var dismiss

    // nil → создаём новую; не nil → редактируем существующую
    @Binding var taskToEdit: TaskItem?

    @State private var title: String = ""
    @State private var deadline: Date = Date().addingTimeInterval(60 * 60)
    @State private var priority: TaskPriority = .medium
    @State private var category: TaskCategory = .work
    @State private var isCompleted: Bool = false

    var body: some View {
        NavigationStack {
            Form {
                Section("基本信息") {
                    TextField("标题", text: $title)

                    DatePicker(
                        "截止时间",
                        selection: $deadline,
                        displayedComponents: [.date, .hourAndMinute]
                    )
                }

                Section("属性") {
                    Picker("优先级", selection: $priority) {
                        ForEach(TaskPriority.allCases) { p in
                            Text(p.rawValue).tag(p)
                        }
                    }

                    Picker("分类", selection: $category) {
                        ForEach(TaskCategory.allCases) { c in
                            Text(c.rawValue).tag(c)
                        }
                    }

                    Toggle("已完成", isOn: $isCompleted)
                }
            }
            .navigationTitle(taskToEdit == nil ? "添加任务" : "编辑任务")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        save()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .onAppear {
                if let task = taskToEdit {
                    title = task.title
                    deadline = task.deadline
                    priority = task.priority
                    category = task.category
                    isCompleted = task.isCompleted
                }
            }
        }
    }

    private func save() {
        let trimmed = title.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }

        if var editing = taskToEdit {
            // редактирование
            NotificationManager.shared.cancelNotification(for: editing)

            editing.title = trimmed
            editing.deadline = deadline
            editing.priority = priority
            editing.category = category
            editing.isCompleted = isCompleted

            store.update(task: editing)

            if !editing.isCompleted {
                NotificationManager.shared.scheduleNotification(for: editing)
            }

            taskToEdit = nil
        } else {
            // создание
            let newTask = store.addTask(
                title: trimmed,
                deadline: deadline,
                priority: priority,
                category: category,
                isCompleted: isCompleted
            )

            if !newTask.isCompleted {
                NotificationManager.shared.scheduleNotification(for: newTask)
            }
        }

        dismiss()
    }
}
