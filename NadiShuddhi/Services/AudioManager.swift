import Foundation
import AVFoundation

/// Types of bell sounds supported by the application.
public enum BellSoundType: String, CaseIterable, Identifiable, Sendable {
    case tibetanBowl = "Tibetan Bowl"
    case softBell = "Soft Bell"
    case chime = "Chime"
    
    public var id: String { self.rawValue }
}

/// Service to handle vocal guidance and sound synthesis.
/// Marked `@MainActor` to secure state safety under Swift 6 strict concurrency.
@MainActor
public final class AudioManager: NSObject, AVSpeechSynthesizerDelegate {
    public static let shared = AudioManager()
    
    private let speechSynthesizer = AVSpeechSynthesizer()
    private var bellPlayers: [BellSoundType: AVAudioPlayer] = [:]
    private var activeAudioStyle: UserPreferences.AudioStyle = .both
    private var cachedVoice: AVSpeechSynthesisVoice?
    
    /// Human-readable description of the selected voice (e.g. "Samantha (Enhanced)").
    public var activeVoiceDescription: String {
        let voice = cachedVoice ?? resolveBestFemaleVoice()
        guard let voice else { return "System Default" }
        let qualityLabel: String
        switch voice.quality {
        case .premium: qualityLabel = "Premium"
        case .enhanced: qualityLabel = "Enhanced"
        default: qualityLabel = "Standard"
        }
        return "\(voice.name) (\(qualityLabel), \(voice.language))"
    }
    
    // MARK: - Initializer
    private override init() {
        super.init()
        self.speechSynthesizer.delegate = self
        self.cachedVoice = resolveBestFemaleVoice()
        setupAudioSession()
        preloadSounds()
    }
    
    // MARK: - Audio Configuration
    public func setAudioStyle(_ style: UserPreferences.AudioStyle) {
        self.activeAudioStyle = style
    }
    
    private func setupAudioSession() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default, options: [.duckOthers, .mixWithOthers])
            try session.setActive(true)
        } catch {
            print("Failed to set up AVAudioSession: \(error)")
        }
    }
    
    // MARK: - Sound Preloading & Synthesis
    private func preloadSounds() {
        // Run the heavy mathematical audio synthesis on a detached background thread
        Task.detached(priority: .userInitiated) { [weak self] in
            guard let self = self else { return }
            for type in BellSoundType.allCases {
                // generateAndCacheWav is static/nonisolated and runs purely in parallel on the background thread
                if let url = Self.generateAndCacheWav(for: type) {
                    // Send the resulting Sendable URL back to the MainActor to create the player
                    await self.registerPlayer(for: type, url: url)
                }
            }
        }
    }
    
    /// MainActor isolated callback to safely instantiate the player and cache it.
    private func registerPlayer(for type: BellSoundType, url: URL) {
        if let player = try? AVAudioPlayer(contentsOf: url) {
            player.prepareToPlay()
            self.bellPlayers[type] = player
        }
    }
    
    // MARK: - Public Playback API
    /// Plays the selected bell sound.
    public func playBell(_ type: BellSoundType) {
        guard activeAudioStyle == .bell || activeAudioStyle == .both else { return }
        
        guard let player = self.bellPlayers[type] else {
            // Try synthesizing on the fly if not cached (runs synchronously on MainActor as a fallback)
            if let url = Self.generateAndCacheWav(for: type),
               let player = try? AVAudioPlayer(contentsOf: url) {
                player.prepareToPlay()
                self.bellPlayers[type] = player
                player.play()
            }
            return
        }
        
        if player.isPlaying {
            player.stop()
            player.currentTime = 0
        }
        player.play()
    }
    
    /// Speaks a voice prompt using the highest-quality natural female voice available.
    public func speakPrompt(_ text: String, force: Bool = false) {
        if !force {
            guard activeAudioStyle == .voice || activeAudioStyle == .both else { return }
        }
        
        if self.speechSynthesizer.isSpeaking {
            self.speechSynthesizer.stopSpeaking(at: .immediate)
        }
        
        let utterance = AVSpeechUtterance(string: text)
        // Natural pitch & calm pace tuned consistently across iOS and macOS Enhanced/Premium voices
        utterance.pitchMultiplier = 1.0
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.80
        utterance.volume = 0.90
        
        if cachedVoice == nil {
            cachedVoice = resolveBestFemaleVoice()
        }
        if let voice = cachedVoice {
            utterance.voice = voice
        }
        
        self.speechSynthesizer.speak(utterance)
    }
    
    /// Selects the highest-quality, non-robotic English female voice consistently across iOS and macOS.
    private func resolveBestFemaleVoice() -> AVSpeechSynthesisVoice? {
        let preferredNames: Set<String> = [
            "Ava", "Zoe", "Samantha", "Nicky", "Allison",
            "Serena", "Kate", "Stephanie", "Isha", "Lekha", "Sangeeta", "Karen"
        ]
        
        let englishVoices = AVSpeechSynthesisVoice.speechVoices().filter { voice in
            guard voice.language.hasPrefix("en") else { return false }
            let id = voice.identifier.lowercased()
            // Exclude legacy robotic Eloquence / novelty voices on iOS & macOS
            if id.contains("eloquence") || id.contains("speech.synthesis.voice.") {
                return false
            }
            return true
        }
        
        func score(_ voice: AVSpeechSynthesisVoice) -> Int {
            var total = 0
            
            // 1. Quality tier dominates so Enhanced/Premium always beats Compact/Default
            switch voice.quality {
            case .premium: total += 3000
            case .enhanced: total += 2000
            default: total += 1000
            }
            
            // 2. Female voice preference
            if voice.gender == .female {
                total += 400
            } else if voice.gender == .unspecified {
                total += 100
            }
            
            // 3. Natural neural/system voice bonus
            if preferredNames.contains(voice.name) {
                total += 80
            }
            
            // 4. Penalize compact voices when fuller voices exist
            if voice.identifier.lowercased().contains("compact") {
                total -= 50
            }
            
            // 5. Consistent language tie-breaker
            switch voice.language {
            case "en-US": total += 30
            case "en-GB": total += 25
            case "en-IN": total += 20
            default: total += 10
            }
            
            return total
        }
        
        return englishVoices.max(by: { score($0) < score($1) })
            ?? AVSpeechSynthesisVoice(language: "en-US")
    }
    
    /// Stop all audio playback instantly (voice and sounds).
    public func stopAll() {
        if speechSynthesizer.isSpeaking {
            speechSynthesizer.stopSpeaking(at: .immediate)
        }
        for player in bellPlayers.values {
            if player.isPlaying {
                player.stop()
            }
        }
    }
    
    // MARK: - Synthesis Mathematics (PCM to WAV)
    /// Generates high-fidelity PCM audio data representing a bell sound, writes it to a temporary WAV file, and returns the URL.
    /// Declared static and nonisolated to make it free of actor bindings.
    nonisolated private static func generateAndCacheWav(for type: BellSoundType) -> URL? {
        let sampleRate: Double = 44100.0
        let duration: Double
        let frequency: Double
        
        switch type {
        case .tibetanBowl:
            duration = 3.5
            frequency = 180.0 // Low rich resonance
        case .softBell:
            duration = 2.0
            frequency = 523.25 // Mid clear tone (C5)
        case .chime:
            duration = 1.2
            frequency = 880.0 // High bright tone (A5)
        }
        
        let totalSamples = Int(sampleRate * duration)
        var samples = [Int16](repeating: 0, count: totalSamples)
        
        for i in 0..<totalSamples {
            let t = Double(i) / sampleRate
            var sampleValue: Double = 0.0
            
            switch type {
            case .tibetanBowl:
                // Rich harmonics with slow exponential decay
                // Fundamental at 180Hz + harmonics at 360, 540, 720Hz
                let decay = exp(-1.0 * t)
                let f1 = sin(2.0 * Double.pi * frequency * t) * 0.5 * decay
                let f2 = sin(2.0 * Double.pi * (frequency * 2.0) * t) * 0.25 * exp(-1.5 * t)
                let f3 = sin(2.0 * Double.pi * (frequency * 3.0) * t) * 0.15 * exp(-2.0 * t)
                let f4 = sin(2.0 * Double.pi * (frequency * 4.0) * t) * 0.08 * exp(-2.5 * t)
                
                // Add a very subtle low frequency beats effect for meditative resonance
                let beat = 1.0 + 0.1 * sin(2.0 * Double.pi * 1.5 * t)
                sampleValue = (f1 + f2 + f3 + f4) * beat
                
            case .softBell:
                // Clear bell sound with moderate decay
                // Fundamental at 523.25Hz + second harmonic
                let decay = exp(-2.2 * t)
                let f1 = sin(2.0 * Double.pi * frequency * t) * 0.7 * decay
                let f2 = sin(2.0 * Double.pi * (frequency * 2.0) * t) * 0.2 * exp(-4.0 * t)
                sampleValue = f1 + f2
                
            case .chime:
                // Crisp high-frequency chime with rapid decay
                // Fundamental at 880Hz
                let decay = exp(-4.5 * t)
                let f1 = sin(2.0 * Double.pi * frequency * t) * 0.8 * decay
                sampleValue = f1
            }
            
            // Clamp value to Int16 limits
            let clamped = max(-1.0, min(1.0, sampleValue))
            samples[i] = Int16(clamped * 32767.0)
        }
        
        // Write the 16-bit Mono PCM samples to a WAV file
        let fileManager = FileManager.default
        let tempDir = fileManager.temporaryDirectory
        let fileURL = tempDir.appendingPathComponent("\(type.rawValue.replacingOccurrences(of: " ", with: "")).wav")
        
        do {
            let data = try createWavData(samples: samples, sampleRate: Int(sampleRate))
            try data.write(to: fileURL, options: .atomic)
            return fileURL
        } catch {
            print("Failed to write WAV file for \(type.rawValue): \(error)")
            return nil
        }
    }
    
    /// Creates a 44-byte WAV header followed by raw 16-bit PCM samples.
    /// Declared static and nonisolated to run safely on background threads.
    nonisolated private static func createWavData(samples: [Int16], sampleRate: Int) throws -> Data {
        var data = Data()
        let numChannels = 1
        let bitsPerSample = 16
        let blockAlign = numChannels * bitsPerSample / 8
        let byteRate = sampleRate * blockAlign
        let subchunk2Size = samples.count * blockAlign
        let chunkSize = 36 + subchunk2Size
        
        // RIFF header
        data.append(contentsOf: "RIFF".utf8)
        data.append(contentsOf: withUnsafeBytes(of: Int32(chunkSize)) { Array($0) })
        data.append(contentsOf: "WAVE".utf8)
        
        // fmt subchunk
        data.append(contentsOf: "fmt ".utf8)
        data.append(contentsOf: withUnsafeBytes(of: Int32(16)) { Array($0) }) // Subchunk1Size (16 for PCM)
        data.append(contentsOf: withUnsafeBytes(of: Int16(1)) { Array($0) })  // AudioFormat (1 for PCM)
        data.append(contentsOf: withUnsafeBytes(of: Int16(numChannels)) { Array($0) })
        data.append(contentsOf: withUnsafeBytes(of: Int32(sampleRate)) { Array($0) })
        data.append(contentsOf: withUnsafeBytes(of: Int32(byteRate)) { Array($0) })
        data.append(contentsOf: withUnsafeBytes(of: Int16(blockAlign)) { Array($0) })
        data.append(contentsOf: withUnsafeBytes(of: Int16(bitsPerSample)) { Array($0) })
        
        // data subchunk
        data.append(contentsOf: "data".utf8)
        data.append(contentsOf: withUnsafeBytes(of: Int32(subchunk2Size)) { Array($0) })
        
        // PCM sample data
        samples.withUnsafeBufferPointer { buffer in
            let bytes = UnsafeRawBufferPointer(buffer)
            data.append(bytes.baseAddress!.assumingMemoryBound(to: UInt8.self), count: bytes.count)
        }
        
        return data
    }
}
