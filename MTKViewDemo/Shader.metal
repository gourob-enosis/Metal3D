//
//  Shader.metal
//  MTKViewDemo
//
//  Created by Gourob Mazumder on 13/10/25.
//

#include <metal_stdlib>
using namespace metal;

struct ModelConstants {
    float4x4 modelViewMatrix;
};

struct VertexIn {
    float4 position [[attribute(0)]];
    float4 color [[attribute(1)]];
    float2 texture [[attribute(2)]];
};


struct VertexOut {
    float4 position [[position]];
    float4 color;
    float2 texture;
};


vertex
VertexOut vertex_main
(const VertexIn vertexIn [[stage_in]],
 constant ModelConstants &modelConstants [[buffer(1)]]) {
    VertexOut vertexOut;
    vertexOut.position = modelConstants.modelViewMatrix * vertexIn.position;
    vertexOut.color = vertexIn.color;
    vertexOut.texture = vertexIn.texture;
    return vertexOut;
    
}

fragment
half4 fragment_main(VertexOut vertexIn [[stage_in]]) {
    return half4(vertexIn.color);
}

fragment
half4 texture_main
(
 VertexOut vertexIn [[stage_in]],
 sampler sampler [[sampler(0)]],
 texture2d<float> texture [[texture(0)]]
 ) {
    float4 color = texture.sample(sampler, vertexIn.texture);
    return half4(color.r, color.g, color.b, 1);
}
