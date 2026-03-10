import AVFoundation
import Combine

struct AudioSource: Identifiable {
    let id: Int
    let name: String
    let fileName: String
    var position: AVAudio3DPoint = AVAudio3DPoint(x: 0, y: 0, z: 0)
    var isPlaying: Bool = false
    var gain: Float = 0.0
}

class AudioEngine: ObservableObject {
    private var engine = AVAudioEngine()
    private var environment = AVAudioEnvironmentNode()
    
    private var players: [Int: AVAudioPlayerNode] = [:]
    private var audioFiles: [Int: AVAudioFile] = [:]
    
    @Published var activeSources: [Int: AudioSource] = [:]
    
    init() {
        setupEngine()
    }
    
    private func setupEngine() {
        engine.attach(environment)
        engine.connect(environment, to: engine.mainMixerNode, format: nil)
        
        // Listener is at the center
        environment.listenerPosition = AVAudio3DPoint(x: 0, y: 0, z: 0)
        environment.distanceAttenuationParameters.distanceAttenuationModel = .exponential
        
        do {
            try engine.start()
        } catch {
            print("Audio Engine failed to start: \(error)")
        }
    }
    
    func loadStem(id: Int, name: String, fileName: String) {
        guard let url = Bundle.main.url(forResource: fileName, withExtension: "mp3") else {
            print("Could not find file: \(fileName)")
            return
        }
        
        do {
            let file = try AVAudioFile(forReading: url)
            audioFiles[id] = file
            
            let player = AVAudioPlayerNode()
            engine.attach(player)
            
            // Set rendering algorithm for spatial audio
            player.renderingAlgorithm = .hrtf
            
            engine.connect(player, to: environment, format: file.processingFormat)
            players[id] = player
            
        } catch {
            print("Failed to load audio file: \(error)")
        }
    }
    
    func updateSource(id: Int, normalizedPosition: CGPoint) {
        // Map normalized coordinates (0..1) to spatial coordinates (-10..10)
        // Center (0.5, 0.5) maps to (0, 0, 0)
        let x = Float(normalizedPosition.x - 0.5) * 20.0
        let y = Float(normalizedPosition.y - 0.5) * 20.0
        let z = -2.0 // Slightly in front of the listener
        
        let position = AVAudio3DPoint(x: x, y: y, z: z)
        
        if let player = players[id] {
            player.position = position
        }
        
        // Calculate gain based on distance for visual feedback
        let distance = sqrt(x*x + y*y)
        let maxDistance: Float = 15.0
        let gain = max(0, 1.0 - (distance / maxDistance))
        
        if var source = activeSources[id] {
            source.position = position
            source.gain = gain
            activeSources[id] = source
        }
    }
    
    func playSource(id: Int, at normalizedPosition: CGPoint) {
        guard let player = players[id], let file = audioFiles[id] else { return }
        
        player.scheduleFile(file, at: nil, completionHandler: { [weak self] in
            // Loop logic if needed, or handle completion
        })
        
        player.play()
        
        activeSources[id] = AudioSource(id: id, name: "Stem \(id)", fileName: "", position: AVAudio3DPoint(x: 0, y: 0, z: 0), isPlaying: true, gain: 1.0)
        updateSource(id: id, normalizedPosition: normalizedPosition)
    }
    
    func stopSource(id: Int) {
        players[id]?.stop()
        activeSources.removeValue(forKey: id)
    }
}
