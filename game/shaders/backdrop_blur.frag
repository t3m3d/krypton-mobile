#version 450
// One pass of a 9-tap Gaussian (separable). Use sanitized, linear opaque backdrop only.
layout(set=0,binding=0) uniform sampler2D sourceImage;
layout(std140,set=0,binding=1) uniform Blur { vec4 step; } u; // xy = texel direction, z = radius multiplier [0,4]
layout(location=0) in vec2 uv;
layout(location=0) out vec4 color;
void main() {
 vec2 d=u.step.xy*clamp(u.step.z,0.0,4.0);
 vec3 sum=texture(sourceImage,clamp(uv,0.0,1.0)).rgb*0.2270270270;
 for(int i=1;i<=4;i++) {
  float w= i==1?0.1945945946:i==2?0.1216216216:i==3?0.0540540541:0.0162162162;
  sum+=(texture(sourceImage,clamp(uv+d*float(i),0.0,1.0)).rgb+texture(sourceImage,clamp(uv-d*float(i),0.0,1.0)).rgb)*w;
 }
 color=vec4(sum,1.0);
}
