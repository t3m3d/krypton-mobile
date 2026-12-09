#version 450
// Inputs: resolved linear, opaque backdrop; normal map encoded in RG; screen UV.
// Output: premultiplied linear RGBA. Composite with ONE, ONE_MINUS_SRC_ALPHA.
layout(set=0,binding=0) uniform sampler2D backdrop;
layout(set=0,binding=1) uniform sampler2D normals;
layout(std140,set=0,binding=2) uniform Glass {
 vec4 tint;             // RGB tint, A mix
 vec4 panel;            // center xy, half extents zw, all in pixels
 vec4 params;           // radius px, blur px, displacement px, opacity
 vec4 viewport;         // width, height, reducedTransparency, reserved
} g;
layout(location=0) in vec2 uv;
layout(location=0) out vec4 color;
void main(){
 vec2 size=max(g.viewport.xy,vec2(1));
 vec2 halfsize=max(g.panel.zw,vec2(0));
 float r=clamp(g.params.x,0.0,min(halfsize.x,halfsize.y));
 vec2 d=abs(uv*size-g.panel.xy)-halfsize+vec2(r);
 float sd=length(max(d,vec2(0)))+min(max(d.x,d.y),0.0)-r;
 float cover=1.0-smoothstep(-0.75,0.75,sd);
 if(cover<=0.0){color=vec4(0);return;}
 if(g.viewport.z>0.5){color=vec4(g.tint.rgb*cover,cover);return;}
 vec2 n=texture(normals,uv).rg*2.0-1.0;
 vec2 off=n*clamp(g.params.z,0.0,48.0)/size;
 vec2 stepUV=vec2(clamp(g.params.y,0.0,32.0))/size;
 vec2 base=uv+off;
 vec3 blur=texture(backdrop,clamp(base,0.0,1.0)).rgb*4.0;
 blur+=texture(backdrop,clamp(base+vec2(stepUV.x,0),0.0,1.0)).rgb;
 blur+=texture(backdrop,clamp(base-vec2(stepUV.x,0),0.0,1.0)).rgb;
 blur+=texture(backdrop,clamp(base+vec2(0,stepUV.y),0.0,1.0)).rgb;
 blur+=texture(backdrop,clamp(base-vec2(0,stepUV.y),0.0,1.0)).rgb;
 blur*=0.125;
 float rim=exp(-abs(sd)*0.35)*clamp(0.5-0.5*n.y,0.0,1.0)*0.16;
 vec3 rgb=clamp(mix(blur,g.tint.rgb,clamp(g.tint.a,0.0,1.0))+vec3(rim),0.0,1.0);
 float a=cover*clamp(g.params.w,0.0,1.0);
 color=vec4(rgb*a,a);
}
