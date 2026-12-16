import SwiftUI

struct ThemeSelectionView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedTheme: GameTheme?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 8) {
                    HStack(spacing: 8) {
                        Button("Закрыть") { dismiss() }.frame(maxWidth: .infinity).frame(height: 48)
                            .background(.secondary.opacity(0.18), in: Capsule())
                        Text("Выбрать тему").font(.title3.bold()).frame(maxWidth: .infinity).frame(height: 48)
                            .background(.secondary.opacity(0.18), in: Capsule())
                        Button("Изменить") {}.frame(maxWidth: .infinity).frame(height: 48)
                            .background(.secondary.opacity(0.18), in: Capsule())
                    }.padding(.horizontal)

                    ForEach(ThemeCatalog.themes) { theme in
                        let guessed = GuessedWordsStore.shared.words(for: theme.id).count
                        Button {
                            selectedTheme = theme
                            dismiss()
                        } label: {
                            HStack {
                                Text(theme.name).foregroundStyle(.blue)
                                Spacer()
                                Text("\(guessed)/\(theme.wordCount)")
                                    .foregroundStyle(.secondary)
                                Image(systemName: guessed == theme.wordCount ? "checkmark.circle.fill" : "checkmark.circle")
                                    .foregroundStyle(guessed == theme.wordCount ? .green : .blue)
                            }.frame(height: 54).padding(.horizontal)
                        }
                        Divider()
                    }
                }.padding(.top, 8)
            }.navigationBarHidden(true)
        }
    }
}
