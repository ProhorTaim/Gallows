import Foundation

struct GameTheme: Identifiable, Hashable, Codable {
    let id: String
    let name: String
    let words: [String]

    var wordCount: Int { words.count }
}

enum ThemeCatalog {
    static let themes: [GameTheme] = [
        GameTheme(id: "satellites", name: "Планеты спутники", words: ["МАРС", "ВЕНЕРА", "ЮПИТЕР", "САТУРН", "ЛУНА", "ПЛУТОН", "УРАН", "НЕПТУН"]),
        GameTheme(id: "professions", name: "Профессии", words: ["ВРАЧ", "ПИЛОТ", "ПОВАР", "УЧИТЕЛЬ", "ИНЖЕНЕР", "ХУДОЖНИК", "ПРОГРАММИСТ", "АРХИТЕКТОР"]),
        GameTheme(id: "birds", name: "Птицы", words: ["ВОРОНА", "СОКОЛ", "ОРЕЛ", "СОВА", "ПИНГВИН", "АИСТ", "ГОЛУБЬ", "ВОРОБЕЙ"]),
        GameTheme(id: "plants", name: "Растения", words: ["РОМАШКА", "КЛЕН", "ДУБ", "БЕРЕЗА", "РОЗА", "ТЮЛЬПАН", "ЛИЛИЯ", "КАКТУС"]),
        GameTheme(id: "rivers", name: "Реки России", words: ["ВОЛГА", "ЕНИСЕЙ", "ЛЕНА", "АМУР", "ОБЬ", "НЕВА", "ДОН", "КУБАНЬ"]),
        GameTheme(id: "fish", name: "Рыбы", words: ["ЩУКА", "СОМ", "ОКУНЬ", "КАРП", "СЕЛЬДЬ", "ТУНЕЦ", "АКУЛА", "ЛОСОСЬ"]),
        GameTheme(id: "constellations", name: "Созвездия", words: ["ОРИОН", "ЛЕВ", "ДРАКОН", "ПЕГАС", "ЦЕФЕЙ", "ВОЗНИЧИЙ", "ЛИРА", "ВОЛК"]),
        GameTheme(id: "sports", name: "Спорт", words: ["ФУТБОЛ", "ХОККЕЙ", "БОКС", "ПЛАВАНИЕ", "ТЕННИС", "БЕГ", "БОРЬБА", "ГОЛЬФ"]),
        GameTheme(id: "test", name: "Тест", words: ["ТУРМАЛИН", "МАТЕРИНКА", "КАРАНДАШ", "СОЛНЦЕ", "КНИГА", "ПЧЕЛА"]),
        GameTheme(id: "chemistry", name: "Химические элементы", words: ["ВОДОРОД", "КИСЛОРОД", "УГЛЕРОД", "АЗОТ", "ЖЕЛЕЗО", "МЕДЬ", "ЗОЛОТО", "СЕРЕБРО"])
    ]
}
