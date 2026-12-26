#version 330 compatibility
/* RENDERTARGETS: 0 */
#include "/lib/water.glsl"
uniform sampler2D colortex0,colortex2;
const bool colortex2MipmapEnabled = true;
in vec2 texcoord;
void main(){
 vec3 c=texture(colortex0,texcoord).rgb;
 vec4 r=textureLod(colortex2,texcoord,0.);
 if(r.a>.001){
  // Premultiplied weights keep land, the hand and bottom detail out of the filter.
  float radius=REFLECTION_BLUR*mix(.0021,.008,smoothstep(.15,.55,r.a));
  float lod=max(.0,log2(max(radius,.00001)*float(textureSize(colortex2,0).y)));
  vec2 dy=vec2(0.,radius);
  vec4 a=.52*textureLod(colortex2,texcoord,lod);
  a+=.24*(textureLod(colortex2,texcoord+dy,lod)+textureLod(colortex2,texcoord-dy,lod));
  c+=mix(r.rgb,a.rgb*r.a/max(a.a,.001),smoothstep(.006,.065,a.a)*.96);
 }
 gl_FragData[0]=vec4(c,1.);
}
