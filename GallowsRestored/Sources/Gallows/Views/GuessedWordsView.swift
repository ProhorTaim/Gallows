import SwiftUI

struct GuessedWordsView: View {
    let theme: GameTheme

    var body: some View {
        List(GuessedWordsStore.shared.words(for: theme.id), id: \.self) { word in
            Text(word)
        }
        .navigationTitle(theme.name)
    }
}
