#version 330 compatibility
#extension GL_ARB_texture_gather : enable
#extension GL_ARB_shader_storage_buffer_object : enable
#define OVERWORLD
#include "/lib/common.glsl"
#include "/lib/warp.glsl"
#include "/lib/shadow_grid.glsl"
uniform sampler2D shadowtex0;
uniform mat4 shadowModelView,shadowProjection;
#define SHAFTS 1.0 // [0.1 0.25 0.5 0.75 1.0]
float airLight(vec3 p){
 float len=min(80.,length(p));
 vec3 stepPos=normalize(p)*len/10.;
 vec3 point=gbufferModelViewInverse[3].xyz+stepPos*fract(52.982*fract(dot(gl_FragCoord.xy,vec2(.06711,.005837))));
 // Step in shadow space; warp still runs per sample.
 vec3 start=(shadowProjection*shadowModelView*vec4(point,1.)).xyz;
 vec3 stride=(shadowProjection*shadowModelView*vec4(stepPos,0.)).xyz;
 float amount=0.;
 for(int i=0;i<10;i++){
  vec3 q=warp(start+float(i)*stride)*.5+.5;
  amount+=step(q.z,texture(shadowtex0,q.xy).x);

 }
 return amount*.1*(1.-exp(-len*.045));
}
/* RENDERTARGETS: 0,2 */
/*
const int colortex0Format = RGBA16F;
const int colortex3Format = RGBA16F;
*/
// Every pixel writes reflection, including zero on land.
const bool colortex2Clear = false;
const bool colortex1Clear = true;
const vec4 colortex1ClearColor = vec4(0.0, 0.0, 0.0, 0.0);
uniform sampler2D colortex0,colortex1,colortex3,depthtex0,depthtex1;
uniform mat4 gbufferProjectionInverse,gbufferProjection,gbufferModelView;
in vec2 texcoord;
#include "/lib/water_glints.glsl"
#define VV_CAVE_AIR
#include "/lib/caves.glsl"
#define WATER_CLARITY 1.0 // [0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
#define WATER_REFLECTION 1.0 // [0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
vec3 position(vec2 uv,float z){
 vec4 p=gbufferProjectionInverse*vec4(vec3(uv,z)*2.-1.,1.);
 return p.xyz/p.w;
}
#include "/lib/water.glsl"
const bool colortex0MipmapEnabled = true;
vec2 projectUV(vec3 q){
 vec4 h=gbufferProjection*vec4(q,1.);
 return h.xy/h.w*.5+.5;
}
// Bracket the first crossing of the opaque depth buffer. Filter in the
// reflected image so fine tree detail softens without blurring the bank.
vec3 reflectScene(vec3 p,vec3 r,vec3 bg){
 vec3 v=mat3(gbufferModelView)*r;
 float t=.12,prev=0.;
 for(int i=0;i<32;i++){
  vec3 q=p+v*t;
  vec2 u=projectUV(q);
  if(q.z>=-.05||any(greaterThan(abs(u-.5),vec2(.5))))break;
  float dz=position(u,textureLod(depthtex1,u,0.).r).z-q.z;
  if(dz>0. && dz<.35+t*.22){
   for(int j=0;j<4;j++){
    float mid=.5*(prev+t);
    vec3 test=p+mid*v;
    vec2 sampleUV=projectUV(test);
    if(position(sampleUV,textureLod(depthtex1,sampleUV,0.).r).z>test.z)t=mid;
    else prev=mid;
   }
   u=projectUV(p+t*v);
   float edge=max(abs(u.x-.5),abs(u.y-.5));
   float width=REFLECTION_BLUR*(.0028+.009*smoothstep(.0,19.,t));
   float lod=max(0.,log2(max(.00001,width)*float(textureSize(colortex0,0).y)));
   vec3 blurred=textureLod(colortex0,u,lod).rgb*.44;
   vec2 stepY=vec2(0.,width);
   blurred+=.28*(textureLod(colortex0,u+stepY,lod).rgb+textureLod(colortex0,u-stepY,lod).rgb);
   return mix(blurred,bg,smoothstep(.39,.5,edge));
  }
  prev=t;
  t=t*1.16+.11;
 }
 return bg;
}
void main(){
 vec2 uv=texcoord;
 vec3 c=textureLod(colortex0,uv,0.).rgb;
 vec4 reflection=vec4(0.);
 vec4 mask=texture(colortex1,uv);
 vec3 vp=position(uv,texture(depthtex0,uv).r);
 vec3 p=world(vp),d=normalize(p);
 if(mask.r>.5){
  // Particle depth can be nearer than the surface. Keep refraction and
  // reflection anchored to the water even when fog crosses the view ray.
  vec4 surface=texture(colortex3,uv);
  vp*=surface.a/max(-vp.z,.00001);
  p=world(vp);
  vec2 x=(p+cameraPosition+gbufferModelViewInverse[3].xyz).xz;
  // Sample one refraction vector per 1/16 block, fixed to the surface.
  if(isEyeInWater==0)x=(floor(x*16.)+.5)/16.;
  float t=frameTimeCounter;
  vec2 swell=vec2(noise(x*vec2(.66,1.94)+t*vec2(.22,-.19)),noise(x*vec2(1.43,.57)+t*vec2(-.18,.24)))-.5;
  vec2 ripple=vec2(noise(x*vec2(3.,7.)+vec2(.6,-.4)*t),noise(x*vec2(8.,4.)-vec2(.75,.35)*t))-.5;
  float detail=clamp((mask.a-.695)*3.6,-.45,1.);
  float fine=1.-smoothstep(4.,24.,length(p));
  vec2 slope=swell*.021+ripple*(.004+.011*fine+rainStrength*.026);
  // Short, wind-aligned crests on the air side only.
  bool above=isEyeInWater==0;
  if(above){
   // Wind-aligned riffles, sampled on the same grid as refraction.
   ripple=mix(ripple,vec2(noise(x*vec2(8.,3.)+t*vec2(.66,.32)),noise(x*vec2(6.,11.)-t*vec2(.4,.51)))-.5,.48);
   slope+=ripple*.142*fine+swell*.028+vec2(.036,-.055)*detail*fine;
  }
  vec3 n=normalize(vec3(slope.x*RIPPLE,1.,slope.y*RIPPLE));
  float deep=max(0.,length(position(uv,texture(depthtex1,uv).r))-length(p));
  vec2 offset=(swell+ripple*.4)*.006*RIPPLE*min(1.,deep);
  if(above){
   vec2 res=vec2(textureSize(colortex0,0));
   offset+=ripple*.017*RIPPLE*fine*min(1.,deep);
   offset=round(offset*res)/res;
  }
  if(texture(colortex1,uv+offset).r>.5)c=textureLod(colortex0,uv+offset,0.).rgb;
  float clarity=WATER_CLARITY;
  if(isEyeInWater==0)clarity*=depthClarity(deep*max(0.,-d.y));
  vec3 trans=exp(-deep/clarity*vec3(.39,.19,.12));
  if(above)trans=exp(-deep/clarity*vec3(.205,.133,.105));
  float l=mask.g*waterLight();
  vec3 biomeTint=surface.rgb;
  vec3 lake=mix(waterHue(biomeTint),mix(vec3(.147,.49,.489),biomeTint*.72,BIOME_WATER),exp(-deep*.32))*l;
  if(above){
   vec3 blue=mix(vec3(.17,.265,.36),vec3(.39,.52,.67),exp(-deep*.34));
   lake=mix(lake,blue*l,.59);
   // Let the bed show through in shallow pools.
   float shallow=1.-smoothstep(.75,2.4,deep*abs(d.y));
   trans=mix(trans,sqrt(trans),shallow*.75);
  }
  // Keep caustics on the submerged terrain, off the water surface.
  c=mix(lake,c,trans);
  vec3 r=reflect(d,n);
  vec3 reflectedSky=min(sky(r),vec3(.95,.86,.72));
  vec3 refl=reflectScene(vp,r,reflectedSky);
  refl=mix(refl,reflectedSky*vec3(.69,.75,.87),.30);
  float fresnel=.16+.619*pow(1.-abs(dot(n,d)),2.62);
  if(above){
   float crest=dot(ripple,vec2(.65,.35));
   fresnel=.255+.57*pow(1.-abs(dot(n,d)),2.35)+crest*fine*.32*RIPPLE;
   refl=mix(refl,reflectedSky*vec3(.76,.84,.97),.17);
  }
  float weight=sat(fresnel*WATER_REFLECTION)*mask.b;
  reflection=vec4(refl*mask.g*weight,weight);
  c*=1.-weight;
  vec3 L=normalize(world(shadowLightPosition));
  vec3 glintNormal=normalize(n+vec3(ripple.x,0.,ripple.y)*.048*RIPPLE);
  float spec=pow(max(0.,dot(reflect(d,glintNormal),L)),1960.);
  float sunVis=1.;
  #ifdef DYNAMIC_SHADOWS
  vec3 sq=warp((shadowProjection*shadowModelView*vec4(shadowReceiver(p+gbufferModelViewInverse[3].xyz,vec3(0,1,0)),1.)).xyz)*.5+.5;
  #ifdef PIXEL_SHADOWS
  if(all(lessThan(abs(sq-.5),vec3(.498))))sunVis=pixelCoverage(shadowtex0,sq,.00017);
  #else
  sunVis=step(sq.z-.00017,texture(shadowtex0,sq.xy).x);
  #endif
  #endif
  c+=(lunarSource(L)?moonTint*(1.4*moonPower()):vec3(2.,1.49,.79)*smoothstep(.0,.12,L.y))*spec*mask.g*sunVis*(1.-rainStrength);
  if(above && mask.b>.5){
   float grazing=1.-smoothstep(.06,.52,abs(d.y));
   float crestLight=dot(ripple,vec2(.55,.45));
   // Sky fill at shallow viewing angles. Keep the biome hue in deeper water.
   c=mix(c,vec3(dot(c,vec3(.21,.72,.07))),.36);
   c+=vec3(.174,.167,.174)*grazing*l;
   float bed=1.-smoothstep(.85,3.,deep*abs(d.y));
   c*=1.-.26*bed*(1.-grazing);
   c+=vec3(.085,.108,.124)*detail*fine*l*RIPPLE;
   float sunlit=day()*sunVis*(1.-rainStrength)*fine*l;
   c+=waterGlints(x,t,detail)*sunlit*(.15+.22*grazing+.36*bed);
   c+=vec3(.76,.87,1.)*crestLight*fine*RIPPLE*.23*l;
   c+=vec3(.08,.095,.12)*l*(1.-abs(d.y))*(1.-weight);
  }
  if(isEyeInWater==1)c=mix(c,mix(vec3(.09,.49,.59),biomeTint,BIOME_WATER)*waterLight(),.52);
  // Preserve the linear contribution of haze when resolving reflections.
  vec3 fog=fogged(vec3(0.),p,mask.g);
  vec3 transmission=fogged(vec3(1.),p,mask.g)-fog;
  reflection*=vec4(transmission,transmission.g);
  if(isEyeInWater==1)reflection*=.48;
  c=c*transmission+fog;
 }else if(isEyeInWater==1 && texture(depthtex0,uv).r>=1.){
  // Open pixels beyond the last water mesh must match distant submerged terrain.
  c=submergedFog();
 }else if(mask.g>.6){
  vec2 stepUV=1.15/vec2(textureSize(colortex1,0));
  float rim=texture(colortex1,uv+vec2(0.,stepUV.y)).g*texture(colortex1,uv-vec2(0.,stepUV.y)).g
           *texture(colortex1,uv+vec2(stepUV.x,0.)).g*texture(colortex1,uv-vec2(stepUV.x,0.)).g;
  c+=vec3(.067,.065,.063)*(1.-rim)*smoothstep(.68,1.,mask.g)*day()*(1.-rainStrength);
 }
 #ifdef DYNAMIC_SHADOWS
 float mu=max(0.,dot(d,sun()));
 float facing=pow(mu,5.);
 if(SHAFTS>0. && sun().y>.02 && length(p)>1. && isEyeInWater<2 && texture(depthtex0,uv).r<1.){
  float air=airLight(p)*SHAFTS*(1.-rainStrength)*smoothstep(.02,.155,sun().y);
  if(isEyeInWater==1)c+=air*vec3(.025,.205,.157)*(.55+facing);
  else{
   float phase=.043*facing+.217*pow(mu,22.);
   vec3 tint=mix(vec3(.68,.803,1.),vec3(1.,.576,.182),pow(dusk(),.25));
   c+=air*(vec3(.014,.017,.023)+tint*phase)*(1.-smoothstep(.87,1.,length(p)/far));
  }
 }
 #endif
 if(CAVE_DUST>0. && vvCaveFactor()>.001 && mask.r<.5 && texture(depthtex0,uv).r<1.){
  float motes=vvDust(d,length(p));
  c+=vec3(.48,.45,.41)*motes*CAVE_DUST*vvCaveFactor();
 }
 gl_FragData[0]=vec4(c,1);
 gl_FragData[1]=reflection;
}
