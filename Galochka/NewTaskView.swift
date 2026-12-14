import SwiftUI
import SwiftData

// Экран «Новая задача». Открывается окном (sheet) по кнопке «+».
// Поля формы живут только на экране (@State), в базу попадают после «Сохранить».
struct NewTaskView: View {
    var onSave: (TodoTask) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var list: TaskList = .study
    @State private var hasDue = false            // показывает или скрывает выбор срока
    @State private var due = Date.inDays(1, hour: 19)
    @State private var hasReminder = true

    // Название без пробелов и переносов по краям: «   » считается пустым.
    private var cleanTitle: String {
        title.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    init(onSave: @escaping (TodoTask) -> Void) {
        self.onSave = onSave
    }

    var body: some View {
        Form {
            Section("Что нужно сделать?") {
                TextField("Например, сдать курсовую", text: $title)
            }
            Section("Список") {
                Picker("Список", selection: $list) {
                    ForEach(TaskList.allCases) { item in
                        Text(item.rawValue).tag(item)
                    }
                }
                .pickerStyle(.segmented)
            }
            Section("Когда") {
                Toggle("Срок и напоминание", isOn: $hasDue)
                if hasDue {
                    DatePicker("Срок", selection: $due, in: Date.now...)
                    Toggle("Напомнить за 1 час", isOn: $hasReminder)
                }
            }
        }
        .navigationTitle("Новая задача")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Отмена") { dismiss() }         // закрыть окно без сохранения
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Сохранить") {
                    onSave(TodoTask(title: cleanTitle, list: list,
                                    due: hasDue ? due : nil,
                                    hasReminder: hasDue && hasReminder,
                                    isDone: false))
                    dismiss()
                }
                .disabled(cleanTitle.isEmpty)            // неактивна, пока нет названия
            }
        }
    }
}

#Preview {
    NavigationStack {
        NewTaskView { _ in }
    }
}
