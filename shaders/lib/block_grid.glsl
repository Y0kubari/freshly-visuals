// Block-aligned volume. Geometry writes seeds, compute propagates the tint.
layout(std430,binding=1) buffer BlockColors {
 uint seeds[262144];
 uint fieldA[262144];
 uint fieldB[262144];
 uint activeRows[64];
};
int cellIndex(ivec3 q){return q.x+64*(q.y+64*q.z);}
bool insideGrid(ivec3 q){return all(greaterThanEqual(q,ivec3(0))) && all(lessThan(q,ivec3(64)));}
