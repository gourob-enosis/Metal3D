import Cocoa
import MetalKit

class ViewController: NSViewController, MTKViewDelegate {
    
    @IBOutlet weak var metalView: MTKView!
    
    var device: MTLDevice!
    var commandQueue: MTLCommandQueue!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // 1️⃣ Setup the Metal device
        guard let defaultDevice = MTLCreateSystemDefaultDevice() else {
            fatalError("Metal is not supported on this device")
        }
        device = defaultDevice
        
        // 2️⃣ Connect device & delegate
        metalView.device = device
        metalView.delegate = self
        
        // 3️⃣ Configure color pixel format
        metalView.colorPixelFormat = .bgra8Unorm
        
        // 4️⃣ Set the clear color
        metalView.clearColor = MTLClearColor(red: 0.0, green: 0.2, blue: 0.8, alpha: 1.0)
        
        // 5️⃣ Create command queue
        commandQueue = device.makeCommandQueue()
        
        // 6️⃣ Ensure continuous drawing
        metalView.enableSetNeedsDisplay = false
        metalView.isPaused = false
        metalView.preferredFramesPerSecond = 60
    }
    
    func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {
        // respond to resize if needed
        //metalView.clearColor = MTLClearColor(red: 0.0, green: 0.2, blue: 0.8, alpha: 1.0)
        view.drawableSize = CGSize(width: size.width, height: size.height)

    }
    
    func draw(in view: MTKView) {
        guard let drawable = view.currentDrawable,
              let renderPassDescriptor = view.currentRenderPassDescriptor else {
            return
        }
        
        let commandBuffer = commandQueue.makeCommandBuffer()!
        let encoder = commandBuffer.makeRenderCommandEncoder(descriptor: renderPassDescriptor)!
        encoder.endEncoding()
        commandBuffer.present(drawable)
        commandBuffer.commit()
    }
}
