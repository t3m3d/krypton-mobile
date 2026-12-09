#version 450
struct Sprite { vec4 centerHalf; vec4 angleMisc; vec4 tint; };
layout(std430,set=0,binding=0) readonly buffer Instances { Sprite sprites[]; };
layout(push_constant) uniform Viewport { vec4 viewport; } pc;
layout(location=0) out vec2 uv;
layout(location=1) out vec4 tint;
void main(){
 const vec2 corners[6]=vec2[6](vec2(-1,-1),vec2(1,-1),vec2(-1,1),vec2(-1,1),vec2(1,-1),vec2(1,1));
 Sprite s=sprites[gl_InstanceIndex];vec2 q=corners[gl_VertexIndex];vec2 p=q*s.centerHalf.zw;
 float c=cos(s.angleMisc.x),sn=sin(s.angleMisc.x);p=vec2(c*p.x-sn*p.y,sn*p.x+c*p.y)+s.centerHalf.xy;
 vec2 ndc=p/pc.viewport.xy*2.0-1.0;gl_Position=vec4(ndc.x,ndc.y,0,1);uv=q*.5+.5;tint=s.tint;
}
