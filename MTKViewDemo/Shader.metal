//
//  Shader.metal
//  MTKViewDemo
//
//  Created by Gourob Mazumder on 13/10/25.
//

#include <metal_stdlib>
using namespace metal;

struct Constants {
    float moveBy;
};

vertex
float4 vertex_main
(
 const device packed_float3 *vertices [[buffer(0)]],
 constant Constants &constants [[buffer(1)]],
 uint vertexId [[vertex_id]]
 
 ) {
    float4 position  = float4(vertices[vertexId], 1.0);
    position.x += constants.moveBy;
    return position;
    
}

fragment float4 fragment_main(float4 position [[stage_in]]) {
    return float4(1.0, 0.0, 0.0, 1.0);
}

