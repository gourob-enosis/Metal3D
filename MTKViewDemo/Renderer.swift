//
//  Renderer.swift
//  MTKViewDemo
//
//  Created by Gourob Mazumder on 13/10/25.
//

import Foundation
import MetalKit
import simd

struct Vertex {
    var position: SIMD3<Float>
    var color: SIMD4<Float>
    var texture: SIMD2<Float>
}

struct ModelConstants {
    var modelViewMatrix: float4x4 = matrix_identity_float4x4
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
    
    var time: Float = 0
    
    let positions: [Vertex] = [
        // 8 cube corners
        Vertex(position: SIMD3<Float>(-1,  1,  1), color: SIMD4<Float>(1, 0, 0, 1), texture: SIMD2<Float>(0, 1)), // 0 top-left front
        Vertex(position: SIMD3<Float>(-1, -1,  1), color: SIMD4<Float>(1, 1, 0, 1), texture: SIMD2<Float>(0, 0)), // 1 bottom-left front
        Vertex(position: SIMD3<Float>( 1, -1,  1), color: SIMD4<Float>(0, 1, 0, 1), texture: SIMD2<Float>(1, 0)), // 2 bottom-right front
        Vertex(position: SIMD3<Float>( 1,  1,  1), color: SIMD4<Float>(0, 0, 1, 1), texture: SIMD2<Float>(1, 1)), // 3 top-right front
        
        Vertex(position: SIMD3<Float>(-1,  1, -1), color: SIMD4<Float>(1, 1, 1, 1), texture: SIMD2<Float>(0, 1)), // 4 top-left back
        Vertex(position: SIMD3<Float>(-1, -1, -1), color: SIMD4<Float>(1, 0.5, 0, 1), texture: SIMD2<Float>(0, 0)), // 5 bottom-left back
        Vertex(position: SIMD3<Float>( 1, -1, -1), color: SIMD4<Float>(0, 1, 1, 1), texture: SIMD2<Float>(1, 0)), // 6 bottom-right back
        Vertex(position: SIMD3<Float>( 1,  1, -1), color: SIMD4<Float>(1, 0, 1, 1), texture: SIMD2<Float>(1, 1))  // 7 top-right back
    ]

    let indices: [UInt16] = [
        // Front face
        0, 1, 2,
        2, 3, 0,
        
        // Back face
        4, 7, 6,
        6, 5, 4,
        
        // Left face
        4, 5, 1,
        1, 0, 4,
        
        // Right face
        3, 2, 6,
        6, 7, 3,
        
        // Top face
        4, 0, 3,
        3, 7, 4,
        
        // Bottom face
        1, 5, 6,
        6, 2, 1
    ]
    
    var modelConstants = ModelConstants()
    
    
    init(device: MTLDevice, view: MTKView) {
        self.device = device
        self.commandQueue = device.makeCommandQueue()!
        self.view = view
        super.init()
        view.device = device
        view.delegate = self
        view.clearColor = MTLClearColor(
            red: 0.5,
            green: 0.5,
            blue: 0.5,
            alpha: 1.0
        )
        
        //self.texture = setTextures(imageName: "mrbean.webp")
        
        print("Got \(texture)")
        makePipeline()
        makeResources()
        buildSampleState()
    }
    
    func buildSampleState(){
        let samplerDescriptor = MTLSamplerDescriptor()
        samplerDescriptor.minFilter = .linear
        samplerDescriptor.magFilter = .linear
        samplerDescriptor.sAddressMode = .clampToEdge
        samplerDescriptor.tAddressMode = .clampToEdge

        sampleState = device.makeSamplerState(descriptor: samplerDescriptor)!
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
        
        time += 1/Float(view.preferredFramesPerSecond)
        let animateBy = time
        
        //var modelViewMatrix = matrix_float4x4(scaleX: 0.5, y: 0.5, z: 0.5)
        let rotationMatrix = matrix_float4x4(rotationAngle: animateBy, x: 0, y: 1, z: 0.3)
        let viewMatrix = matrix_float4x4(translationX: 0, y: 0, z: -4)
        var modelViewMatrix =  viewMatrix * rotationMatrix
        
        
        let aspect: Float = Float(view.drawableSize.width / view.drawableSize.height)
        let projectionMatrix = matrix_float4x4(
            perspectiveFovDegrees : 65,
            aspect: aspect,
            nearZ: 0.1,
            farZ: 100
        )
        
        modelConstants.modelViewMatrix = projectionMatrix * modelViewMatrix
        
    
        
        renderCommandEncoder.setRenderPipelineState(renderPipelineState)
        
        renderCommandEncoder.setVertexBuffer(
            vertexBuffer,
            offset: 0,
            index: 0
        )
        
        renderCommandEncoder.setVertexBytes(
            &modelConstants,
            length: MemoryLayout<ModelConstants>.stride,
            index: 1
        )
        
        //renderCommandEncoder.setFragmentSamplerState(sampleState, index: 0)
        
        
       // renderCommandEncoder.setFragmentTexture(texture, index: 0)
        
        renderCommandEncoder.setFrontFacing(.counterClockwise)
        renderCommandEncoder.setCullMode(.back)
        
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
