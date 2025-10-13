import Cocoa
import MetalKit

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
