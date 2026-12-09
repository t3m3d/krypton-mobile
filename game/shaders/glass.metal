#include <metal_stdlib>
using namespace metal;
// Mirrors four vec4 std140 uniforms in the Vulkan shader (64 bytes).
struct Glass { float4 tint; float4 panel; float4 params; float4 viewport; };
struct GlassOut { float4 position [[position]]; float2 uv; };
vertex GlassOut glassVertex(uint vid [[vertex_id]]) {
 float2 p=float2((vid<<1)&2,vid&2); GlassOut o;
 o.uv=p; o.position=float4(p.x*2.0-1.0,1.0-p.y*2.0,0,1); return o;
}
fragment float4 glassFragment(GlassOut in [[stage_in]],constant Glass &g [[buffer(0)]],
 texture2d<float> backdrop [[texture(0)]],texture2d<float> normals [[texture(1)]],sampler smp [[sampler(0)]]) {
 float2 size=max(g.viewport.xy,float2(1)); float2 halfsize=max(g.panel.zw,float2(0));
 float r=clamp(g.params.x,0.0,min(halfsize.x,halfsize.y));
 float2 d=abs(in.uv*size-g.panel.xy)-halfsize+r;
 float sd=length(max(d,float2(0)))+min(max(d.x,d.y),0.0)-r;
 float cover=1.0-smoothstep(-0.75,0.75,sd);
 if(cover<=0.0) return float4(0);
 if(g.viewport.z>0.5) return float4(g.tint.rgb*cover,cover);
 float2 n=normals.sample(smp,in.uv).rg*2.0-1.0;
 float2 base=in.uv+n*clamp(g.params.z,0.0,48.0)/size;
 float2 stepUV=float2(clamp(g.params.y,0.0,32.0))/size;
 float3 blur=backdrop.sample(smp,clamp(base,0.0,1.0)).rgb*4.0;
 blur+=backdrop.sample(smp,clamp(base+float2(stepUV.x,0),0.0,1.0)).rgb;
 blur+=backdrop.sample(smp,clamp(base-float2(stepUV.x,0),0.0,1.0)).rgb;
 blur+=backdrop.sample(smp,clamp(base+float2(0,stepUV.y),0.0,1.0)).rgb;
 blur+=backdrop.sample(smp,clamp(base-float2(0,stepUV.y),0.0,1.0)).rgb;
 blur*=0.125;
 float rim=exp(-abs(sd)*0.35)*clamp(0.5-0.5*n.y,0.0,1.0)*0.16;
 float3 rgb=clamp(mix(blur,g.tint.rgb,clamp(g.tint.a,0.0,1.0))+rim,0.0,1.0);
 float a=cover*clamp(g.params.w,0.0,1.0); return float4(rgb*a,a);
}
