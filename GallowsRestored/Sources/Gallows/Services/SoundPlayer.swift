import Foundation
import AVFAudio

final class SoundPlayer {
    static let shared = SoundPlayer()
    private var players: [String: AVAudioPlayer] = [:]

    func play(_ sound: GameSound) {
        guard Bundle.main.url(forResource: sound.fileName, withExtension: sound.fileExtension) != nil,
              let url = Bundle.main.url(forResource: sound.fileName, withExtension: sound.fileExtension),
              let player = try? AVAudioPlayer(contentsOf: url) else { return }
        player.prepareToPlay()
        player.play()
        players[sound.rawValue] = player
    }
}
