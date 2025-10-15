//
//  Renderer.swift
//  MTKViewDemo
//
//  Created by Gourob Mazumder on 13/10/25.
//

import Foundation
import MetalKit

struct Vertex {
    var position: SIMD3<Float>
    var color: SIMD4<Float>
    var texture: SIMD2<Float>
}

class Renderer: NSObject, MTKViewDelegate {
    
    let device: MTLDevice
    let commandQueue: MTLCommandQueue
    let view: MTKView
    private var renderPipelineState: MTLRenderPipelineState!
    private var vertexBuffer: MTLBuffer!
    private var indexBuffer: MTLBuffer!
    private var texture: MTLTexture!
    private var sampleState: MTLSamplerState!
    
    let positions: [Vertex] = [
        Vertex(position: SIMD3<Float>(-1,  1, 0), color: SIMD4<Float>(1,0,0,1),
               texture: SIMD2<Float>(0, 1)), // top-left

        Vertex(position: SIMD3<Float>( -1, -1, 0), color: SIMD4<Float>(0,1,0,1),
               texture: SIMD2<Float>(0, 0)), // bottom-left

        Vertex(position: SIMD3<Float>( 1, -1, 0), color: SIMD4<Float>(0,0,1,1),
               texture: SIMD2<Float>(1, 0)), // bottom-right ✅ fixed

        Vertex(position: SIMD3<Float>(1,  1, 0),
               color: SIMD4<Float>(1,0,1,1),
               texture: SIMD2<Float>(1, 1))  // top-right ✅ fixed
    ]
    let indices: [UInt16] = [
        0, 1, 2,
        2, 3, 0
    ]
    
    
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
        
        self.texture = setTextures(imageName: "mrbean.webp")
        
        print("Got \(texture)")
        makePipeline()
        makeResources()
        buildSampleState()
    }
    
    func buildSampleState() -> MTLSamplerState {
        let descriptor = MTLSamplerDescriptor()
        descriptor.minFilter = .linear
        descriptor.magFilter = .linear
        descriptor.mipFilter = .linear
        descriptor.sAddressMode = .repeat
        descriptor.tAddressMode = .repeat
        return device.makeSamplerState(descriptor: descriptor)!
    }
    
    func makePipeline() {
        let library = device.makeDefaultLibrary()!
        
        let vertexDescriptor = MTLVertexDescriptor()

        // Position attribute
        vertexDescriptor.attributes[0].format = .float3       // SIMD3<Float>
        vertexDescriptor.attributes[0].offset = 0
        vertexDescriptor.attributes[0].bufferIndex = 0
        
        //color
        vertexDescriptor.attributes[1].format = .float4
        vertexDescriptor.attributes[1].offset = MemoryLayout<SIMD3<Float>>.stride
        vertexDescriptor.attributes[1].bufferIndex = 0
        
        
        // texture
        vertexDescriptor.attributes[2].format = .float2
        vertexDescriptor.attributes[2].offset =
        MemoryLayout<SIMD3<Float>>.stride + MemoryLayout<SIMD4<Float>>.stride
        vertexDescriptor.attributes[2].bufferIndex = 0

        // Single buffer layout
        vertexDescriptor.layouts[0].stride = MemoryLayout<Vertex>.stride
        
        let renderPipelineDescriptor = MTLRenderPipelineDescriptor()
        renderPipelineDescriptor.vertexFunction = library.makeFunction(name: "vertex_main")!
        renderPipelineDescriptor.fragmentFunction = library.makeFunction(name: "texture_main")!
       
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
            length: MemoryLayout<Vertex>.stride * positions.count,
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
        
        let renderCommandEncoder = commandBuffer.makeRenderCommandEncoder(descriptor: renderPassDescriptor)!
        
        renderCommandEncoder.setRenderPipelineState(renderPipelineState)
        
        renderCommandEncoder.setVertexBuffer(
            vertexBuffer,
            offset: 0,
            index: 0
        )
        renderCommandEncoder.setFragmentSamplerState(sampleState, index: 0)
        
        
        renderCommandEncoder.setFragmentTexture(texture, index: 0)
        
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
    
    func setTextures(imageName: String) -> MTLTexture? {
        var textureToReturn: MTLTexture? = nil
        let loader = MTKTextureLoader(device: device)
        if let textureUrl = Bundle.main.url(
            forResource: imageName, withExtension: nil)
        {
            do {
                let options: [MTKTextureLoader.Option : Any] = [
                                .origin : MTKTextureLoader.Origin.flippedVertically // 👈 flips image during load
                            ]
                textureToReturn = try loader.newTexture(URL: textureUrl, options: options)
            } catch {
                print("Textures could not be loaded")
            }
            print(textureUrl)
        } else {
            print("textureUrl nil")
        }
        return textureToReturn
    }
}
