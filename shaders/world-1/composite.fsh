#version 330 compatibility
/* RENDERTARGETS: 0 */
#include "/lib/nether.glsl"
uniform sampler2D colortex0,colortex1;
const bool colortex1Clear = true;
const vec4 colortex1ClearColor = vec4(0.0, 0.0, 0.0, 0.0);
const bool colortex1MipmapEnabled = true;
uniform float viewHeight;
#define NETHER_GLOW 0.6 // [0.0 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
vec3 glow(vec2 uv){
 float l=log2(max(viewHeight/540.,.5));
 vec3 nearGlow=textureLod(colortex1,uv,2.4+l).rgb;
 vec3 medium=textureLod(colortex1,uv,4.2+l).rgb;
 vec3 wide=textureLod(colortex1,uv,5.8+l).rgb;
 vec3 core=textureLod(colortex1,uv,0.).rgb;
 return (.39*nearGlow+.35*medium+.28*wide)*(1.-smoothstep(.10,.60,max(core.r,max(core.g,core.b))));
}
uniform mat4 gbufferProjectionInverse,gbufferModelViewInverse;
uniform vec3 cameraPosition;
uniform float far;
uniform int isEyeInWater;
uniform mat4 gbufferProjection;
#include "/lib/scene_depth.glsl"
in vec2 texcoord;
#define NETHER_FOG 0.7 // [0.0 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
#define NETHER_MIST 0.8 // [0.0 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
vec3 atmosphere(vec3 c,vec3 p,float z){
 float dist=length(p);
 vec3 low=netherPalette(vec3(.31,.59,1.02),vec3(.33,.68,1.09),vec3(.19,.62,.73),vec3(.25,.68,.89),vec3(.35,.34,.43));
 vec3 high=netherPalette(vec3(.49,.46,.44),vec3(.44,.44,.43),vec3(.33,.51,.51),vec3(.34,.45,.5),vec3(.42,.39,.39));
 // Integrate layered fog from the visible surface back to the eye.
 float path=min(128.,dist);
 vec3 ray=p/max(dist,.001);
 float stepLen=path/8.;
 float start=cameraPosition.y+gbufferModelViewInverse[3].y;
 // Lower the transition in deep caverns so the ceiling stays visible.
 float ceiling=min(84.,start+2.);
 float fade=smoothstep(.57,.98,dist/far);
 if(z>=.999999)c=mix(low,high,smoothstep(ceiling-14.,ceiling+2.,start+ray.y*path));
 // Retain the warm core of lava falls and the cyan core of soul fire through mist.
 float emission=max(max(c.r,c.g),c.b);
 float density=NETHER_FOG*smoothstep(7.,44.,dist)*(1.-.47*smoothstep(.58,.93,emission));
 for(int i=7;i>=0;i--){
  float t=(float(i)+.5)*stepLen;
  float y=start+ray.y*t;
  vec2 xz=cameraPosition.xz+ray.xz*t;
  float drift=1.6*sin(.071*xz.x+.04*xz.y)+1.2*sin(.095*xz.y-.037*xz.x);
  float mist=(1.-smoothstep(ceiling-14.,ceiling+2.,y+drift))*NETHER_MIST;
  float extinction=(.013+.037*mist)*density*smoothstep(1.,21.,t);
  vec3 scatter=mix(high,low,mist)*(1.-.45*smoothstep(86.,115.,y));
  c=mix(c,scatter,1.-exp(-stepLen*extinction-fade*NETHER_FOG*.23));
 }
 return c;
}
void main(){
 float z=sceneDepth(texcoord);
 vec4 v=gbufferProjectionInverse*vec4(vec3(texcoord,z)*2.-1.,1.);
 vec3 p=mat3(gbufferModelViewInverse)*(v.xyz/v.w);
 vec3 c=texture(colortex0,texcoord).rgb;
 if(isEyeInWater==0){
  c=atmosphere(c,p,z);
  c+=NETHER_GLOW*glow(texcoord);
 }
 gl_FragData[0]=vec4(c,1.);
}
