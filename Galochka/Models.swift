import SwiftUI
import SwiftData

// Список, к которому относится задача. Цвет вычисляется из списка,
// поэтому не хранится в каждой задаче.
enum TaskList: String, CaseIterable, Identifiable {
    case study = "Учёба"
    case work = "Работа"
    case home = "Дом"

    var id: String { rawValue }

    var color: Color {
        switch self {
        case .study: return .brand
        case .work: return Color(red: 0.76, green: 0.34, blue: 0.05)   // #C2570C, контраст 4.5:1
        case .home: return Color(red: 0.07, green: 0.50, blue: 0.35)   // #12805A, контраст 4.9:1
        }
    }
}

// Одна задача. @Model — SwiftData хранит задачи между запусками.
@Model
final class TodoTask {
    var title: String
    var listRaw: String        // «Учёба», «Работа» или «Дом»
    var due: Date?             // nil — задача без срока
    var hasReminder: Bool
    var isDone: Bool
    var createdAt: Date        // порядок задач в списке

    // Удобный доступ к списку как к enum; в базе лежит строка listRaw.
    var list: TaskList {
        get { TaskList(rawValue: listRaw) ?? .study }
        set { listRaw = newValue.rawValue }
    }

    init(title: String, list: TaskList, due: Date?, hasReminder: Bool,
         isDone: Bool, createdAt: Date = .now) {
        self.title = title
        self.listRaw = list.rawValue
        self.due = due
        self.hasReminder = hasReminder
        self.isDone = isDone
        self.createdAt = createdAt
    }
}

extension Color {
    static let brand = Color(red: 0.36, green: 0.24, blue: 0.96)   // фиолетовый #5B3DF5
    static let lime = Color(red: 0.79, green: 0.95, blue: 0.30)    // лаймовый #C9F24D
    static let ink = Color(red: 0.09, green: 0.08, blue: 0.12)     // тёмный #17151F
}

extension Date {
    // Дата через несколько дней от сегодня, в нужный час.
    static func inDays(_ days: Int, hour: Int, minute: Int = 0) -> Date {
        let calendar = Calendar.current
        let day = calendar.date(byAdding: .day, value: days, to: calendar.startOfDay(for: .now)) ?? .now
        return calendar.date(bySettingHour: hour, minute: minute, second: 0, of: day) ?? day
    }
}

extension TodoTask {
    // Учебные задачи для самого первого запуска.
    static func makeSamples() -> [TodoTask] {
        let start = Date.now.addingTimeInterval(-3600)
        let items: [(String, TaskList, Date?, Bool, Bool)] = [
            ("Подготовить отчёт по маркетингу", .study, .inDays(0, hour: 18), true, false),
            ("Купить продукты на неделю", .home, .inDays(0, hour: 20), false, false),
            ("Выложить проект Галочки на GitHub", .study, .inDays(2, hour: 10), true, false),
            ("Оплатить интернет", .home, nil, false, true),
            ("Ответить заказчику по смете", .work, .inDays(0, hour: 12, minute: 30), false, true),
        ]
        return items.enumerated().map { index, item in
            TodoTask(title: item.0, list: item.1, due: item.2, hasReminder: item.3,
                     isDone: item.4, createdAt: start.addingTimeInterval(Double(index) * 60))
        }
    }
}
