#include <metal_stdlib>
using namespace metal;

[[ stitchable ]] half4 tableSavedRipple(float2 position, float4 bounds, float progress, half4 tint) {
    float2 center = bounds.xy + bounds.zw * 0.5;
    float distance = length((position - center) / max(bounds.zw * 0.5, float2(1.0)));
    float easing = 1.0 - (1.0 - progress) * (1.0 - progress);
    float radius = mix(0.35, 0.91, easing);
    float ring = 1.0 - smoothstep(0.015, 0.075, abs(distance - radius));
    float opacity = ring * 0.55 * smoothstep(0.0, 0.14, progress) * (1.0 - progress);
    return tint * half(opacity);
}
