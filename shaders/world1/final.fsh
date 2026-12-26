#version 330 compatibility
uniform sampler2D colortex0;
const bool colortex0MipmapEnabled = true;
uniform float viewWidth,viewHeight;
in vec2 texcoord;
#define EXPOSURE 0.9 // [0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
#define SHARPNESS 0.2 // [0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
#define SATURATION 1.0 // [0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
#define BLOOM 0.25 // [0.1 0.25 0.5 0.75 1.0]
#define CONTRAST 0.5 // [0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
#define GAMMA 0.5 // [0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
#define TEMPERATURE 0.5 // [0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
#define TINT 0.5 // [0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
#define HIGHLIGHTS 0.5 // [0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
#define SHADOW_LIFT 0.5 // [0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
#define VIBRANCE 0.5 // [0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
void main(){
 vec3 c=textureLod(colortex0,texcoord,0.).rgb;
 vec2 pixel=1./vec2(viewWidth,viewHeight);
 #define VV_EDGE_AA 0.4 // [0.0 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
 vec3 e=textureLod(colortex0,texcoord+vec2(pixel.x,0.),0.).rgb;
 vec3 w=textureLod(colortex0,texcoord-vec2(pixel.x,0.),0.).rgb;
 vec3 n=textureLod(colortex0,texcoord+vec2(0.,pixel.y),0.).rgb;
 vec3 s=textureLod(colortex0,texcoord-vec2(0.,pixel.y),0.).rgb;
 vec3 mean=.25*(e+w+n+s);
 const vec3 lum=vec3(.2126,.7152,.0722);
 vec2 grad=vec2(dot(e-w,lum),dot(n-s,lum));
 float aaWeight=VV_EDGE_AA*smoothstep(.08,.30,length(grad));
 if(aaWeight>.001){
  vec2 dir=normalize(vec2(-grad.y,grad.x))*pixel*.8;
  vec3 along=.5*(textureLod(colortex0,texcoord+dir,0.).rgb+textureLod(colortex0,texcoord-dir,0.).rgb);
  c=mix(c,along,aaWeight);
 }
 c=max(vec3(0),c+clamp((c-mean)*SHARPNESS,vec3(-.022),vec3(.022))*(1.-aaWeight));
 c*=EXPOSURE;
 vec3 glow=vec3(0);
 for(int i=0;i<16;i++){
  float a=float(i)*2.39996;
  vec2 delta=vec2(cos(a),sin(a))*(1.+float(i)*1.3)/vec2(viewWidth,viewHeight);
  vec3 v=textureLod(colortex0,texcoord+delta,0.).rgb;
  glow+=max(v-.88,vec3(0));
 }
 float level=max(0.,log2(viewHeight*.055));
 vec3 radiance=textureLod(colortex0,texcoord,level).rgb;
 vec3 wide=max(radiance-vec3(.667,.687,.723),vec3(0.));
 // Soft falloff around crystals and end rods, without blurring the terrain.
 vec3 nearGlow=max(textureLod(colortex0,texcoord,max(0.,level-2.)).rgb-.76,vec3(0.));
 c+=(glow*.049+nearGlow*.48+wide*vec3(.27,.21,.17))*BLOOM;
 // Midpoints leave the original palette intact.
 c*=exp2(vec3(.39,-.05,-.39)*(TEMPERATURE-.5)+vec3(.17,-.28,.17)*(TINT-.5));
 float luma=dot(c,vec3(.2126,.7152,.0722));
 float range=max(c.r,max(c.g,c.b))-min(c.r,min(c.g,c.b));
 float vibrance=1.+(VIBRANCE-.5)*(1.-smoothstep(.0,.68,range));
 c=mix(vec3(luma),c,SATURATION*vibrance);
 c+=vec3(.22*(SHADOW_LIFT-.5)*(1.-smoothstep(.0,.52,luma)));
 c*=1.+.65*(HIGHLIGHTS-.5)*smoothstep(.48,1.,luma);
 c=(c-.42)*exp2(CONTRAST-.5)+.42;
 c=pow(max(c,vec3(0.)),vec3(exp2(.5-GAMMA)));
 vec3 over=max(c-.84,vec3(0));
 c=min(c,vec3(.84))+.16*(1.-exp(-over*6.25));
 // Gentle edge falloff, strongest in the corners.
 vec2 edge=texcoord*2.-1.;
 c*=1.-.19*smoothstep(.57,1.9,dot(edge,edge));
 gl_FragColor=vec4(c,1);
}
