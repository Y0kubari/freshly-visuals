#include "/lib/block_grid.glsl"
#define BLOCK_COLOR_STRENGTH 0.3 // [0.0 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
vec3 placedTint(vec3 p,float level,vec3 warm){
 vec3 pos=p+fract(cameraPosition)+31.5;
 float edge=max(max(abs(p.x),abs(p.y)),abs(p.z));
 if(edge>=30.)return warm;
 ivec3 cell=ivec3(floor(pos));
 vec3 f=fract(pos);
 vec4 tint=vec4(0.);
 for(int i=0;i<8;i++){
  ivec3 off=ivec3(i,i>>1,i>>2)&1;
  vec3 w=mix(1.-f,f,vec3(off));
  vec4 c=unpackUnorm4x8(fieldB[cellIndex(cell+off)]);
  tint+=vec4(c.rgb*c.a,c.a)*(w.x*w.y*w.z);
 }
 if(tint.a<.001)return warm;
 const vec3 luma=vec3(.2126,.7152,.0722);
 vec3 hue=tint.rgb*(dot(warm,luma)/max(.001,dot(tint.rgb,luma)));
 float influence=smoothstep(.0,.65,tint.a/max(level,.1))*(1.-smoothstep(24.,30.,edge));
 return mix(warm,hue,BLOCK_COLOR_STRENGTH*influence);
}
