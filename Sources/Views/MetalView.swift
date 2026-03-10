import SwiftUI
import MetalKit

struct TouchInfo {
    var position: SIMD2<Float>
    var time: Float
    var intensity: Float
}

struct MetalView: UIViewRepresentable {
    @ObservedObject var viewModel: FluidViewModel

    func makeUIView(context: Context) -> MTKView {
        let mtkView = MTKView()
        mtkView.delegate = context.coordinator
        mtkView.device = MTLCreateSystemDefaultDevice()
        mtkView.backgroundColor = .clear
        mtkView.isPaused = false
        mtkView.enableSetNeedsDisplay = false
        
        // Add gesture recognizer
        let tapGesture = UITapGestureRecognizer(target: context.coordinator, action: #selector(context.coordinator.handleTap(_:)))
        mtkView.addGestureRecognizer(tapGesture)
        
        return mtkView
    }

    func updateUIView(_ uiView: MTKView, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, MTKViewDelegate {
        var parent: MetalView
        var device: MTLDevice?
        var commandQueue: MTLCommandQueue?
        var pipelineState: MTLRenderPipelineState?
        var startTime = Date()

        init(_ parent: MetalView) {
            self.parent = parent
            self.device = MTLCreateSystemDefaultDevice()
            self.commandQueue = device?.makeCommandQueue()
            super.init()
            setupPipeline()
        }

        func setupPipeline() {
            guard let device = device else { return }
            let library = device.makeDefaultLibrary()
            let pipelineDescriptor = MTLRenderPipelineDescriptor()
            pipelineDescriptor.vertexFunction = library?.makeFunction(name: "fluid_vertex")
            pipelineDescriptor.fragmentFunction = library?.makeFunction(name: "fluid_fragment")
            pipelineDescriptor.colorAttachments[0].pixelFormat = .bgra8Unorm
            
            pipelineState = try? device.makeRenderPipelineState(descriptor: pipelineDescriptor)
        }

        @objc func handleTap(_ gesture: UITapGestureRecognizer) {
            let location = gesture.location(in: gesture.view)
            let size = gesture.view?.bounds.size ?? CGSize(width: 1, height: 1)
            
            // Normalize to [0, 1] for Metal
            let normalizedPoint = CGPoint(x: location.x / size.width, y: 1.0 - (location.y / size.height))
            let currentTime = Float(Date().timeIntervalSince(startTime))
            
            if gesture.state == .ended {
                parent.viewModel.addTouch(at: normalizedPoint, time: currentTime)
            }
        }

        func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}

        func draw(in view: MTKView) {
            guard let drawable = view.currentDrawable,
                  let descriptor = view.currentRenderPassDescriptor,
                  let pipelineState = pipelineState,
                  let commandBuffer = commandQueue?.makeCommandBuffer(),
                  let renderEncoder = commandBuffer.makeRenderCommandEncoder(descriptor: descriptor) else {
                return
            }

            renderEncoder.setRenderPipelineState(pipelineState)
            
            let currentTime = Float(Date().timeIntervalSince(startTime))
            var time = currentTime
            renderEncoder.setFragmentBytes(&time, length: MemoryLayout<Float>.size, index: 0)
            
            let touches = parent.viewModel.touches.map { touch in
                TouchInfo(position: SIMD2<Float>(Float(touch.point.x), Float(touch.point.y)), 
                          time: touch.timestamp, 
                          intensity: parent.viewModel.getGain(for: touch.id))
            }
            
            var touchCount = UInt32(touches.count)
            if touchCount > 0 {
                renderEncoder.setFragmentBytes(touches, length: MemoryLayout<TouchInfo>.size * touches.count, index: 1)
            }
            renderEncoder.setFragmentBytes(&touchCount, length: MemoryLayout<UInt32>.size, index: 2)

            renderEncoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 6)
            
            renderEncoder.endEncoding()
            commandBuffer.present(drawable)
            commandBuffer.commit()
        }
    }
}
