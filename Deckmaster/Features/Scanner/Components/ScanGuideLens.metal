#include <metal_stdlib>
using namespace metal;

[[ stitchable ]] float2 scanGuideLens(float2 position, float4 bounds) {
    float2 center = bounds.xy + bounds.zw * 0.5;
    float2 normalized = (position - center) / max(bounds.zw * 0.5, float2(1.0));
    // Sample inward at the corners, bowing the secondary outline outward.
    float bend = 2.5 * smoothstep(0.55, 1.0, length(normalized));
    return position - clamp(normalized, -1.0, 1.0) * bend;
}
