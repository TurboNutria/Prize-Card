#include <metal_stdlib>
using namespace metal;

static float cellNoise(float2 cell) {
    cell = fract(cell * float2(123.34, 456.21));
    cell += dot(cell, cell + 45.32);
    return fract(cell.x * cell.y);
}

static float pixelNoise(uint2 pixel, uint seed) {
    uint value = (pixel.x * 1597334677u) ^ (pixel.y * 3812015801u) ^ (seed * 2654435761u);
    value ^= value >> 16;
    value *= 2246822519u;
    value ^= value >> 13;
    value *= 3266489917u;
    value ^= value >> 16;
    return float(value & 0xFFFFu) / 65535.0;
}

static float2x2 turned(float angle) {
    float sine = sin(angle);
    float cosine = cos(angle);
    return float2x2(float2(cosine, -sine), float2(sine, cosine));
}

// Horizontal colour follows the whole window, including the sidebar. Vertical
// lighting stays near the header even when the window is very wide.
static float2 headerLight(float2 point, float2 tilt) {
    float2 offset = point - float2(0.73, -0.15) - tilt * float2(0.09, 0.045);
    float radius = length(offset * float2(1.0, 1.28));
    float glow = exp(-6.0 * radius * radius);
    float rim = (radius - 0.51) / 0.15;
    float light = 0.24 + 0.24 * glow + 0.33 * exp(-rim * rim) + 0.14 * point.y;
    float hue = smoothstep(0.06, 0.95, point.x + 0.10 * point.y);
    return float2(light, hue);
}

/// Out-of-focus spots of light, one per large cell at a random place.
static float spots(float2 position) {
    const float cell = 120.0;
    float2 base = floor(position / cell);
    float strongest = 0.0;
    for (int y = -1; y <= 1; y++) {
        for (int x = -1; x <= 1; x++) {
            float2 neighbour = base + float2(x, y);
            float2 centre = (neighbour + float2(cellNoise(neighbour + 1.0), cellNoise(neighbour + 2.0))) * cell;
            float away = distance(position, centre) / mix(26.0, 58.0, cellNoise(neighbour + 3.0));
            float spot = (1.0 - smoothstep(0.82, 1.0, away)) * (0.45 + 0.55 * away * away);
            strongest = max(strongest, spot * cellNoise(neighbour + 4.0));
        }
    }
    return strongest;
}

static float3 rampTone(device const float *tones, int index) {
    return float3(tones[index * 3], tones[index * 3 + 1], tones[index * 3 + 2]);
}

/// A colour from one of the ramps, shade to light, blended in OKLab.
static float3 ramp(device const float *tones, int first, float light) {
    float step = saturate(light) * 3.0;
    int index = min(int(step), 2);
    return mix(rampTone(tones, first + index), rampTone(tones, first + index + 1), step - float(index));
}

static float3 codedSRGB(float3 lab) {
    float3 cone = float3(
        lab.x + 0.3963377774 * lab.y + 0.2158037573 * lab.z,
        lab.x - 0.1055613458 * lab.y - 0.0638541728 * lab.z,
        lab.x - 0.0894841775 * lab.y - 1.2914855480 * lab.z
    );
    cone = cone * cone * cone;
    float3 linear = saturate(float3(
        4.0767416621 * cone.x - 3.3077115913 * cone.y + 0.2309699292 * cone.z,
        -1.2684380046 * cone.x + 2.6097574011 * cone.y - 0.3413193965 * cone.z,
        -0.0041960863 * cone.x - 0.7034186147 * cone.y + 1.7076147010 * cone.z
    ));
    return select(1.055 * pow(linear, 1.0 / 2.4) - 0.055, 12.92 * linear, linear <= 0.0031308);
}

/// Pattern is the theme's print. Profile gives the header depth in points,
/// the strength at the top and the residual tint behind the content.
[[ stitchable ]] half4 backdrop(
    float2 position,
    float4 bounds,
    float displayScale,
    float pattern,
    float2 tilt,
    float dimming,
    float3 profile,
    device const float *tones,
    int toneCount
) {
    position -= bounds.xy;
    // A swatch has zero depth and shows a scaled view of the header.
    float depth = profile.x > 0.0 ? min(profile.x, bounds.w * 0.88) : bounds.w;
    float2 point = saturate(position / max(float2(bounds.z, depth), 1.0));
    float strength = mix(profile.y, profile.z, smoothstep(0.08, 1.0, point.y));
    float2 light = headerLight(point, tilt);
    if (pattern == 1.0) {
        // Printed dots at 45°, growing in the shade.
        const float cell = 6.5;
        float2x2 screen = turned(M_PI_4_F);
        float2 local = screen * position / cell;
        float2 centre = floor(local) + 0.5;
        float level = light.x;
        float radius = 0.62 * sqrt(saturate(1.0 - level * 1.05));
        float dot = smoothstep(radius + 0.09, radius - 0.09, length(local - centre));
        light.x = saturate(light.x + mix(0.065, -0.10, dot));
    } else if (pattern == 2.0) {
        // Six intervals and an ordered dither, in a handheld's chunky pixels.
        const float pixel = 3.0;
        const float bayer[16] = { 0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5 };
        float2 cell = floor(position / pixel);
        uint2 place = uint2(max(cell, float2(0.0))) % 4;
        float threshold = (bayer[place.y * 4 + place.x] + 0.5) / 16.0;
        light.x = floor(light.x * 6.0 + threshold) / 6.0;
    } else if (pattern == 3.0) {
        light.x = saturate(light.x + spots(position) * 0.23);
    }

    light.x *= 1.0 - dimming;
    float3 colour = mix(ramp(tones, 0, light.x), ramp(tones, 4, light.x), light.y);
    colour = codedSRGB(mix(rampTone(tones, 8), colour, strength));

    // Grain of a device pixel, so the long gradients don't band into steps.
    uint2 pixel = uint2(max(position * displayScale, float2(0.0)));
    float grain = pixelNoise(pixel, 1u) + pixelNoise(pixel, 2u) - 1.0;
    return half4(half3(saturate(colour + grain * 0.016)), 1.0h);
}
