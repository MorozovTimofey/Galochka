import SwiftUI
import SwiftData

// Главный экран «Сегодня»: прогресс, задачи «Нужно сделать» и «Готово».
struct TodayView: View {
    @Query(sort: \TodoTask.createdAt) private var tasks: [TodoTask]   // задачи из SwiftData
    @Environment(\.modelContext) private var context
    @AppStorage("didSeedSamples") private var didSeedSamples = false
    @State private var showNewTask = false      // открыто ли окно «Новая задача»
    @State private var lastAdded: String?       // название только что добавленной задачи

    private var doneCount: Int { tasks.filter { $0.isDone }.count }

    // Демо-режимы для автоматической проверки в GitHub Actions:
    // приложение запускают с аргументом, и оно само открывает нужный экран.
    private func runDemoMode() {
        let args = ProcessInfo.processInfo.arguments
        if args.contains("-demoAdd") {
            let task = TodoTask(title: "Забрать посылку", list: .home,
                                due: .inDays(1, hour: 19), hasReminder: true, isDone: false)
            context.insert(task)
            try? context.save()
            withAnimation { lastAdded = task.title }
        }
        if args.contains("-demoDone"), let first = tasks.first(where: { !$0.isDone }) {
            first.isDone = true
            try? context.save()
        }
        if args.contains("-demoNewTask") {
            showNewTask = true
        }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ProgressCard(done: doneCount, total: tasks.count)
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                }
                Section("Нужно сделать") {
                    ForEach(tasks) { task in
                        if !task.isDone {
                            NavigationLink {
                                TaskDetailView(task: task)
                            } label: {
                                TaskRow(task: task)
                            }
                        }
                    }
                }
                Section("Готово") {
                    ForEach(tasks) { task in
                        if task.isDone {
                            NavigationLink {
                                TaskDetailView(task: task)
                            } label: {
                                TaskRow(task: task)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Сегодня")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showNewTask = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundStyle(Color.brand)
                    }
                    .accessibilityLabel("Новая задача")   // VoiceOver: понятное имя кнопки «+»
                }
            }
            .sheet(isPresented: $showNewTask) {
                NavigationStack {
                    NewTaskView { newTask in
                        context.insert(newTask)        // новая запись в SwiftData
                        withAnimation { lastAdded = newTask.title }
                    }
                }
            }
            .task {
                // Учебные задачи — только при самом первом запуске.
                if !didSeedSamples {
                    if tasks.isEmpty {
                        TodoTask.makeSamples().forEach { context.insert($0) }
                        try? context.save()
                    }
                    didSeedSamples = true
                }
                runDemoMode()
            }
            .safeAreaInset(edge: .bottom) {
                if let title = lastAdded {
                    AddedBanner(title: title) {
                        withAnimation { lastAdded = nil }
                    }
                }
            }
        }
    }
}

// Плашка внизу после сохранения: что добавлено и где искать.
struct AddedBanner: View {
    let title: String
    var onClose: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "checkmark.circle.fill").foregroundStyle(Color.lime)
            VStack(alignment: .leading, spacing: 2) {
                Text("Добавлено в «Нужно сделать»").font(.subheadline.bold())
                Text(title).font(.caption).lineLimit(1).opacity(0.75)
            }
            Spacer()
            Button("ОК", action: onClose)
                .font(.subheadline.bold())
                .foregroundStyle(Color.lime)
                .frame(minWidth: 44, minHeight: 44)   // зона нажатия не меньше 44 × 44
        }
        .padding(14)
        .foregroundStyle(Color.white)
        .background(Color.ink, in: RoundedRectangle(cornerRadius: 18))
        .padding(.horizontal)
    }
}

// Строка списка: кружок, название, список, время, колокольчик.
struct TaskRow: View {
    let task: TodoTask

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: task.isDone ? "checkmark.circle.fill" : "circle")
                .font(.title2)
                .foregroundStyle(task.isDone ? Color.brand : Color.secondary)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(task.title)
                    .font(.body.weight(.semibold))
                    .strikethrough(task.isDone)
                    .foregroundStyle(task.isDone ? Color.secondary : Color.primary)
                HStack(spacing: 10) {
                    HStack(spacing: 4) {
                        Circle().fill(task.list.color).frame(width: 8, height: 8)
                        Text(task.list.rawValue)
                    }
                    if let due = task.due {
                        Label {
                            if Calendar.current.isDateInToday(due) {
                                Text(due, format: .dateTime.hour().minute())
                            } else {
                                Text(due, format: .dateTime.day().month().hour().minute())
                            }
                        } icon: {
                            Image(systemName: "clock")
                        }
                    }
                    if task.hasReminder {
                        Image(systemName: "bell.fill")
                            .foregroundStyle(Color.brand)
                            .accessibilityLabel("С напоминанием")
                    }
                }
                .font(.caption)
                .foregroundStyle(Color.secondary)
            }
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)              // строка читается целиком
        .accessibilityValue(task.isDone ? "Сделано" : "Не сделано")
    }
}

// Тёмная карточка прогресса «2 из 5 сделано».
struct ProgressCard: View {
    let done: Int
    let total: Int
    @ScaledMetric private var ring: CGFloat = 58   // кольцо растёт вместе с крупным шрифтом

    private var part: Double { total == 0 ? 0 : Double(done) / Double(total) }

    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle().stroke(Color.white.opacity(0.15), lineWidth: 8)
                Circle()
                    .trim(from: 0, to: part)
                    .stroke(Color.lime, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Text("\(Int(part * 100))%").font(.subheadline.bold())
            }
            .frame(width: ring, height: ring)
            VStack(alignment: .leading, spacing: 2) {
                Text("\(done) из \(total) сделано").font(.title3.bold())
                Text(done == total ? "День закрыт!" : "Хороший темп, продолжайте")
                    .font(.subheadline)
                    .opacity(0.7)
            }
            Spacer()
        }
        .padding(18)
        .foregroundStyle(Color.white)
        .background(Color.ink, in: RoundedRectangle(cornerRadius: 24))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Прогресс: \(done) из \(total) сделано")
    }
}

#Preview {
    TodayView()
        .modelContainer(for: TodoTask.self, inMemory: true)
}
