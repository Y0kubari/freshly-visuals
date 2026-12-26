#define END_SKY 0.7 // [0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
#define END_FOG 0.5 // [0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
#define END_AMBIENT 0.5 // [0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
#define END_BEAM 0.7 // [0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
#define END_HALO 0.6 // [0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
#include "/lib/end_shadow.glsl"
vec3 endSky(vec3 ray,float pulse){
 float a=max(0.,dot(ray,endDirection()));
 float cone=mix(38.,5.,END_SIZE);
 float core=pow(a,cone);
 float halo=pow(a,cone*.18);
 vec3 violet=vec3(.077,.046,.09)+vec3(.36,.148,.39)*halo*END_HALO;
 violet+=vec3(.54,.233,.59)*core;
 return vec3(.002,.001,.004)+violet*(END_SKY/.7)*pulse;
}
