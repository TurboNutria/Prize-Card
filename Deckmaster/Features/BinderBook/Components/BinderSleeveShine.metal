#include <metal_stdlib>
using namespace metal;

[[ stitchable ]] half4 binderSleeveShine(
    float2 position, float4 bounds, float radius, float2 tilt, float offset, float empty
) {
    float2 size = max(bounds.zw, float2(1.0));
    float2 local = position - bounds.xy;
    float2 centered = local / size - 0.5;
    float diagonal = centered.x + centered.y * 0.7;
    float lightPosition = offset + dot(tilt, float2(0.82, 0.52));
    float distance = abs(diagonal - lightPosition);
    float broad = 1.0 - smoothstep(0.03, 0.25, distance);
    float glint = 1.0 - smoothstep(0.008, 0.055, abs(distance - 0.10));

    // The thin weld follows the rounded pocket instead of crossing the corners.
    float2 halfSize = size * 0.5;
    float corner = min(radius, min(halfSize.x, halfSize.y));
    float2 edge = abs(local - halfSize) - (halfSize - corner);
    float inset = corner - (length(max(edge, 0.0)) + min(max(edge.x, edge.y), 0.0));
    float weld = 1.0 - smoothstep(0.30, 0.95, abs(inset - 1.65));

    half reflection = half((0.105 * broad + 0.14 * glint) * mix(1.0, 0.68, empty));
    half seam = half(weld * (0.08 + 0.13 * broad)) * (1.0h - reflection);
    half3 plastic = half3(0.88h, 0.95h, 1.0h);
    half3 seamTint = half3(0.44h, 0.54h, 0.64h);
    return half4(plastic * reflection + seamTint * seam, reflection + seam);
}
