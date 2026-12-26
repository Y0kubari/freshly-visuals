#include "/lib/end_flash.glsl"
#ifdef END_PASS
vec3 endBasis(vec3 p){
 vec3 endLightDir=endDirection();
 vec3 side=normalize(cross(vec3(0.,1.,0.),endLightDir));
 vec3 up=cross(endLightDir,side);
 return vec3(dot(side,p),dot(up,p),dot(endLightDir,p));
}
vec3 endProjection(vec3 p,float radius){
 return endBasis(p+fract(cameraPosition))/vec3(radius,radius,-256.);
}
vec2 endDepthSlope(vec3 sp,vec3 n,float radius){
 vec3 plane=endBasis(n);
 vec2 slope=plane.xy*(.38*radius/256.)/max(plane.z,.1);
 float r=length(sp.xy);
 slope+=sp.xy*(.83/.17)*dot(sp.xy,slope)/max(r,.00001);
 return slope*(.17+.83*r);
}
#endif
