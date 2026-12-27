// Axiom Replace can write invalid depth without a matching colour pass.
// Use the opaque snapshot and the depth saved by translucent block shaders.
#include "/lib/axiom.glsl"
uniform sampler2D depthtex1,colortex3,depthtex0;
#ifdef AXIOM_COMPAT
const bool colortex3Clear = true;
const vec4 colortex3ClearColor = vec4(0.0,0.0,0.0,0.0);
#ifndef OVERWORLD
/* const int colortex3Format = RGBA16F; */
#endif
float sceneDepth(vec2 uv){
 float opaque=textureLod(depthtex1,uv,0.).r;
 float surface=textureLod(colortex3,uv,0.).a;
 if(surface<=0.)return opaque;
 vec4 clip=gbufferProjection*vec4(0.,0.,-surface,1.);
 return min(opaque,clip.z/clip.w*.5+.5);
}
#else
float sceneDepth(vec2 uv){return texture(depthtex0,uv).r;}
#endif
