#include <metal_stdlib>
using namespace metal;

[[ stitchable ]] half4 passportStampFoil(float2 position, float4 bounds, float phase) {
    float2 uv = (position - bounds.xy) / max(bounds.zw, float2(1.0));
    float diagonal = uv.x + uv.y * 0.58;
    float sweep = 0.79 + 0.62 * sin(phase);
    float reflection = diagonal - sweep;
    float glint = 1.0 - smoothstep(0.02, 0.20, abs(reflection));
    float hue = diagonal * 7.5 + reflection * 3.2;
    half3 spectrum = half3(0.61 + 0.34 * cos(hue + float3(0.0, 2.094, 4.189)));
    half3 tint = mix(spectrum, half3(0.97h, 0.98h, 1.0h), half(glint * 0.52));
    half alpha = half(0.38 + glint * 0.40);
    return half4(tint * alpha, alpha);
}
