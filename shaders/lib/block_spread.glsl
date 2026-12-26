#include "/lib/block_grid.glsl"
layout(local_size_x=8,local_size_y=8,local_size_z=4) in;
const ivec3 workGroups=ivec3(8,8,16);
#if PASS == 1
#include "/lib/palette.glsl"
uniform vec3 cameraPosition,previousCameraPosition;
#else
#if PASS % 2 == 0
#define INPUT_FIELD fieldA
#else
#define INPUT_FIELD fieldB
#endif
void gatherCell(ivec3 q,inout vec3 sum,inout float weight,inout float strongest){
 if(!insideGrid(q))return;
 vec4 v=unpackUnorm4x8(INPUT_FIELD[cellIndex(q)]);
 float w=max(0.,v.a-1./15.);
 strongest=max(strongest,w);
 w*=w;
 sum+=v.rgb*w;
 weight+=w;
}
#endif
void main(){
 ivec3 q=ivec3(gl_GlobalInvocationID);
 int i=cellIndex(q);
 #if PASS == 1
 fieldB[i]=0u;
 int kind=int(seeds[i]);
 seeds[i]=0u;
 ivec3 dst=q+ivec3(floor(previousCameraPosition)-floor(cameraPosition));
 // Clear uncovered slices when the camera crosses a block boundary.
 ivec3 src=q+ivec3(floor(cameraPosition)-floor(previousCameraPosition));
 if(!insideGrid(src))fieldA[i]=0u;
 if(!insideGrid(dst))return;
 if(kind==0){
  fieldA[cellIndex(dst)]=0u;
  return;
 }
 // Seven propagation steps reach at most seven cells along any axis.
 // Mark 8-cube tiles in the camera-relative destination grid.
 ivec3 lo=max(dst-7,ivec3(0))/8,hi=min(dst+7,ivec3(63))/8;
 uint bits=((2u<<hi.x)-1u)^((1u<<lo.x)-1u);
 for(int z=lo.z;z<=hi.z;z++)for(int y=lo.y;y<=hi.y;y++)
  atomicOr(activeRows[z*8+y],bits);
 vec4 c=sourceLight(kind==13?5:kind);
 if(kind==13)c.w=3.;
 fieldA[cellIndex(dst)]=packUnorm4x8(c/vec4(2.4,2.4,2.4,15.));
 #else
 if((activeRows[(q.z/8)*8+q.y/8]&(1u<<(q.x/8)))==0u)return;
 uint result=INPUT_FIELD[i];
 {
  vec3 sum=vec3(0.);
  float weight=0.,level=0.;
  gatherCell(q+ivec3(1,0,0),sum,weight,level);
  gatherCell(q-ivec3(1,0,0),sum,weight,level);
  gatherCell(q+ivec3(0,1,0),sum,weight,level);
  gatherCell(q-ivec3(0,1,0),sum,weight,level);
  gatherCell(q+ivec3(0,0,1),sum,weight,level);
  gatherCell(q-ivec3(0,0,1),sum,weight,level);
  if(weight>0.){
   // Diffuse the hue across overlapping pools while keeping source colors distinct.
   vec4 prev=unpackUnorm4x8(result);
   float blend=result==0u?1.:.65*smoothstep(-.21,0.,level-prev.a);
   result=packUnorm4x8(vec4(mix(prev.rgb,sum/weight,blend),max(prev.a,level)));
  }
 }
 #if PASS % 2 == 0
 fieldB[i]=result;
 #else
 fieldA[i]=result;
 #endif
 #endif
}
