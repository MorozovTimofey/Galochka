import SwiftUI
import SwiftData

// Карточка задачи. Открывается нажатием на строку списка.
struct TaskDetailView: View {
    @Bindable var task: TodoTask  // задача из SwiftData: изменения сохраняются в базе

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(spacing: 6) {
                Circle().fill(task.list.color).frame(width: 10, height: 10)
                Text(task.list.rawValue)
            }
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(task.list.color)

            Text(task.title)
                .font(.largeTitle.bold())
                .strikethrough(task.isDone)
                .foregroundStyle(task.isDone ? Color.secondary : Color.primary)

            if let due = task.due {
                Label {
                    Text(due, format: .dateTime.day().month(.wide).hour().minute())
                } icon: {
                    Image(systemName: "clock")
                }
            } else {
                Label("Без срока", systemImage: "clock")
            }

            Label(task.hasReminder ? "Напомним за 1 час" : "Без напоминания",
                  systemImage: task.hasReminder ? "bell.fill" : "bell.slash")

            if task.isDone {
                Text("Галочка поставлена! Задача в разделе «Готово».")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.ink)
                    .padding(12)
                    .background(Color.lime, in: RoundedRectangle(cornerRadius: 12))
            }

            Spacer()

            Button {
                withAnimation { task.isDone.toggle() }
            } label: {
                Label(task.isDone ? "Снять галочку" : "Отметить сделанной",
                      systemImage: task.isDone ? "arrow.uturn.backward" : "checkmark")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
            }
            .buttonStyle(.borderedProminent)
            .tint(task.isDone ? Color.ink : Color.brand)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .navigationTitle("Задача")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    let container = try! ModelContainer(for: TodoTask.self,
                                        configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    let task = TodoTask.makeSamples()[0]
    container.mainContext.insert(task)
    return NavigationStack {
        TaskDetailView(task: task)
    }
    .modelContainer(container)
}
