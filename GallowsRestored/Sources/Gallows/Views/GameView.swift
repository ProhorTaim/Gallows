import SwiftUI

struct GameView: View {
    let theme: GameTheme

    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var progress: ProgressStore
    @StateObject private var engine = GameEngine()
    @State private var showModal: ActiveGameModal?

    private let keyboardRows: [[Character]] = [
        Array("АБВГДЕЖЗ"),
        Array("ИЙКЛМНОП"),
        Array("РСТУФХЦЧ"),
        Array("ШЩЪЫЬЭЮЯ")
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                HStack {
                    Button { dismiss() } label: {
                        Image(systemName: "chevron.left")
                            .font(.title2)
                            .frame(width: 48, height: 48)
                    }
                    .buttonStyle(.bordered)
                    .accessibilityLabel("Назад")

                    Spacer()

                    Button("Заново") {
                        engine.start(theme: theme)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.large)
                }

                HStack {
                    Text("Угаданных слов: \(progress.progress.guessedWords)")
                    Spacer(minLength: 12)
                    Text("Счёт: \(progress.progress.score)")
                }
                .font(.title3)
                .padding(.top, 36)
                .padding(.bottom, 22)

                Text(engine.maskedWord)
                    .font(.system(.title2, design: .monospaced))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 22)
                    .background(Color(uiColor: .secondarySystemBackground))

                Text("Ошибок осталось: \(max(engine.maximumErrors - engine.incorrectCount, 0))")
                    .font(.title3)
                    .foregroundStyle(.red)
                    .padding(.vertical, 12)

                HangmanView(errors: engine.incorrectCount, maximumErrors: engine.maximumErrors)
                    .frame(height: 190)

                VStack(spacing: 8) {
                    ForEach(keyboardRows.indices, id: \.self) { rowIndex in
                        HStack(spacing: 7) {
                            ForEach(keyboardRows[rowIndex], id: \.self) { letter in
                                LetterKey(
                                    letter: letter,
                                    state: keyState(for: letter),
                                    action: {
                                        engine.guess(letter)
                                        SoundPlayer.shared.play(.keyPress)
                                        checkRound()
                                    }
                                )
                                .disabled(
                                    engine.guessedLetters.contains(letter)
                                        || engine.isWon
                                        || engine.isLost
                                )
                            }
                        }
                    }

                    HStack(spacing: 48) {
                        Button {
                            engine.revealLetter()
                            checkRound()
                        } label: {
                            VStack(spacing: 2) {
                                Text("+Буква")
                                Text("-5 очков")
                            }
                            .frame(maxWidth: .infinity)
                            .frame(minHeight: 64)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.blue)
                        .disabled(engine.hintsUsed >= 4 || engine.isWon || engine.isLost)

                        Button {
                            engine.revealWord()
                            checkRound()
                        } label: {
                            VStack(spacing: 2) {
                                Text("+Слово")
                                Text("-20 очков")
                            }
                            .frame(maxWidth: .infinity)
                            .frame(minHeight: 64)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.blue)
                        .disabled(engine.hintsUsed >= 4 || engine.isWon || engine.isLost)
                    }
                    .padding(.top, 10)
                }
                .padding(.horizontal, 16)
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 16)
        }
        .scrollIndicators(.hidden)
        .background(Color(uiColor: .systemBackground))
        .toolbar(.hidden, for: .navigationBar)
        .onAppear { engine.start(theme: theme) }
        .sheet(item: $showModal) { modal in
            RoundResultView(modal: modal, engine: engine, theme: theme)
                .environmentObject(progress)
                .presentationDetents([.height(560)])
                .presentationDragIndicator(.visible)
        }
    }

    private func keyState(for letter: Character) -> LetterKey.State {
        guard engine.guessedLetters.contains(letter) else { return .unused }
        return engine.incorrectLetters.contains(letter) ? .incorrect : .correct
    }

    private func checkRound() {
        if engine.isWon {
            progress.recordWin(
                word: engine.currentWord,
                theme: theme,
                incorrectCount: engine.incorrectCount,
                hintCount: engine.hintsUsed,
                letterHintsUsed: engine.letterHintsUsed,
                wordHintsUsed: engine.wordHintsUsed
            )
            GuessedWordsStore.shared.add(engine.currentWord, theme: theme.id)
            SoundPlayer.shared.play(.victory)
            showModal = .win
        } else if engine.isLost {
            progress.recordLoss(word: engine.currentWord, theme: theme, hintCount: engine.hintsUsed)
            SoundPlayer.shared.play(.defeat)
            showModal = .lose
        }
    }
}

private struct LetterKey: View {
    enum State {
        case unused
        case correct
        case incorrect
    }

    let letter: Character
    let state: State
    let action: () -> Void

    private var fill: Color {
        switch state {
        case .unused:
            Color(uiColor: .secondarySystemBackground)
        case .correct:
            Color.green.opacity(0.55)
        case .incorrect:
            Color.red.opacity(0.55)
        }
    }

    var body: some View {
        Button(action: action) {
            Text(String(letter))
                .font(.title3)
                .frame(maxWidth: .infinity)
                .frame(height: 40)
                .background(fill, in: RoundedRectangle(cornerRadius: 12))
                .foregroundStyle(.primary)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(String(letter))
    }
}

struct HangmanView: View {
    @Environment(\.colorScheme) private var colorScheme

    let errors: Int
    let maximumErrors: Int

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                if errors > 0 {
                    GallowsScaffold()
                        .stroke(
                            Color.secondary.opacity(0.75),
                            style: StrokeStyle(lineWidth: 10, lineCap: .round, lineJoin: .round)
                        )
                        .padding(.horizontal, geometry.size.width * 0.1)
                        .padding(.vertical, geometry.size.height * 0.05)

                    Image(colorScheme == .dark ? "gallow-negate" : "gallow")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 78, height: 78)
                        .position(
                            x: geometry.size.width * 0.59,
                            y: geometry.size.height * 0.29
                        )
                }

                if errors >= maximumErrors {
                    Image(colorScheme == .dark ? "human" : "human-negate")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 74, height: 112)
                        .position(
                            x: geometry.size.width * 0.58,
                            y: geometry.size.height * 0.55
                        )
                }
            }
        }
        .accessibilityHidden(true)
    }
}

private struct GallowsScaffold: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.width * 0.28, y: rect.height * 0.9))
        path.addLine(to: CGPoint(x: rect.width * 0.72, y: rect.height * 0.9))
        path.move(to: CGPoint(x: rect.width * 0.34, y: rect.height * 0.9))
        path.addLine(to: CGPoint(x: rect.width * 0.34, y: rect.height * 0.1))
        path.addLine(to: CGPoint(x: rect.width * 0.7, y: rect.height * 0.1))
        return path
    }
}

struct RoundResultView: View {
    let modal: ActiveGameModal
    @ObservedObject var engine: GameEngine
    let theme: GameTheme

    @Environment(\.dismiss) private var dismiss
    @State private var showGuessedWords = false

    private var didWin: Bool { modal == .win }

    var body: some View {
        VStack(spacing: 22) {
            Image(systemName: didWin ? "checkmark" : "xmark")
                .font(.system(size: 44, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 80, height: 80)
                .background(didWin ? Color.green : Color.red, in: Circle())

            Text(didWin ? "Вы выиграли!" : "Вы проиграли")
                .font(.largeTitle.weight(.bold))
                .foregroundStyle(didWin ? .green : .red)

            Text(didWin ? "Вы угадали слово: \(engine.currentWord)" : "Правильное слово: \(engine.currentWord)")
                .font(.title3)
                .multilineTextAlignment(.center)

            if didWin {
                HStack(spacing: 16) {
                    Button("Далее") {
                        dismiss()
                        engine.start(theme: theme)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .buttonStyle(.borderedProminent)
                    .tint(.green)

                    Button {
                        showGuessedWords = true
                    } label: {
                        Image(systemName: "magnifyingglass")
                            .frame(width: 56, height: 56)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.blue)
                    .accessibilityLabel("Угаданные слова")
                }
            } else {
                Button("Заново") {
                    dismiss()
                    engine.start(theme: theme)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .buttonStyle(.borderedProminent)
                .tint(.red)
            }
        }
        .padding(28)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(uiColor: .systemBackground))
        .sheet(isPresented: $showGuessedWords) {
            NavigationStack {
                GuessedWordsView(theme: theme)
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Готово") { showGuessedWords = false }
                        }
                    }
            }
        }
    }
}
