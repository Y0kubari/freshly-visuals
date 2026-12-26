#version 330 compatibility
#include "/lib/drop_write.glsl"
#include "/lib/block_write.glsl"
attribute vec4 mc_Entity;
uniform mat4 shadowModelViewInverse,gbufferModelViewInverse;
#include "/lib/warp.glsl"
out vec2 uv;
void main(){
 int id=int(mc_Entity.x+.5);
 if(id==10003 || (id>=11001 && id<=11305))recordBlock(id,(shadowModelViewInverse*gl_ModelViewMatrix*gl_Vertex).xyz-gbufferModelViewInverse[3].xyz);
 #ifdef DROP_LIGHTS
 if(entityId==12001)recordDrop((shadowModelViewInverse*gl_ModelViewMatrix*gl_Vertex).xyz-gbufferModelViewInverse[3].xyz);
 #endif
 gl_Position=ftransform();
 gl_Position.xyz=warp(gl_Position.xyz);
 uv=(gl_TextureMatrix[0]*gl_MultiTexCoord0).xy;
}
