#version 330 compatibility
#include "/lib/drop_write.glsl"
#include "/lib/block_write.glsl"
attribute vec4 mc_Entity;
uniform mat4 shadowModelViewInverse,gbufferModelViewInverse;
#include "/lib/warp.glsl"
uniform float frameTimeCounter;
#define END_PASS
#include "/lib/end_shadow.glsl"
const float shadowDistance = 112.0; // [64.0 96.0 112.0 144.0 192.0]
out vec2 uv;
void main(){
 recordBlock(int(mc_Entity.x+.5),(shadowModelViewInverse*gl_ModelViewMatrix*gl_Vertex).xyz-gbufferModelViewInverse[3].xyz);
 #ifdef DROP_LIGHTS
 recordDrop((shadowModelViewInverse*gl_ModelViewMatrix*gl_Vertex).xyz-gbufferModelViewInverse[3].xyz);
 #endif
 vec3 p=(shadowModelViewInverse*gl_ModelViewMatrix*gl_Vertex).xyz;
 gl_Position=vec4(endProjection(p,shadowDistance),1.);
 gl_Position.xyz=warp(gl_Position.xyz);
 uv=(gl_TextureMatrix[0]*gl_MultiTexCoord0).xy;
}
