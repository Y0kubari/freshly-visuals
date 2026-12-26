#define DYNAMIC_SHADOWS
//#define PIXEL_SHADOWS
#define SHADOW_PIXELS 16 // [8 16 32]
// Snap only along the receiving surface. Keep the depth bias independent of grid size.
vec3 shadowReceiver(vec3 p,vec3 n){
 #ifdef PIXEL_SHADOWS
 float grid=float(SHADOW_PIXELS);
 vec3 delta=(.5-fract((p+fract(cameraPosition))*grid))/grid;
 return p+delta-n*dot(n,delta);
 #else
 return p;
 #endif
}

#ifdef PIXEL_SHADOWS
float pixelCoverage(sampler2D depthMap,vec3 q,float bias,vec2 depthSlope){
 int resolution=textureSize(depthMap,0).x;
 // Interpolate depth comparisons, never raw depths. The receiver stays
 // on its world-space pixel while the sun moves across shadow texels.
 vec2 texel=q.xy*float(resolution)-.5;
 ivec2 base=ivec2(floor(texel));
 vec2 f=fract(texel);
 // Separable cubic B-spline. No random offsets or frame-dependent jitter.
 vec2 a=1.-f;
 vec2 w0=a*a*a/6.,w3=f*f*f/6.;
 vec2 w1=(4.-6.*f*f+3.*f*f*f)/6.;
 vec2 w2=1.-w0-w1-w3;
 vec4 wx=vec4(w0.x,w1.x,w2.x,w3.x),wy=vec4(w0.y,w1.y,w2.y,w3.y);
 float coverage=0.;
 // Four 2x2 gathers preserve all 16 comparisons and the cubic kernel.
 // Gather order is upper left, upper right, lower right, lower left.
 #ifdef GL_ARB_texture_gather
 // Callers reject the outer .002 UV margin (at least two texels at 1024).
 {
  for(int y=0;y<4;y+=2)for(int x=0;x<4;x+=2){
   vec2 center=vec2(base+ivec2(x,y));
   vec4 dz=textureGather(depthMap,center/float(resolution))-q.z;
   vec2 delta=center-texel;
   dz-=min(vec4(0.),dot(depthSlope,delta)-vec4(depthSlope.x,0.,depthSlope.y,depthSlope.x+depthSlope.y));
   vec4 weights=vec4(wx[x],wx[x+1],wx[x+1],wx[x])*vec2(wy[y+1],wy[y]).xxyy;
   coverage+=dot(weights,smoothstep(-.00006,.00006,dz+bias));
  }
  return coverage;
 }
 #else
 for(int y=0;y<4;y++)for(int x=0;x<4;x++){
  ivec2 tap=clamp(base+ivec2(x,y)-1,ivec2(0),ivec2(resolution-1));
  float dz=texelFetch(depthMap,tap,0).r-q.z;
  dz-=min(0.,dot(depthSlope,vec2(tap)-texel));
  coverage+=wx[x]*wy[y]*smoothstep(-.00006,.00006,dz+bias);
 }
 return coverage;
 #endif
}
float pixelCoverage(sampler2D depthMap,vec3 q,float bias){
 return pixelCoverage(depthMap,q,bias,vec2(0.));
}
#endif
