#include <metal_stdlib>
using namespace metal;

static float patternHash(float2 cell, float seed) {
    return fract(sin(dot(cell, float2(127.1, 311.7)) + seed * 74.7) * 43758.5453);
}

/// Halftone dots that shrink down the wash, like a printed screen.
static float dots(float2 position, float height) {
    const float cell = 10.0;
    float2 local = fract(position / cell) - 0.5;
    float fade = saturate(position.y / height);
    float radius = mix(2.0, 0.5, fade);
    return 1.0 - smoothstep(radius - 0.6, radius + 0.2, length(local) * cell);
}

/// Ordered 4×4 dither in chunky pixels, thinning out down the wash.
static float dither(float2 position, float height) {
    const float pixel = 3.0;
    const float bayer[16] = { 0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5 };
    uint2 cell = uint2(max(position / pixel, float2(0.0)));
    float threshold = (bayer[(cell.y % 4) * 4 + cell.x % 4] + 0.5) / 16.0;
    float density = (1.0 - saturate(position.y / height)) * 0.55;
    return threshold < density ? 1.0 : 0.0;
}

/// Soft out-of-focus spots of light, one per large cell at a random place.
static float glow(float2 position) {
    const float cell = 120.0;
    float2 base = floor(position / cell);
    float strongest = 0.0;
    for (int y = -1; y <= 1; y++) {
        for (int x = -1; x <= 1; x++) {
            float2 neighbour = base + float2(x, y);
            float2 centre = (neighbour + float2(patternHash(neighbour, 1.0), patternHash(neighbour, 2.0))) * cell;
            float radius = mix(28.0, 56.0, patternHash(neighbour, 3.0));
            float spot = 1.0 - smoothstep(0.0, radius, distance(position, centre));
            strongest = max(strongest, spot * spot);
        }
    }
    return strongest;
}

/// Lays a theme's pattern over a wash in `ink`. Kind: 1 dots, 2 dither, 3 glow.
[[ stitchable ]] half4 themePattern(float2 position, half4 color, float kind, half4 ink, float amount, float height) {
    float coverage = 0.0;
    if (kind == 1.0) {
        coverage = dots(position, height);
    } else if (kind == 2.0) {
        coverage = dither(position, height);
    } else if (kind == 3.0) {
        coverage = glow(position);
    }
    half3 painted = mix(color.rgb, ink.rgb * color.a, half(coverage * amount));
    return half4(painted, color.a);
}
