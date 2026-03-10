#include <metal_stdlib>
using namespace metal;

struct VertexOut {
    float4 position [[position]];
    float2 uv;
};

struct TouchInfo {
    float2 position;
    float time;
    float intensity;
};

vertex VertexOut fluid_vertex(uint vid [[vertex_id]]) {
    const float2 vertices[] = {
        float2(-1, -1), float2(1, -1), float2(-1, 1),
        float2(-1, 1), float2(1, -1), float2(1, 1)
    };
    
    VertexOut out;
    out.position = float4(vertices[vid], 0, 1);
    out.uv = vertices[vid] * 0.5 + 0.5;
    return out;
}

fragment float4 fluid_fragment(VertexOut in [[stage_in]],
                               constant float &time [[buffer(0)]],
                               constant TouchInfo *touches [[buffer(1)]],
                               constant uint &touchCount [[buffer(2)]]) {
    float2 uv = in.uv;
    float color = 0.0;
    
    for (uint i = 0; i < touchCount; i++) {
        float2 distVec = uv - touches[i].position;
        float dist = length(distVec);
        
        // Ripple effect simulation
        float ripple = sin(dist * 40.0 - (time - touches[i].time) * 10.0) * 0.5 + 0.5;
        float decay = exp(-dist * 5.0) * exp(-(time - touches[i].time) * 2.0);
        color += ripple * decay * touches[i].intensity;
    }
    
    // Base surface color (deep blue) + ripple highlight (light blue)
    float3 baseColor = float3(0.05, 0.1, 0.2);
    float3 rippleColor = float3(0.4, 0.7, 1.0);
    
    return float4(baseColor + rippleColor * color, 1.0);
}
