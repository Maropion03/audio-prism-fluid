import SwiftUI

struct ContentView: View {
    @StateObject private var fluidViewModel = FluidViewModel()
    @State private var showGuide = true
    
    var body: some View {
        ZStack {
            // Background Metal Fluid Surface
            MetalView(viewModel: fluidViewModel)
                .edgesIgnoringSafeArea(.all)
            
            if showGuide {
                Color.black.opacity(0.8)
                    .edgesIgnoringSafeArea(.all)
                    .onTapGesture {
                        withAnimation {
                            showGuide = false
                        }
                    }
                
                VStack(spacing: 20) {
                    Image(systemName: "hand.tap.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.cyan)
                    
                    Text("Audio Prism Fluid 2.0")
                        .font(.largeTitle.bold())
                        .foregroundColor(.white)
                    
                    Text("Spatial Soundscape MVP")
                        .font(.headline)
                        .foregroundColor(.cyan)
                    
                    VStack(alignment: .leading, spacing: 10) {
                        GuideRow(icon: "dot.radiowaves.left.and.right", text: "Tap to spawn a 3D sound source")
                        GuideRow(icon: "move.3d", text: "Distance from center affects volume")
                        GuideRow(icon: "sparkles", text: "Visual ripples pulse with audio gain")
                    }
                    .padding()
                    
                    Text("Tap to Start")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                        .padding(.top, 20)
                }
            }
            
            // Interaction Layer / Overlay (Permanent UI)
            VStack {
                HStack {
                    VStack(alignment: .leading) {
                        Text("FLUID ENGINE")
                            .font(.system(.caption, design: .monospaced))
                            .foregroundColor(.cyan)
                        Text("\(fluidViewModel.touches.count) ACTIVE STEMS")
                            .font(.system(.caption2, design: .monospaced))
                            .foregroundColor(.white.opacity(0.7))
                    }
                    Spacer()
                    Button(action: { fluidViewModel.clearTouches() }) {
                        Image(systemName: "trash")
                            .foregroundColor(.white.opacity(0.5))
                    }
                }
                .padding()
                .padding(.top, 40)
                
                Spacer()
            }
        }
        .background(Color.black)
    }
}

struct GuideRow: View {
    let icon: String
    let text: String
    var body: some View {
        HStack(spacing: 15) {
            Image(systemName: icon)
                .foregroundColor(.cyan)
                .frame(width: 30)
            Text(text)
                .foregroundColor(.white)
        }
    }
}

#Preview {
    ContentView()
}
