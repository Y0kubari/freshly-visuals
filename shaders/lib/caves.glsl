// Sky light remains high outside even at night. Fade gradually at cave mouths.
float vvCaveFactor(){
 if(isEyeInWater!=0)return 0.;
 return (1.-smoothstep(8.,128.,float(eyeBrightnessSmooth.y)))
       *(1.-smoothstep(54.,76.,cameraPosition.y));
}
#ifdef VV_CAVE_AIR
#include "/lib/dust_grid.glsl"

float vvDust(vec3 ray,float limit){
 // Intersect fixed planes on each axis. Stop at the nearest visible surface.
 vec3 origin=cameraPosition+gbufferModelViewInverse[3].xyz;
 float dust=0.;
 for(int i=0;i<3;i++){
  if(abs(ray.z)>.15){
   float plane=floor(origin.z)+(ray.z>0.?1.:0.);
   for(int j=0;j<4;j++,plane+=sign(ray.z)){
    float t=(plane-origin.z)/ray.z;
    if(t>=min(limit,6.))break;
    vec2 uv=origin.xy+ray.xy*t;
    if(t<=.35)continue;
    vec2 center=centersVV[dustIndex(ivec3(floor(uv),plane),i)];
    float size=.005+.002*t;
    float mote=1.-smoothstep(.2*size,size,length(fract(uv)-center));
    dust+=mote*smoothstep(.35,1.3,t)*(1.-smoothstep(3.,6.,t))
          *smoothstep(0.,.24,limit-t)*smoothstep(.15,.55,abs(ray.z));
   }
  }
  origin=origin.yzx;
  ray=ray.yzx;
 }
 return dust;
}
#else
#define CAVE_BRIGHTNESS 0.4 // [0.0 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
#define CAVE_DARKNESS 0.2 // [0.0 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
#endif
