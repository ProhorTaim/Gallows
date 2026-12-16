import SwiftUI

struct GameView: View {
    let theme: GameTheme
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var progress: ProgressStore
    @StateObject private var engine = GameEngine()
    @State private var showModal: ActiveGameModal?

    private let letters = ["ЙЦУКЕНГШЩЗ", "ФЫВАПРОЛДЖЭ", "ЯЧСМИТЬБЮ", "ШЩЪЫЬЭЮЯ"]

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button { dismiss() } label: { Image(systemName: "chevron.left").font(.title2.bold()) }
                Spacer()
                Button("Заново") { engine.start(theme: theme) }.buttonStyle(.bordered).controlSize(.large)
            }.padding(.horizontal).padding(.top, 8)

            HStack {
                VStack(alignment: .leading) { Text("Угаданных слов: \(progress.progress.guessedWords)") }
                Spacer()
                VStack(alignment: .trailing) { Text("Счёт: \(progress.progress.score)") }
            }.font(.title3).padding()

            Text(engine.maskedWord)
                .font(.system(size: 34, weight: .bold, design: .monospaced))
                .frame(maxWidth: .infinity).frame(height: 88)
                .background(Color(uiColor: .secondarySystemBackground))
                .padding(.bottom, 8)

            Text("Ошибок осталось: \(max(6 - engine.incorrectCount, 0))")
                .foregroundStyle(.red).font(.title3).padding(.vertical, 8)

            HangmanView(errors: engine.incorrectCount)
                .frame(height: 240)

            VStack(spacing: 8) {
                ForEach(Array(letters.enumerated()), id: \.offset) { _, row in
                    HStack(spacing: 7) {
                        ForEach(Array(row), id: \.self) { character in
                            Button(String(character)) {
                                engine.guess(character)
                                SoundPlayer.shared.play(.keyPress)
                                checkRound()
                            }
                            .font(.title3)
                            .frame(maxWidth: .infinity).frame(height: 54)
                            .background(keyColor(character))
                            .foregroundStyle(.primary)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .disabled(engine.guessedLetters.contains(character) || engine.isWon || engine.isLost)
                        }
                    }
                }

                HStack(spacing: 12) {
                    Button { engine.revealLetter(); checkRound() } label: {
                        VStack { Text("+Буква"); Text("-5 очков") }
                            .frame(maxWidth: .infinity).frame(height: 82)
                            .background(.blue).foregroundStyle(.white).clipShape(RoundedRectangle(cornerRadius: 18))
                    }
                    Button { engine.revealWord(); checkRound() } label: {
                        VStack { Text("+Слово"); Text("-20 очков") }
                            .frame(maxWidth: .infinity).frame(height: 82)
                            .background(.blue).foregroundStyle(.white).clipShape(RoundedRectangle(cornerRadius: 18))
                    }
                }.padding(.top, 8)
            }.padding(.horizontal, 16)
        }
        .navigationBarHidden(true)
        .onAppear { engine.start(theme: theme) }
        .sheet(item: $showModal) { modal in
            RoundResultView(modal: modal, engine: engine, theme: theme)
                .environmentObject(progress)
        }
    }

    private func keyColor(_ letter: Character) -> Color {
        if engine.guessedLetters.contains(letter) {
            return engine.incorrectLetters.contains(letter) ? .red.opacity(0.75) : .green.opacity(0.75)
        }
        return Color(uiColor: .secondarySystemBackground)
    }

    private func checkRound() {
        if engine.isWon {
            progress.recordWin(word: engine.currentWord, theme: theme, incorrectCount: engine.incorrectCount, hintCount: engine.hintsUsed)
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

struct HangmanView: View {
    let errors: Int
    var body: some View {
        ZStack {
            Canvas { context, size in
                let w = size.width
                let h = size.height
                var path = Path()
                path.move(to: CGPoint(x: w * 0.28, y: h * 0.92))
                path.addLine(to: CGPoint(x: w * 0.28, y: h * 0.08))
                path.addLine(to: CGPoint(x: w * 0.68, y: h * 0.08))
                path.addLine(to: CGPoint(x: w * 0.68, y: h * 0.20))
                context.stroke(path, with: .foreground, style: StrokeStyle(lineWidth: 12, lineCap: .round, lineJoin: .round))

                if errors >= 1 {
                    var rope = Path()
                    rope.move(to: CGPoint(x: w * 0.68, y: h * 0.20))
                    rope.addLine(to: CGPoint(x: w * 0.68, y: h * 0.34))
                    context.stroke(rope, with: .foreground, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                }
                if errors >= 2 { context.stroke(Circle().path(in: CGRect(x: w*0.61, y:h*0.34, width:w*0.14, height:w*0.14)), with: .foreground, lineWidth: 7) }
                if errors >= 3 { var p=Path(); p.move(to: CGPoint(x:w*0.68,y:h*0.48)); p.addLine(to: CGPoint(x:w*0.68,y:h*0.68)); context.stroke(p, with:.foreground,lineWidth:7) }
                if errors >= 4 { var p=Path(); p.move(to: CGPoint(x:w*0.68,y:h*0.52)); p.addLine(to: CGPoint(x:w*0.56,y:h*0.60)); context.stroke(p, with:.foreground,lineWidth:7) }
                if errors >= 5 { var p=Path(); p.move(to: CGPoint(x:w*0.68,y:h*0.52)); p.addLine(to: CGPoint(x:w*0.80,y:h*0.60)); context.stroke(p, with:.foreground,lineWidth:7) }
                if errors >= 6 { var p=Path(); p.move(to: CGPoint(x:w*0.68,y:h*0.68)); p.addLine(to: CGPoint(x:w*0.58,y:h*0.84)); p.move(to: CGPoint(x:w*0.68,y:h*0.68)); p.addLine(to: CGPoint(x:w*0.78,y:h*0.84)); context.stroke(p, with:.foreground,lineWidth:7) }
            }
        }
    }
}

struct RoundResultView: View {
    let modal: ActiveGameModal
    @ObservedObject var engine: GameEngine
    let theme: GameTheme
    @EnvironmentObject private var progress: ProgressStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            if modal == .win {
                VStack(spacing: 20) {
                    Image(systemName: "checkmark.circle.fill").font(.system(size: 100)).foregroundStyle(.green)
                    Text("Вы выиграли!").font(.largeTitle.bold()).foregroundStyle(.green)
                    Text("Вы угадали слово: \(engine.currentWord)")
                    HStack {
                        Button("Далее") { dismiss(); engine.start(theme: theme) }.frame(maxWidth:.infinity).frame(height:56)
                            .background(.green).foregroundStyle(.white).clipShape(RoundedRectangle(cornerRadius:16))
                        Button { } label: { Image(systemName:"magnifyingglass").frame(width:56,height:56).background(.blue).foregroundStyle(.white).clipShape(Circle()) }
                    }.padding(.horizontal)
                }
            } else {
                VStack(spacing: 20) {
                    Image(systemName: "xmark.circle.fill").font(.system(size:100)).foregroundStyle(.red)
                    Text("Вы проиграли").font(.largeTitle.bold())
                    Text("Правильное слово: \(engine.currentWord)")
                    Button("Заново") { dismiss(); engine.start(theme: theme) }.frame(maxWidth:.infinity).frame(height:56)
                        .background(.red).foregroundStyle(.white).clipShape(RoundedRectangle(cornerRadius:16)).padding(.horizontal)
                }
            }
        }
        .frame(maxWidth:.infinity,maxHeight:.infinity)
    }
}
