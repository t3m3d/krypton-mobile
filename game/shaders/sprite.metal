#include <metal_stdlib>
using namespace metal;
// Matching std430/Metal layout: three float4s per instance (48 bytes).
struct Sprite { float4 centerHalf; float4 angleMisc; float4 tint; };
struct VertexOut { float4 position [[position]]; float2 uv; float4 tint; };
vertex VertexOut spriteVertex(uint vid [[vertex_id]], uint iid [[instance_id]],
 constant Sprite *sprites [[buffer(0)]], constant float4 &viewport [[buffer(1)]]) {
 const float2 corners[6]={float2(-1,-1),float2(1,-1),float2(-1,1),float2(-1,1),float2(1,-1),float2(1,1)};
 Sprite s=sprites[iid]; float2 q=corners[vid]; float2 p=q*s.centerHalf.zw;
 float c=cos(s.angleMisc.x), sn=sin(s.angleMisc.x);
 p=float2(c*p.x-sn*p.y,sn*p.x+c*p.y)+s.centerHalf.xy;
 VertexOut v; float2 ndc=p/viewport.xy*2.0-1.0; v.position=float4(ndc.x,-ndc.y,0,1); v.uv=q*.5+.5; v.tint=s.tint; return v;
}
fragment float4 spriteFragment(VertexOut v [[stage_in]],texture2d<float> atlas [[texture(0)]],sampler smp [[sampler(0)]]) {
 float4 c=atlas.sample(smp,v.uv)*v.tint; return float4(c.rgb*c.a,c.a);
}
