import SwiftUI

struct TaskListView: View {

    @EnvironmentObject var store: TaskStore

    @State private var showAddSheet = false
    @State private var taskToEdit: TaskItem? = nil

    @State private var showDeleteAlert = false
    @State private var taskToDelete: TaskItem? = nil

    var body: some View {
        NavigationStack {
            VStack {
                // фильтр по статусу
                Picker("状态", selection: $store.statusFilter) {
                    ForEach(TaskStore.StatusFilter.allCases) { filter in
                        Text(filter.rawValue).tag(filter)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)

                // фильтр по категории
                Picker("分类", selection: $store.categoryFilter) {
                    ForEach(TaskStore.CategoryFilter.allCases) { filter in
                        Text(filter.rawValue).tag(filter)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)

                List {
                    ForEach(store.filteredTasks()) { task in
                        TaskRowView(
                            task: task,
                            onToggleCompleted: {
                                store.toggleCompleted(for: task)
                            }
                        )
                        .swipeActions(edge: .trailing) {
                            Button {
                                taskToEdit = task
                                showAddSheet = true
                            } label: {
                                Label("编辑", systemImage: "pencil")
                            }

                            Button(role: .destructive) {
                                taskToDelete = task
                                showDeleteAlert = true
                            } label: {
                                Label("删除", systemImage: "trash")
                            }
                        }
                    }
                }
                .listStyle(.insetGrouped)
            }
            .navigationTitle("待办任务")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        taskToEdit = nil
                        showAddSheet = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showAddSheet) {
                AddEditTaskView(taskToEdit: $taskToEdit)
                    .environmentObject(store)
            }
            .alert("确定要删除这个任务吗？", isPresented: $showDeleteAlert) {
                Button("取消", role: .cancel) {}

                Button("删除", role: .destructive) {
                    if let task = taskToDelete {
                        NotificationManager.shared.cancelNotification(for: task)
                        store.delete(task: task)
                    }
                }
            } message: {
                if let task = taskToDelete {
                    Text(task.title)
                }
            }
        }
    }
}


