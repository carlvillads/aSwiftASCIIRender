//
//  ASCII.metal
//  asciiRender
//
//  Created by Carl Villads Priisholm on 03/01/2026.
//

#include <metal_stdlib>
using namespace metal;
#include <SceneKit/scn_metal>

struct VertexInput {
    float4 position [[attribute(SCNVertexSemanticPosition)]];
    float2 texcoord [[attribute(SCNVertexSemanticTexcoord0)]];
};

struct VertexOutput {
    float4 position [[position]];
    float2 texcoord;
};

vertex VertexOutput ascii_vertex(VertexInput in [[stage_in]]) {
    VertexOutput out;
    out.position = in.position;
    out.texcoord = in.texcoord;
    return out;
}

fragment half4 ascii_fragment(VertexOutput in [[stage_in]],
                              texture2d<float, access::sample> sceneSampler [[texture(0)]],
                              texture2d<float, access::sample> asciiSampler [[texture(1)]],
                              constant float& numCharsInput [[buffer(0)]])
{
    constexpr sampler s(address::clamp_to_edge, filter::nearest);
    constexpr sampler atlasSampler(address::clamp_to_edge, filter::nearest);
    
    float pixelSize = 20.0;
    float numChars  = max(numCharsInput, 95.0);
    float width     = float(sceneSampler.get_width());
    float height    = float(sceneSampler.get_height());
    
    float2 pixelCounts = float2(width, height) / pixelSize;
    float2 gridUV      = floor(in.texcoord * pixelCounts) / pixelCounts;
    
    float2 centerUV    = gridUV + (0.5 / pixelCounts);
    float4 sceneColor  = sceneSampler.sample(s, centerUV);
    
    float gray      = dot(sceneColor.rgb, float3(0.299, 0.587, 0.114));
    float charIndex = clamp(floor(gray * (numChars - 1.0)), 0.0, numChars - 1.0);

    float2 localUV = fract(in.texcoord * pixelCounts);
    localUV.y      = 1.0 - localUV.y; // for upsize down text
    
    float u = (charIndex + localUV.x) / numChars;
    float v = localUV.y;
    
    float4 charColor = asciiSampler.sample(atlasSampler, float2(u, v));
    
    float alpha = charColor.a;
    // Apply a threshold to get a crisper mask
    float threshold = 0.5;
    alpha = alpha > threshold ? 1.0 : 0.0;

    return half4(half(alpha), half(alpha), half(alpha), 1.0);
}

