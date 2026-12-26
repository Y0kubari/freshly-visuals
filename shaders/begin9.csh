#version 430
#include "/lib/dust_grid.glsl"
#include "/lib/water_glints.glsl"
uniform vec3 cameraPosition;
uniform mat4 gbufferModelViewInverse;
uniform float frameTimeCounter;
uniform ivec2 eyeBrightnessSmooth;
uniform int isEyeInWater;
layout(local_size_x=8,local_size_y=8,local_size_z=2) in;
const ivec3 workGroups=ivec3(2,2,8);
void main(){
 if(CAVE_DUST<=0. || cameraPosition.y>=76. || isEyeInWater!=0 || eyeBrightnessSmooth.y>=128)return;
 vec3 origin=cameraPosition+gbufferModelViewInverse[3].xyz;
 vec3 cell=floor(origin)+vec3(gl_GlobalInvocationID)-8.;
 for(int i=0;i<3;i++){
  float seed=hash(cell.xy+cell.z*vec2(13.,37.)+float(i)*71.);
  float phase=seed*100.+frameTimeCounter*.48;
  centersVV[dustIndex(ivec3(cell),i)]=.5+.36*vec2(sin(phase),cos(phase*1.37+seed));
  cell=cell.yzx;
 }
}
