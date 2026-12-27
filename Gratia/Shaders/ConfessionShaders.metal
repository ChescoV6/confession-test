#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>

using namespace metal;

static float gratiaHash(float2 p) {
    p = fract(p * float2(123.34, 456.21));
    p += float2(dot(p, p + float2(45.32)));
    return fract(p.x * p.y);
}

static float gratiaNoise(float2 p) {
    float2 i = floor(p);
    float2 f = fract(p);
    f = f * f * (float2(3.0) - float2(2.0) * f);
    float a = gratiaHash(i);
    float b = gratiaHash(i + float2(1.0, 0.0));
    float c = gratiaHash(i + float2(0.0, 1.0));
    float d = gratiaHash(i + float2(1.0, 1.0));
    return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

[[ stitchable ]] float2 gratiaShimmer(float2 position, float time, float strength, float2 size) {
    float2 safeSize = max(size, float2(1.0));
    float2 uv = position / safeSize;
    float vertical = smoothstep(0.22, 0.9, uv.y);
    float ripple = sin(position.y * 0.052 + time * 3.4 + sin(position.x * 0.021 + time * 1.4) * 1.5);
    float curl = (gratiaNoise(float2(position.x * 0.018, position.y * 0.016 - time * 1.15)) - 0.5) * 2.0;
    float offset = (ripple * 0.55 + curl) * strength * vertical;
    return position + float2(offset, offset * 0.16);
}

[[ stitchable ]] half4 gratiaBloom(
    float2 position,
    SwiftUI::Layer layer,
    float2 size,
    float bloomStrength,
    float warmth
) {
    half4 base = layer.sample(position);
    float3 glow = float3(0.0);
    const int sampleCount = 8;
    for (int i = 0; i < sampleCount; i++) {
        float angle = (float(i) / float(sampleCount)) * 6.2831853;
        float2 offset = float2(cos(angle), sin(angle)) * 2.6;
        float2 samplePosition = clamp(position + offset, float2(0.0), max(size - float2(1.0), float2(0.0)));
        float3 sampleColor = float3(layer.sample(samplePosition).rgb);
        glow += max(sampleColor - float3(0.34), float3(0.0));
    }
    glow /= float(sampleCount);
    float3 warmTint = mix(float3(1.0), float3(1.08, 1.0, 0.9), float3(clamp(warmth, 0.0, 1.0)));
    float3 result = (float3(base.rgb) + glow * bloomStrength) * warmTint;
    return half4(half3(clamp(result, float3(0.0), float3(1.0))), base.a);
}

[[ stitchable ]] half4 gratiaGrade(
    float2 position,
    half4 color,
    float2 size,
    float time,
    float warmth,
    float vignette,
    float grainAmount
) {
    float3 rgb = float3(color.rgb);
    float3 warmTint = float3(1.06, 0.99, 0.90);
    float3 coolTint = float3(0.93, 0.96, 1.05);
    rgb *= mix(coolTint, warmTint, float3(clamp(warmth, 0.0, 1.0)));

    float2 uv = position / max(size, float2(1.0));
    float2 centered = uv - float2(0.5);
    float distanceFromCenter = length(centered * float2(1.05, 1.12));
    float vignetteFactor = 1.0 - smoothstep(0.24, 0.88, distanceFromCenter);
    rgb *= mix(1.0, vignetteFactor, clamp(vignette, 0.0, 1.0));

    float grain = (gratiaNoise(float2(position.x * 0.85, position.y * 0.85 + time * 41.0)) - 0.5) * grainAmount;
    rgb += float3(grain);

    return half4(half3(clamp(rgb, float3(0.0), float3(1.0))), color.a);
}
