#include "/lib/drop_buffer.glsl"
#include "/lib/block_grid.glsl"
layout(local_size_x=1) in;
const ivec3 workGroups=ivec3(1,1,1);
uniform vec3 cameraPosition,previousCameraPosition;
void main(){
 for(int row=0;row<64;row++)activeRows[row]=0u;
 #ifdef DROP_LIGHTS
 uint total=0u;
 float weights[32];
 for(int k=0;k<32;k++)weights[k]=0.;
 for(int i=0;i<128;i++){
  uint v=samplesVV[i];
  samplesVV[i]=0u;
  if(v==0u)continue;
  vec3 p=(vec3((uvec3(v)>>uvec3(16,8,0))&255u)-128.)*.25+(previousCameraPosition-cameraPosition);
  float kind=float(v>>24);
  uint j=0u;
  for(;j<total;j++){
   if(dropsVV[j].w==kind && distance(dropsVV[j].xyz,p)<.85)break;
  }
  if(j==total){
   if(total==32u)continue;
   dropsVV[j]=vec4(p,kind);
   weights[j]=1.;
   total++;
  }else{
   weights[j]+=1.;
   dropsVV[j].xyz=mix(dropsVV[j].xyz,p,1./weights[j]);
  }
 }
 countVV=total;
 #endif
}
