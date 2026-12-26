#define RIPPLE 0.75 // [0.1 0.25 0.5 0.75 1.0]
float hash(vec2 p){
 vec3 q=fract(p.xyx*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);
}
float noise(vec2 p){
 vec2 i=floor(p),f=fract(p); f=f*f*(3.-2.*f);
 return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+1.),f.x),f.y);
}
// Both passes use the same world-space cell, colour and animation clock.
vec3 waterGlints(vec2 x,float t,float detail){
   float grain=hash(floor(x*16.));
   float ridge=noise(x*vec2(5.,9.)+vec2(.38,-.47)*t);
   float strand=smoothstep(.55,.88,ridge+.14*detail);
   float glints=strand*smoothstep(.41,.9,grain)+.62*smoothstep(.6,.99,detail)*strand;
   return vec3(1.,.965,.55)*glints*RIPPLE;
}
