#include <metal_stdlib>
using namespace metal;

static float rosette(float2 offset, float spacing, float lobes, float twist) {
    float radius = length(offset);
    float angle = atan2(offset.y, offset.x);
    float phase = lobes * angle + log2(1.0 + radius / spacing) * twist;
    float warped = radius / (1.0 + 0.105 * cos(phase));
    float lineDistance = abs(fract(warped / spacing + 0.5) - 0.5) * spacing;
    float line = 1.0 - smoothstep(0.08, 0.62, lineDistance);
    return line * smoothstep(4.0, 12.0, radius);
}

[[ stitchable ]] half4 passportGuilloche(float2 position, float4 bounds, half4 ink) {
    float2 local = position - bounds.xy;
    float primary = rosette(local - bounds.zw * float2(0.84, 0.24), 6.6, 8.0, 1.7);
    float secondary = rosette(local - bounds.zw * float2(0.10, 0.69), 8.4, 6.0, -1.5);
    return ink * half(max(primary * 0.13, secondary * 0.075));
}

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
