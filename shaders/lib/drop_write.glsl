#extension GL_ARB_shader_storage_buffer_object : enable
#include "/lib/drop_buffer.glsl"
#ifdef DROP_LIGHTS
uniform int entityId;
uniform int currentRenderedItemId;
void recordDrop(vec3 p){
 int kind=currentRenderedItemId-11000;
 if(kind>100 && kind<400)kind%=100;
 if(entityId!=12001 || kind<1 || kind>12 || dot(p,p)>900.)return;
 // One packed atomic write per vertex. Merge adjacent vertices next frame.
 uvec3 q=uvec3(round(p*4.)+128.);
 uint v=(uint(kind)<<24)|(q.x<<16)|(q.y<<8)|q.z;
 uint slot=(q.x*73u+q.y*43u+q.z*17u+uint(kind)*31u)&127u;
 atomicMax(samplesVV[slot],v);
}
#endif
