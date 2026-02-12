import AVFoundation

class SoundManager {
    static let shared = SoundManager()

    private var audioEngine: AVAudioEngine
    private var playerNode: AVAudioPlayerNode
    private let sampleRate: Double = 44100

    private init() {
        audioEngine = AVAudioEngine()
        playerNode = AVAudioPlayerNode()

        audioEngine.attach(playerNode)
        let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)!
        audioEngine.connect(playerNode, to: audioEngine.mainMixerNode, format: format)

        do {
            try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
            try audioEngine.start()
            playerNode.play()
        } catch {
            // Audio not available — silent fallback
        }
    }

    // Generate a sine wave buffer
    private func toneBuffer(frequency: Float, duration: Float, volume: Float = 0.3, fadeOut: Bool = true) -> AVAudioPCMBuffer? {
        let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)!
        let frameCount = AVAudioFrameCount(sampleRate * Double(duration))
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else { return nil }
        buffer.frameLength = frameCount

        let data = buffer.floatChannelData![0]
        for i in 0..<Int(frameCount) {
            let t = Float(i) / Float(sampleRate)
            let envelope: Float = fadeOut ? max(0, 1.0 - (t / duration)) : 1.0
            data[i] = sin(2.0 * .pi * frequency * t) * volume * envelope
        }
        return buffer
    }

    // Play a single tone
    private func playTone(frequency: Float, duration: Float, volume: Float = 0.25) {
        guard audioEngine.isRunning else { return }
        if let buffer = toneBuffer(frequency: frequency, duration: duration, volume: volume) {
            playerNode.scheduleBuffer(buffer, completionHandler: nil)
        }
    }

    // Spin start: quick rising whoosh
    func spinStart() {
        DispatchQueue.global(qos: .userInitiated).async {
            self.playTone(frequency: 300, duration: 0.06, volume: 0.15)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                self.playTone(frequency: 450, duration: 0.06, volume: 0.15)
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                self.playTone(frequency: 600, duration: 0.08, volume: 0.12)
            }
        }
    }

    // Reel stop: short percussive click
    func reelStop() {
        playTone(frequency: 800, duration: 0.04, volume: 0.2)
    }

    // Win: ascending cheerful notes (C-E-G)
    func win() {
        playTone(frequency: 523.25, duration: 0.15, volume: 0.25) // C5
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
            self.playTone(frequency: 659.25, duration: 0.15, volume: 0.25) // E5
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.24) {
            self.playTone(frequency: 783.99, duration: 0.25, volume: 0.3) // G5
        }
    }

    // Big win: full ascending fanfare (C-E-G-C octave)
    func bigWin() {
        playTone(frequency: 523.25, duration: 0.12, volume: 0.3)  // C5
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            self.playTone(frequency: 659.25, duration: 0.12, volume: 0.3)  // E5
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            self.playTone(frequency: 783.99, duration: 0.12, volume: 0.3)  // G5
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            self.playTone(frequency: 1046.50, duration: 0.35, volume: 0.35) // C6
        }
    }

    // Bet change: subtle tick
    func betChange() {
        playTone(frequency: 1200, duration: 0.02, volume: 0.1)
    }
}
