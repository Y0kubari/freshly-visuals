#version 330 compatibility
/* DRAWBUFFERS:0 */
uniform sampler2D colortex0;
uniform mat4 gbufferProjectionInverse,gbufferModelViewInverse;
uniform float frameTimeCounter,far;
uniform int isEyeInWater;
#include "/lib/end.glsl"
uniform mat4 gbufferProjection;
#include "/lib/scene_depth.glsl"
in vec2 texcoord;
void main(){
 float z=sceneDepth(texcoord);
 vec4 vp=gbufferProjectionInverse*vec4(vec3(texcoord,z)*2.-1.,1.);
 vec3 p=mat3(gbufferModelViewInverse)*vp.xyz/max(vp.w,.000001);
 vec3 ray=normalize(p);
 float pulse=endPulse();
 vec3 sky=endSky(ray,pulse);
 vec3 c=texture(colortex0,texcoord).rgb;
 float dist=length(p);
 float haze=1.-exp(-END_FOG*.004*max(0.,dist-10.));
 haze=mix(haze,1.,smoothstep(.88,1.08,dist/far));
 if(isEyeInWater==0)c=mix(c,sky,z>=1.?1.:haze);
 gl_FragData[0]=vec4(c,1.);
}
