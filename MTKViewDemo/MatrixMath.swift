//
//  MatrixMath.swift
//  MTKViewDemo
//
//  Created by Gourob Mazumder on 19/10/25.
//

import simd

let pi = Float.pi

extension matrix_float4x4 {
    init(translationX x: Float, y: Float, z: Float) {
        self.init()
        columns = (
            SIMD4<Float>(1,0,0,0),
            SIMD4<Float>(0,1,0,0),
            SIMD4<Float>(0,0,1,0),
            SIMD4<Float>(x,y,z,1)
        )
    }
    
    func translateBy(x: Float, y: Float, z: Float) -> matrix_float4x4 {
        let translateMatrix = matrix_float4x4(translationX: x, y: y, z: z)
        return self * translateMatrix
    }
    
    init(scaleX x: Float, y: Float, z: Float) {
        self.init()
        columns = (
            SIMD4<Float>(x,0,0,0),
            SIMD4<Float>(0,y,0,0),
            SIMD4<Float>(0,0,z,0),
            SIMD4<Float>(0,0,0,1)
        )
    }
    
    func scaleBy(x: Float, y: Float, z: Float) -> matrix_float4x4 {
        let scaledMatrix = matrix_float4x4(scaleX: x, y: y, z: z)
        return self * scaledMatrix
    }
    
    
    init(rotationAngle angle: Float, x: Float, y: Float, z: Float) {
        self.init()
        
        // Normalize axis
        let axis = simd_normalize(SIMD3<Float>(x, y, z))
        let c = cos(angle)
        let s = sin(angle)
        let t = 1 - c
        
        let x = axis.x, y = axis.y, z = axis.z
        
        columns = (
            SIMD4<Float>(t*x*x + c,     t*x*y + s*z,   t*x*z - s*y,   0),
            SIMD4<Float>(t*x*y - s*z,   t*y*y + c,     t*y*z + s*x,   0),
            SIMD4<Float>(t*x*z + s*y,   t*y*z - s*x,   t*z*z + c,     0),
            SIMD4<Float>(0,             0,             0,             1)
        )
    }
    
    func rotateBy(angle: Float, x: Float, y: Float, z: Float) -> matrix_float4x4 {
        let rotationMatrix = matrix_float4x4(rotationAngle: angle, x: x, y: y, z: z)
        return self * rotationMatrix
    }
    
    init(perspectiveFovDegrees fovDegrees: Float, aspect: Float, nearZ: Float, farZ: Float) {
        self.init()
        
        let fovRadians = fovDegrees * (.pi / 180)
        let yScale = 1 / tan(fovRadians * 0.5)
        let xScale = yScale / aspect
        let zRange = farZ - nearZ
        
        let zScale = -(farZ + nearZ) / zRange
        let wzScale = -2 * farZ * nearZ / zRange
        
        columns = (
            SIMD4<Float>(xScale, 0, 0, 0),
            SIMD4<Float>(0, yScale, 0, 0),
            SIMD4<Float>(0, 0, zScale, -1),
            SIMD4<Float>(0, 0, wzScale, 0)
        )
    }
    
}
