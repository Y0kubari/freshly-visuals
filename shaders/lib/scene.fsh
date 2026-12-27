#extension GL_ARB_texture_gather : enable
#extension GL_ARB_shader_storage_buffer_object : enable
#extension GL_ARB_shading_language_packing : enable
#if defined(SKY) || defined(CELESTIAL) || defined(CLOUD) || defined(BASIC)
#define VV_UNLIT
#else
#include "/lib/drop_buffer.glsl"
#endif
#include "/lib/axiom.glsl"
#if defined(TRANSLUCENT_HAND) && !defined(AXIOM_COMPAT)
#undef TRANSLUCENT_HAND
#endif
#if defined(PARTICLE) && !defined(NETHER_PASS)
// A translucent fog quad must not clear the water mask under it.
/* DRAWBUFFERS:0 */
#elif defined(WATER) || defined(TRANSLUCENT_HAND)
/* DRAWBUFFERS:013 */
#else
/* DRAWBUFFERS:01 */
#endif
#include "/lib/common.glsl"
#if defined(OVERWORLD) && defined(TERRAIN)
#include "/lib/water_glints.glsl"
#endif
#if defined(OTHER_DIMENSION) && !defined(NETHER_PASS)
#define END_PASS
#include "/lib/end.glsl"
#endif
#ifdef NETHER_PASS
#include "/lib/nether.glsl"
#endif
uniform sampler2D gtexture;
#if defined(AXIOM_COMPAT) && (defined(WATER) || defined(TRANSLUCENT_HAND) || (defined(CLOUD) && defined(OVERWORLD)))
uniform sampler2D depthtex1;
#define VV_PREVIEW_DEPTH
#endif
uniform int renderStage;
#ifndef VV_UNLIT
#include "/lib/warp.glsl"
#include "/lib/shadow_grid.glsl"
uniform sampler2D shadowtex0;
#if defined(TERRAIN) || defined(ENTITY) || defined(HAND) || defined(BLOCK)
#include "/lib/glowing.glsl"
#endif
uniform mat4 shadowModelView,shadowProjection;
uniform float alphaTestRef;
uniform int heldBlockLightValue,heldBlockLightValue2;
uniform int heldItemId,heldItemId2;
#define DYNAMIC_LIGHTS
#define LIGHT_COLOR_STRENGTH 0.3 // [0.0 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
#define HAND_POWER 0.8 // [0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
#define HAND_RANGE 0.8 // [0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
#define DROP_POWER 0.8 // [0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
#define DROP_RANGE 0.8 // [0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
#include "/lib/palette.glsl"
#include "/lib/block_tint.glsl"
vec3 carriedLight(int level,int id,vec3 pos,vec3 norm,float side){
 if(level<=0 && id>=11001 && id<=11012)level=int(sourceLight(id-11000).w);
 if(level<=0)return vec3(0.);
 if(isEyeInWater==1 && id==11001)return vec3(0.);
 vec3 delta=world(vec3(side*.34,-.32,-.45))-pos;
 float dist=length(delta);
 float intensity=max(0.,(float(level)-dist/HAND_RANGE)/15.);
 float incidence=.48+.52*max(0.,dot(norm,delta/max(dist,.001)));
 vec3 hue=sourceLight(id-11000).rgb;
 return hue*HAND_POWER*intensity*intensity*incidence;
}
uniform vec4 entityColor;
#endif
in vec2 uv,lm;
in vec4 tint;
in vec3 normal,viewPos;
flat in int material;
#ifndef VV_UNLIT
const int shadowMapResolution = 2048; // [1024 2048 4096]
const float shadowDistance = 112.0; // [64.0 96.0 112.0 144.0 192.0]
#define PREVIEW_LIGHT 0.9 // [0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
#include "/lib/illumination.glsl"
#ifdef OVERWORLD
#include "/lib/caves.glsl"
#endif
float visibility(vec3 p,vec3 n){
 p=shadowReceiver(p,n);
 if(dot(p,p)>=shadowDistance*shadowDistance)return 1.;
 #ifdef END_PASS
 vec3 sp=endProjection(p+n*(.036+length(p)*.0011),shadowDistance);
 #else
 vec3 sp=(shadowProjection*shadowModelView*vec4(p+n*(.025+length(p)*.00065),1)).xyz;
 #endif
 vec3 q=warp(sp)*.5+.5;
 if(any(greaterThan(abs(q-.5),vec3(.498))))return 1.;
 #ifdef PIXEL_SHADOWS
 vec2 depthSlope=vec2(0.);
 #ifdef END_PASS
 depthSlope=endDepthSlope(sp,n,shadowDistance)/float(textureSize(shadowtex0,0).x);
 #elif defined(OVERWORLD) && defined(TERRAIN)
 vec3 s=sun();
 if(n.y>.999 && material!=10002 && s.x>0. && s.y>0. && s.y<.65){
  // At sunrise adjacent shadow texels can hit the same ground at very
  // different depths. Transform its plane slope through the inverse warp.
  vec3 plane=mat3(shadowModelView)*n;
  vec2 slope=-plane.xy/max(plane.z,.025)*(.38*shadowProjection[2][2])
             /vec2(shadowProjection[0][0],shadowProjection[1][1]);
  float r=length(sp.xy);
  slope+=sp.xy*(.83/.17)*dot(sp.xy,slope)/max(r,.00001);
  depthSlope=slope*(.17+.83*r)*(1.-smoothstep(.42,.65,s.y))/float(textureSize(shadowtex0,0).x);
 }
 #endif
 float coverage=pixelCoverage(shadowtex0,q,.00012,depthSlope);
 #else
 float sum=0.;
 #ifdef END_PASS
 vec2 slope=endDepthSlope(sp,n,shadowDistance);
 #endif
 for(int i=0;i<12;i++){
  float a=float(i)*2.39996;
  vec2 off=vec2(cos(a),sin(a))*sqrt(float(i)+.5)*.49/float(shadowMapResolution);
  float compareZ=q.z-.00012;
  #ifdef END_PASS
  vec2 res=vec2(textureSize(shadowtex0,0));
  vec2 tap=(floor((q.xy+off)*res)+.5)/res;
  compareZ+=min(0.,dot(slope,tap-q.xy));
  #endif
  sum+=step(compareZ,texture(shadowtex0,q.xy+off).r);
 }
 float coverage=sum/12.;
 #endif
 return mix(coverage,1.,smoothstep(.77,1.,length(p)/shadowDistance));
}
#endif
void main(){
 vec3 p=world(viewPos),d=normalize(p);
 vec4 albedo=tint;
 #ifdef VV_PREVIEW_DEPTH
 // Test against opaque geometry before Axiom writes to the shared depth buffer.
 // The invalid mesh can reach depth zero. Use the existing translucent
 // draw order and keep the real distance in colortex3 for fog and water.
 ivec2 pixel=ivec2(gl_FragCoord.xy);
 if(texelFetch(depthtex1,pixel,0).r<gl_FragCoord.z)discard;
 #ifdef CLOUD
 // Keep clouds behind glass and preserve the order of cloud layers.
 gl_FragDepth=.000001+length(p)*.0000001;
 #else
 gl_FragDepth=0.;
 #endif
 #endif
 #ifndef BASIC
 vec4 sprite=texture(gtexture,uv);
 #ifdef TERRAIN
 #define VV_ANISO 4 // [1 2 4 8]
 #if VV_ANISO > 1
 // Sample along the longest projected axis. Bound taps to the atlas tile.
 vec2 dims=vec2(textureSize(gtexture,0));
 vec2 dx=dFdx(uv)*dims,dy=dFdy(uv)*dims;
 float xx=dot(dx,dx),yy=dot(dy,dy),xy=dot(dx,dy);
 // The largest eigenvalue lies between half the trace and the trace.
 // Reject footprints that cannot pass the ratio and distance tests.
 if(sprite.a>.99 && xx+yy>2.249 && xx+yy<512.1){
  float theta=.5*atan(2.*xy,xx-yy+1e-8);
  vec2 axis=dx*cos(theta)+dy*sin(theta);
  float major=length(axis),minor=max(1.,abs(dx.x*dy.y-dx.y*dy.x)/max(.001,major));
  float ratio=min(float(VV_ANISO),major/minor);
  if(ratio>1.5 && major<16.){
   int taps=int(ceil(ratio));
   float lod=log2(max(minor,major/float(taps)));
   vec2 origin=floor(uv*dims/16.)*16.;
   vec2 pad=vec2(min(8.,.5*exp2(ceil(lod))));
   vec3 sum=vec3(0.);
   float weight=0.;
   vec2 low=origin+pad,high=origin+16.-pad;
   for(int i=0;i<taps;i++){
    vec2 q=uv*dims+axis*((float(i)+.5)/float(taps)-.5);
    vec4 tap=textureLod(gtexture,clamp(q,low,high)/dims,lod);
    sum+=tap.rgb*tap.a;
    weight+=tap.a;
   }
   if(weight>.01)sprite.rgb=mix(sprite.rgb,sum/weight,smoothstep(1.5,2.,ratio)*(1.-smoothstep(10.,16.,major)));
  }
 }
 #endif
 #endif
 albedo*=sprite;
 #if defined(TERRAIN) || defined(WATER)
 // Full-bright preview meshes are not filtered like the surrounding terrain.
 if((material<=0 || material==10004) && (min(lm.x,lm.y)>.993 || (tint.a>.001 && tint.a<.99))){
  ivec2 size=textureSize(gtexture,0);
  ivec2 texel=clamp(ivec2(floor(uv*vec2(size))),ivec2(0),size-1);
  albedo=tint*texelFetch(gtexture,texel,0);
 }
 #endif
 #endif
 #ifdef ENTITY
 albedo.rgb=mix(albedo.rgb,entityColor.rgb,entityColor.a);
 #endif
 vec4 mask=vec4(0,0,0,1);
 #ifdef SKY
 #ifdef OVERWORLD
 #ifdef MC_RENDER_STAGE_STARS
 if(renderStage==MC_RENDER_STAGE_STARS){
  gl_FragData[0]=vec4(tint.rgb*pow(1.-day(),3.)*.57,tint.a);
  gl_FragData[1]=mask;return;
 }
 #endif
 gl_FragData[0]=vec4(sky(d),1);
 gl_FragData[1]=mask;return;
 #else
 gl_FragData[0]=albedo;gl_FragData[1]=mask;return;
 #endif
 #endif
 #ifdef CELESTIAL
 #ifdef OVERWORLD
 #ifndef PACK_SKY
 if(dot(d,sun())>.88)discard;
 #endif
 #endif
 gl_FragData[0]=albedo;gl_FragData[1]=mask;return;
 #endif
 #ifdef CLOUD
 float toward=pow(max(0.,dot(d,sun())),3.);
 float sunward=smoothstep(.02,.24,sun().y)*(1.-rainStrength);
 float edge=1.-abs(normalize(cross(dFdx(p),dFdy(p))).y);
 vec3 cloud=mix(vec3(.084,.097,.142)+moonTint*(.08*NIGHT_BRIGHTNESS+.187*moonPower()),vec3(.777,.78,.825),day());
 // Geometric sides on volumetric clouds, soft warm undersides on flat layers.
 float warm=clamp((.36+.7*dusk())*(.22+.78*toward)*sunward,0.,1.);
 cloud=mix(cloud,vec3(.97,.776,.655),warm);
 cloud+=vec3(.113,.102,.098)*edge*day();
 cloud+=vec3(.072,.048,.032)*pow(toward,4.)*sunward;
 cloud*=1.-rainStrength*.37;
 float fade=smoothstep(226.,590.,length(p));
 #define CLOUD_OPACITY 1.0 // [0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
 float horizon=smoothstep(.018,.18,abs(d.y)+.18*smoothstep(185.,208.,cameraPosition.y));
 float opacity=clamp((1.-pow(1.-clamp(tint.a,0.,1.),1.85))*CLOUD_OPACITY,0.,1.)*horizon*(1.-fade);
 if(opacity<.003)discard;
 gl_FragData[0]=vec4(mix(cloud,sky(d),fade),opacity);
 gl_FragData[1]=vec4(0.,1.-fade,0.,opacity);return;
 #endif
 #ifdef BASIC
 // Keep selection boxes and schematic guides in their original vertex colour.
 gl_FragData[0]=tint;
 gl_FragData[1]=mask;return;
 #endif
 #ifndef VV_UNLIT
 #if defined(WATER) || defined(TRANSLUCENT_HAND)
 gl_FragData[2]=vec4(tint.rgb,-viewPos.z);
 #endif
 #if defined(TERRAIN) || defined(WATER)
 bool water=material==10001;
 #else
 const bool water=false;
 #endif
 #if defined(TERRAIN) || defined(WATER)
 if(!water && tint.a>.001 && tint.a<.99 && (material<=0 || material==10004)){
  if(albedo.a<.002)discard;
  gl_FragData[0]=albedo;
  gl_FragData[1]=mask;return;
 }
 #endif
 if(!water && albedo.a<alphaTestRef)discard;
 vec3 n=normalize(world(normal)+vec3(0,.00001,0));
 if(material==10002)n=vec3(0,1,0);
 float l=lm.y, b=lm.x;
 #if defined(TERRAIN) || defined(WATER)
 // Water is lit in composite. Skip opaque lighting and its shadow filter.
 if(water){
  mask=vec4(1.,l,abs(n.y),1.);
  #if defined(OVERWORLD) && defined(WATER)
  // Carry the animated water sprite separately from the biome tint.
  if(isEyeInWater==0)mask.a=texture(gtexture,uv).r;
  #endif
  gl_FragData[0]=vec4(waterHue(tint.rgb)*waterLight(),.12);
  gl_FragData[1]=mask;
  return;
 }
 // A full-bright preview supplies both light channels at maximum.
 // Do not add a second, torch-coloured source over an already lit model.
 if((material<=0 || material==10004) && min(l,b)>.993){
  vec3 fullBright=albedo.rgb*PREVIEW_LIGHT;
  // Emissive ore overlays share the full-bright path with previews.
  // Keep the veins visible up close and fade them with the surrounding rock.
  if(material==10004 && isEyeInWater==1)
   fullBright=fogged(albedo.rgb*vec3(.62,.68,.72),p,l);
  gl_FragData[0]=vec4(fullBright,albedo.a);
  gl_FragData[1]=mask;return;
 }
 #endif
 const vec3 blockHue=vec3(1.94,1.635,1.245);
 float blockPower=pow(b,1.94)*BLOCK_LIGHT;
 vec3 localLight=blockHue*blockPower;
 if(BLOCK_COLOR_STRENGTH>0. && b>.001)
  localLight=placedTint(p+n*.43,b,blockHue)*blockPower;
 float basePower=blockHue.r*blockPower;
 #if !defined(HAND) && !defined(WEATHER)
 vec3 dynamicLight=vec3(0.);
 #ifdef DYNAMIC_LIGHTS
 vec3 held=max(carriedLight(heldBlockLightValue,heldItemId,p,n,1.),
               carriedLight(heldBlockLightValue2,heldItemId2,p,n,-1.));
 dynamicLight=held;
 #endif
 #ifdef DROP_LIGHTS
 uint sourceCount=dot(p,p)<2025.?min(countVV,32u):0u;
 for(uint i=0u;i<sourceCount;i++){
  vec3 delta=dropsVV[i].xyz-p;
  float d2=dot(delta,delta);
  if(d2>225.*DROP_RANGE*DROP_RANGE)continue;
  vec4 src=sourceLight(int(dropsVV[i].w));
  float dist=sqrt(d2);
  float falloff=max(0.,1.-dist/(src.w*DROP_RANGE));
  float facing=.48+.52*max(0.,dot(n,delta/max(dist,.001)));
  dynamicLight=max(dynamicLight,src.rgb*(DROP_POWER*falloff*falloff*facing));
 }
 #endif
 // Keep stronger block light, tint overlapping light from LambDynamicLights.
 float peak=max(dynamicLight.r,max(dynamicLight.g,dynamicLight.b));
 if(peak>.0001){
  float weight=smoothstep(.04,.65,peak/max(basePower,.001));
  // Match luminance before blending so tint does not set the light radius or power.
  const vec3 luma=vec3(.2126,.7152,.0722);
  vec3 warm=blockHue*(dot(dynamicLight,luma)/dot(blockHue,luma));
  vec3 tinted=mix(warm,dynamicLight,LIGHT_COLOR_STRENGTH);
  localLight=mix(localLight,tinted*(max(basePower,peak)/peak),weight);
 }
 #endif
 vec3 light=vec3(.044)+localLight;
 #ifdef OVERWORLD
 #if !defined(HAND) && !defined(WEATHER) && !defined(PARTICLE)
 float cave=vvCaveFactor()*(1.-smoothstep(.02,.48,l));
 if(cave>0.){
  float unlit=1.-smoothstep(.01,.32,max(localLight.r,max(localLight.g,localLight.b)));
  float lift=.22*CAVE_BRIGHTNESS*(.88+.12*n.y);
  float farDark=.85*CAVE_DARKNESS*smoothstep(6.,36.,length(p));
  light+=cave*unlit*(lift-(.044+lift)*farDark);
 }
 #endif
 vec3 L=normalize(world(shadowLightPosition));
 float direct=max(dot(n,L),0.);
 float vis=1.;
 #if defined(DYNAMIC_SHADOWS) && !defined(HAND)
 // Below .55 sky light only the upward-facing twilight rim can use visibility.
 bool receives=l>.55;
 #ifdef TERRAIN
 receives=receives || (l>.05 && n.y>0. && dusk()>0.);
 #endif
 if(direct>0. && receives && rainStrength<1.)vis=visibility(p+gbufferModelViewInverse[3].xyz,n);
 #endif
 float sunlit=vis*direct*smoothstep(.55,.93,l)*(1.-rainStrength)*smoothstep(.0,.21,L.y);
 vec3 ambient=skyFill();
 light+=ambient*SKY_FILL*pow(l,1.65)*(.84+.16*n.y);
 vec3 beam=directTint(L);
 light+=beam*sunlit*SUNLIGHT;
 #elif defined(NETHER_PASS)
 light+=netherAmbient(n);
 #else

 float pulse=endPulse();
 vec3 endLightDir=endDirection();
 // Warm pools around torches remain visible during the dark interval.
 light=localLight*vec3(1.16,1.21,1.08)+vec3(.72,.72,.56)*END_AMBIENT*(.89+.11*n.y);
 float beam=max(dot(n,endLightDir),0.);
 #if defined(DYNAMIC_SHADOWS) && !defined(HAND)
 if(beam>0. && pulse>0.)beam*=visibility(p+gbufferModelViewInverse[3].xyz,n);
 #endif
 vec3 rose=vec3(.62,.085,.45);
 vec3 directional=rose*(min(beam,.50)*pulse*END_BEAM/.7);
 light+=directional*(1.-.75*smoothstep(.03,.78,basePower));
 #ifdef TERRAIN
 // A subtle violet sheen along the direction of the distant light.
 float sheenEnd=pow(max(0.,dot(reflect(d,n),endLightDir)),26.);
 light+=vec3(.13,.05,.22)*sheenEnd*beam*pulse*END_HALO;
 #endif
 #endif
 if(material==10003 || material==11305 || (material>11100 && material<=11113))light=max(light,vec3(1.62,1.42,1.22));
 vec3 c=albedo.rgb*light;
 #ifdef NETHER_PASS
 // Reserve the auxiliary RGB buffer for visible emission, never scene color.
 if(material==11113){
  float heat=smoothstep(.22,.80,albedo.g+.18*albedo.b);
  c=mix(vec3(.82,.19,.021),vec3(1.18,.79,.18),heat)*(.58+.65*NETHER_LAVA);
  mask.rgb=c*vec3(.91,.67,.48);
 }else if(material==11002){
  c=albedo.rgb*max(light,vec3(1.16,1.51,1.68));
  mask.rgb=c*vec3(.44,.8,.93)*smoothstep(.08,.38,albedo.b-albedo.r);
 }else if(material==11105 || material==11106 || material==10003 || material==11305 || material==11101){
  mask.rgb=c*vec3(.83,.69,.52);
 }
 mask.rgb*=1.-smoothstep(18.,106.,length(p));
 #ifdef PARTICLE
 float bright=max(albedo.r,max(albedo.g,albedo.b));
 float chroma=bright-min(albedo.r,min(albedo.g,albedo.b));
 vec3 ember=netherPalette(vec3(1.,.38,.11),vec3(1.,.08,.14),vec3(.09,.86,.81),vec3(.3,.72,1.),vec3(.78,.72,.69));
 // Re-light biome motes while preserving unrelated particle hues.
 float affinity=dot(normalize(ember),normalize(albedo.rgb+vec3(.0001)));
 float spark=smoothstep(.04,.31,chroma)*smoothstep(.06,.32,bright)*smoothstep(.76,.97,affinity);
 // Prevent nearby biome motes from filling the view with bright squares.
 float moteFade=smoothstep(.35,2.4,length(p));
 albedo.a*=mix(1.,moteFade,spark);
 if(albedo.a<max(alphaTestRef,.003))discard;
 spark*=moteFade;
 c=mix(c,ember*(.55+bright),spark*NETHER_EMBERS);
 mask=vec4(c*spark*NETHER_EMBERS,albedo.a);
 #endif
 #endif
 #ifdef OVERWORLD
 float fill=sqrt(l)*(day()+.92*nightFill())*(1.-.85*sunlit);
 c+=vec3(.032,.036,.049)*fill*(1.-smoothstep(.12,.54,dot(c,vec3(.22,.71,.07))));
 c=mix(c,vec3(dot(c,vec3(.22,.71,.07))),fill*.138);
 #endif
 #ifdef WEATHER
 albedo.a*=.37;
 c=mix(c,vec3(.63,.718,.807)*(.28+.72*day()),.68);
 #endif
 #if defined(OVERWORLD) && defined(TERRAIN)
 // Project the shallow-water glints vertically onto sunlit floor texels.
 if(isEyeInWater==1 && n.y>.99 && material!=10002 && p.y<0. && sunlit>.01 && dot(p,p)<484.){
  vec2 x=(p+cameraPosition+gbufferModelViewInverse[3].xyz).xz;
  x=(floor(x*16.)+.5)/16.;
  float fade=1.-smoothstep(8.,22.,length(p));
  c+=waterGlints(x,frameTimeCounter,0.)*day()*sqrt(sunlit)*fade*1.35;
 }
 float wet=rainStrength*smoothstep(.82,1.,l)*max(0.,n.y);
 float sheen=pow(max(0.,dot(reflect(d,n),L)),23.);
 float grazing=pow(max(0.,dot(reflect(d,n),L)),12.)*sqrt(dusk());
 c*=1.-.139*dusk()*day()*l;
 vec3 rim=lunarSource(L)?moonTint*(.13*moonPower()):vec3(.535,.302,.058)*smoothstep(.0,.12,L.y);
 c+=rim*grazing*vis*max(0.,n.y)*l*(1.-rainStrength);
 if(wet>0.)c=mix(c,c*.78+sky(reflect(d,n))*.205,wet);
 c+=(lunarSource(L)?moonTint*moonPower():vec3(1.,.817,.55))*sheen*sunlit*(.145+.48*wet);
 #endif
 #if defined(OVERWORLD) && defined(PARTICLE)
 // Vanilla underwater motes use a fixed RGB tint, even in green water.
 // Match the packed vertex colour before lighting, not the shared sprite.
 if(isEyeInWater==1 && all(lessThan(abs(tint.rgb-vec3(.4,.4,.7)),vec3(.005)))){
  c=mix(submergedFog(),vec3(dot(c,vec3(.22,.71,.07))),.18);
 }
 #endif
 #ifdef GLOWING_ELEMENTS
 // Use a lower bound, never add emission twice on full-bright overlays.
 if(min(l,b)<.993){
  vec4 emit=vvEmission(uv,material);
  #ifdef TERRAIN
  // The animated side has fixed bark at (8,8). End grain uses the usual LUT.
  // Follow the filtered vein colour even between the five stored frames.
  if(material==10007 || material==10008){
   ivec2 texel=ivec2(fract(uv)*vec2(textureSize(gtexture,0)));
   if(vvBaseRGB(texel&ivec2(-16),ivec2(8))==0x312144u){
    float vein=material==10007?smoothstep(.06,.27,sprite.g-sprite.r)
                              :smoothstep(.34,.47,sprite.r);
    emit=vec4(sprite.rgb,vein);
   }
  }
  #endif
  vec3 gain=vec3(.9);
  if(material==10004 && isEyeInWater==1)gain=vec3(.62,.68,.72);
  c=mix(c,max(c,emit.rgb*gain),emit.a);
 }
 #endif
 #if defined(OVERWORLD) && defined(TERRAIN)
 c=lakeDetail(c,p,material);
 #endif
 #ifdef END_PASS
 if(isEyeInWater!=0)c=fogged(c,p,l);
 #else
 c=fogged(c,p,l);
 #endif
 gl_FragData[0]=vec4(c,albedo.a);
 #if !defined(PARTICLE) || defined(NETHER_PASS)
 gl_FragData[1]=mask;
 #endif
 #endif
}
