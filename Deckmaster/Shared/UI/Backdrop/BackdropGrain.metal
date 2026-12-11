#include <metal_stdlib>
using namespace metal;

static float grainHash(uint2 pixel, uint seed) {
    uint value = (pixel.x * 1597334677u) ^ (pixel.y * 3812015801u) ^ (seed * 2654435761u);
    value ^= value >> 16;
    value *= 2246822519u;
    value ^= value >> 13;
    value *= 3266489917u;
    value ^= value >> 16;
    return float(value & 0xFFFFu) / 65535.0;
}

[[ stitchable ]] half4 backdropGrain(float2 position, half4 color, float displayScale, float amount) {
    // One grain per device pixel, so stretched washes don't band into steps.
    uint2 pixel = uint2(max(position * displayScale, float2(0.0)));
    // Two uniform draws summed make a triangular spread: dithers like film, never speckles.
    float noise = grainHash(pixel, 1u) + grainHash(pixel, 2u) - 1.0;
    half3 grained = color.rgb + half(noise * amount) * color.a;
    return half4(clamp(grained, half3(0.0h), half3(color.a)), color.a);
}
