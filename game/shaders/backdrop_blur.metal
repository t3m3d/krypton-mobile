#include <metal_stdlib>
using namespace metal;
// Paired Metal pass; share the fullscreen vertex geometry and use separate targets.
struct BlurInput { float4 position [[position]]; float2 uv; };
struct BlurUniform { float4 step; };
fragment float4 backdropBlur(BlurInput in [[stage_in]], constant BlurUniform &u [[buffer(0)]], texture2d<float> sourceImage [[texture(0)]], sampler smp [[sampler(0)]]) {
 float2 d=u.step.xy*clamp(u.step.z,0.0f,4.0f);
 constexpr float weights[5]={0.2270270270f,0.1945945946f,0.1216216216f,0.0540540541f,0.0162162162f};
 float3 sum=sourceImage.sample(smp,clamp(in.uv,0.0f,1.0f)).rgb*weights[0];
 for(int i=1;i<=4;i++) {
  sum+=(sourceImage.sample(smp,clamp(in.uv+d*float(i),0.0f,1.0f)).rgb+sourceImage.sample(smp,clamp(in.uv-d*float(i),0.0f,1.0f)).rgb)*weights[i];
 }
 return float4(sum,1.0f);
}
