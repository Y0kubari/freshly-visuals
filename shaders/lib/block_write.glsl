#include "/lib/block_grid.glsl"
attribute vec4 at_midBlock;
uniform vec3 cameraPosition;
void recordBlock(int id,vec3 p){
 int kind=id-11000;
 if(id==10003)kind=1;
 if(id==11305)kind=13;
 if(id==11113)kind=5;
 if(kind>100 && kind<=112)kind-=100;
 if(kind<1 || kind>13)return;
 ivec3 cell=ivec3(floor(p+fract(cameraPosition)+at_midBlock.xyz/64.))+32;
 if(insideGrid(cell))atomicMax(seeds[cellIndex(cell)],uint(kind));
}
