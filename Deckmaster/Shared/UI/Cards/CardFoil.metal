#include <metal_stdlib>
using namespace metal;

[[ stitchable ]] half4 cardFoilFinish(
    float2 position, float4 bounds, float2 tilt, float reverse
) {
    float2 size = max(bounds.zw, float2(1.0));
    float2 uv = (position - bounds.xy) / size;

    // Measure the rim in fractions of card width so it is equally wide on all four sides.
    float2 edge = min(uv, 1.0 - uv) * (size / size.x);
    float inset = min(edge.x, edge.y);
    float rim = 1.0 - smoothstep(0.027, 0.037, inset);
    float bevel = smoothstep(0.0, 0.005, inset) * (1.0 - smoothstep(0.007, 0.014, inset));

    float2 centered = uv - 0.5;
    float diagonal = centered.x + centered.y * mix(0.62, -0.78, reverse);
    float reflection = diagonal - dot(tilt, float2(1.1, mix(0.72, -0.72, reverse)));
    float distance = abs(reflection);
    float band = 1.0 - smoothstep(0.03, 0.30, distance);
    float specular = 1.0 - smoothstep(0.007, 0.056, distance);
    float hue = reflection * 20.0 + centered.y * 3.8 + reverse * 1.8;
    half3 spectrum = half3(0.64 + 0.36 * cos(hue + float3(0.0, 2.094, 4.189)));
    half3 light = mix(spectrum, half3(1.0h), half(specular * 0.72));

    half rimAlpha = half(rim * mix(0.86, 0.0, reverse));
    half3 graphite = mix(half3(0.16h, 0.18h, 0.21h), half3(0.37h, 0.40h, 0.44h), half(bevel));
    half lightAlpha = half(0.04 + band * 0.24 + specular * 0.24 + rim * (0.03 + band * 0.21));

    // Composite the reflection over the rim and return premultiplied color.
    half visibleRim = rimAlpha * (1.0h - lightAlpha);
    return half4(light * lightAlpha + graphite * visibleRim, lightAlpha + visibleRim);
}
