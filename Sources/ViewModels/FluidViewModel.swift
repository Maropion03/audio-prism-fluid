import SwiftUI

struct TouchPoint: Identifiable {
    let id: Int
    var point: CGPoint
    var timestamp: Float
}

class FluidViewModel: ObservableObject {
    @Published var touches: [TouchPoint] = []
    private var nextTouchId = 0
    private var audioEngine = AudioEngine()
    
    // Available stems (placeholders)
    let availableStems = [
        "Ambient Pad", "Deep Bass", "Ethereal Chimes", "Steady Kick", "Soft Percussion", "Vocal Wash", "Liquid Synth"
    ]
    
    func addTouch(at point: CGPoint, time: Float) {
        let id = nextTouchId
        nextTouchId += 1
        
        let newTouch = TouchPoint(id: id, point: point, timestamp: time)
        touches.append(newTouch)
        
        // Map touch to a stem (cycling through available ones)
        let stemIndex = id % availableStems.count
        audioEngine.loadStem(id: id, name: availableStems[stemIndex], fileName: "stem_\(stemIndex)")
        audioEngine.playSource(id: id, at: point)
        
        if touches.count > 10 {
            let removed = touches.removeFirst()
            audioEngine.stopSource(id: removed.id)
        }
    }
    
    func updateTouch(id: Int, to point: CGPoint) {
        if let index = touches.firstIndex(where: { $0.id == id }) {
            touches[index].point = point
            audioEngine.updateSource(id: id, normalizedPosition: point)
        }
    }
    
    func removeTouch(id: Int) {
        touches.removeAll(where: { $0.id == id })
        audioEngine.stopSource(id: id)
    }
    
    func clearTouches() {
        for touch in touches {
            audioEngine.stopSource(id: touch.id)
        }
        touches.removeAll()
    }
    
    func getGain(for id: Int) -> Float {
        return audioEngine.activeSources[id]?.gain ?? 0.0
    }
}
