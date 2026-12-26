#define CAVE_DUST 0.2 // [0.0 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
// Six-block radius and one cell of camera movement fit inside 16 cells.
layout(std430,binding=2) buffer DustCenters { vec2 centersVV[12288]; };
int dustIndex(ivec3 cell,int axis){
 ivec3 tile=cell & ivec3(15);
 return tile.x+16*tile.y+256*tile.z+4096*axis;
}
