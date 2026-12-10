#include <metal_stdlib>
using namespace metal;

[[ stitchable ]] half4 missingCardPaperGrain(float2 position, half4 color) {
    // Hash card-local points so the grain stays still as the card scrolls.
    uint2 point = uint2(max(position, float2(0.0)));
    uint grain = (point.x * 1597334677u) ^ (point.y * 3812015801u);
    grain ^= grain >> 16;
    grain *= 2246822519u;
    grain ^= grain >> 13;

    constexpr half grainAmplitude = 0.08h;
    half variation = (half(grain & 255u) / 255.0h * 2.0h - 1.0h) * grainAmplitude;
    half3 paper = clamp(color.rgb + variation * color.a, half3(0.0h), half3(color.a));
    return half4(paper, color.a);
}
