#define END_PHASE 0 // [0 1 2]
#define END_INTERVAL 22 // [12 16 18 20 22 24 26 30 40 60]
#define END_DURATION 9 // [3 4 5 6 7 8 9 10 11]
#define END_INTENSITY 0.9 // [0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
#define END_SIZE 0.6 // [0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
float endPulse(){
 #if END_PHASE == 1
 return END_INTENSITY;
 #elif END_PHASE == 2
 return 0.;
 #else
 float t=mod(frameTimeCounter,float(END_INTERVAL))/float(END_DURATION);
 return END_INTENSITY*smoothstep(0.,.065,t)*(1.-smoothstep(.26,1.,t));
 #endif
}
vec3 endDirection(){
 float az=.42;
 #if END_PHASE == 0
 // Change the light direction only between flashes.
 az+=floor(frameTimeCounter/float(END_INTERVAL))*2.399963;
 #endif
 return vec3(.8660254*cos(az),.5,.8660254*sin(az));
}
