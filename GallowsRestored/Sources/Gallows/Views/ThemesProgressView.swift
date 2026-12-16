import SwiftUI

struct ThemesProgressView: View {
    @EnvironmentObject private var progress: ProgressStore

    var body: some View {
        List(ThemeCatalog.themes) { theme in
            let guessed = progress.themes.guessedCount(for: theme.id)
            NavigationLink { GuessedWordsView(theme: theme) } label: {
                VStack(alignment:.leading,spacing:8) {
                    HStack {
                        Text(theme.name)
                        Spacer()
                        Text("\(guessed)/\(theme.wordCount)")
                    }
                    ProgressView(value: Double(guessed)/Double(theme.wordCount))
                }
            }.padding(.vertical,6)
        }.navigationTitle("Прогресс тем")
    }
}
