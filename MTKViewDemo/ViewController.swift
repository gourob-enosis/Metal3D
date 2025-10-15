import Cocoa
import MetalKit
import SwiftUI

class ViewController: NSViewController {
    
    @IBOutlet weak var metalView: MTKView!
    
    var renderer: Renderer!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        guard let defaultDevice = MTLCreateSystemDefaultDevice() else {
            fatalError("Metal is not supported on this device")
        }
        renderer = Renderer(device: defaultDevice, view: metalView)
    }
}



struct MetalViewRepresentable: NSViewRepresentable {

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeNSView(context: Context) -> MTKView {
        let metalView = MTKView()
        guard let device = MTLCreateSystemDefaultDevice() else {
            fatalError("Metal not supported")
        }
        metalView.device = device
        metalView.preferredFramesPerSecond = 60
        metalView.clearColor = MTLClearColor(red: 0.1, green: 0.1, blue: 0.2, alpha: 1)
        
        // Initialize Renderer
        context.coordinator.renderer = Renderer(device: device, view: metalView)
        
        return metalView
    }

    func updateNSView(_ nsView: MTKView, context: Context) {
        // Nothing to update for now
    }

    class Coordinator: NSObject {
        var renderer: Renderer?
    }
}

struct MetalViewRepresentable_Previews: PreviewProvider {
    static var previews: some View {
        MetalViewRepresentable()
            .frame(width: 400, height: 400)
    }
}
