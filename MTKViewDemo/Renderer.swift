//
//  Renderer.swift
//  MTKViewDemo
//
//  Created by Gourob Mazumder on 13/10/25.
//

import Foundation
import MetalKit

//struct Vertex {
//    var position: SIMD3<Float>
//}

class Renderer: NSObject, MTKViewDelegate {
    
    let device: MTLDevice
    let commandQueue: MTLCommandQueue
    let view: MTKView
    private var renderPipelineState: MTLRenderPipelineState!
    private var vertexBuffer: MTLBuffer!
    private var indexBuffer: MTLBuffer!
    
    let positions: [Float] = [
        -1,  1, 0,
         -1, -1, 0,
         1, -1, 0,
         1,  1, 0
      
    ]
    let indices: [UInt16] = [
        0, 1, 2,
        2, 3, 0
    ]
    
    var constants = Constants()
    var time: Float = 0
    
    
    init(device: MTLDevice, view: MTKView) {
        self.device = device
        self.commandQueue = device.makeCommandQueue()!
        self.view = view
        super.init()
        view.device = device
        view.delegate = self
        view.clearColor = MTLClearColor(
            red: 0.9,
            green: 0.9,
            blue: 0.9,
            alpha: 1.0
        )
        makePipeline()
        makeResources()
    }
    
    func makePipeline() {
        let library = device.makeDefaultLibrary()!
        
        let vertexDescriptor = MTLVertexDescriptor()

        // Position attribute
        vertexDescriptor.attributes[0].format = .float3       // SIMD3<Float>
        vertexDescriptor.attributes[0].offset = 0
        vertexDescriptor.attributes[0].bufferIndex = 0

        // Single buffer layout
        vertexDescriptor.layouts[0].stride = MemoryLayout<Float>.stride
        vertexDescriptor.layouts[0].stepRate = 1
        vertexDescriptor.layouts[0].stepFunction = .perVertex
        
        let renderPipelineDescriptor = MTLRenderPipelineDescriptor()
        renderPipelineDescriptor.vertexFunction = library.makeFunction(name: "vertex_main")!
        renderPipelineDescriptor.fragmentFunction = library.makeFunction(name: "fragment_main")!
        renderPipelineDescriptor.colorAttachments[0].pixelFormat = view.colorPixelFormat
        renderPipelineDescriptor.vertexDescriptor = vertexDescriptor
        
        do {
            renderPipelineState = try device.makeRenderPipelineState(descriptor: renderPipelineDescriptor)
        } catch {
            fatalError("Error while creating render pipeline state: \(error)")
        }
    }
    
    
    
    func makeResources() {
        
        vertexBuffer = device.makeBuffer(
            bytes: positions,
            length: MemoryLayout<Float>.stride * positions.count,
            options: []
        )
        indexBuffer = device.makeBuffer(
            bytes: indices,
            length: MemoryLayout<UInt16>.size *
            indices.count,
            options: []
        )
        
    }
    
    func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {
       
    }
    
    func draw(in view: MTKView) {
        
        guard let renderPassDescriptor = view.currentRenderPassDescriptor else { return }
        
        
        
        guard let commandBuffer = commandQueue.makeCommandBuffer() else { return }
        
        time += 1 / Float(view.preferredFramesPerSecond)
    
        let animateBy = abs(sin(time)/2 + 0.5)
        
        constants.moveBy = animateBy
        let renderCommandEncoder = commandBuffer.makeRenderCommandEncoder(descriptor: renderPassDescriptor)!
        
        renderCommandEncoder.setRenderPipelineState(renderPipelineState)
        
        renderCommandEncoder.setVertexBuffer(
            vertexBuffer,
            offset: 0,
            index: 0
        )
        
        renderCommandEncoder.setVertexBytes(
            &constants,
            length: MemoryLayout<Constants>.stride,
            index: 1)
        
        renderCommandEncoder.drawIndexedPrimitives(
            type: .triangle,
            indexCount: indices.count ,
            indexType: .uint16,
            indexBuffer: indexBuffer!,
            indexBufferOffset: 0,
            
        )

        
        
        renderCommandEncoder.endEncoding()
        
        commandBuffer.present(view.currentDrawable!)
        
        commandBuffer.commit()
    }
}


struct Constants {
    var moveBy: Float = 0
}

