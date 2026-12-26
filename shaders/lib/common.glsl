#ifndef VV_LOD
uniform mat4 gbufferModelViewInverse;
uniform vec3 sunPosition,moonPosition,shadowLightPosition,skyColor,fogColor,cameraPosition;
uniform float rainStrength,frameTimeCounter,far;
uniform int isEyeInWater,moonPhase;
#ifdef OVERWORLD
uniform ivec2 eyeBrightnessSmooth;
#endif
#endif
float sat(float v){return clamp(v,0.,1.);}
vec3 world(vec3 v){return mat3(gbufferModelViewInverse)*v;}
vec3 sun(){return normalize(world(sunPosition));}
float day(){return smoothstep(-.13,.14,sun().y);}
#ifdef OVERWORLD
#ifndef VV_LOD
uniform float vvPale,vvDappled,vvMangrove,vvFrost,vvMesa,vvMushroom,vvSulfur;
uniform float vvSkyR,vvSkyG,vvSkyB,vvSkyWeight;
#endif
#define BIOME_SKY 0.8 // [0.0 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
// Daylight only. Keep the existing dawn, moonlight and submerged palettes.
vec3 climateTint(float altitude){
 float weight=smoothstep(.02,.42,sun().y)*(1.-.8*rainStrength);
 if(isEyeInWater!=0)weight=0.;
 vec3 horizon=vvPale*vec3(-.085,-.146,-.253)
             +vvDappled*vec3(.034,.009,-.036)
             +vvMangrove*vec3(-.043,.004,-.027)
             +vvFrost*vec3(.046,.051,.035)
             +vvMesa*vec3(.063,.008,-.064)
             +vvMushroom*vec3(.036,-.018,.021);
 vec3 zenith=vvPale*vec3(.178,.043,-.119)
            +vvDappled*vec3(.013,.015,-.017)
            +vvMangrove*vec3(-.028,.018,-.012)
            +vvFrost*vec3(.032,.018,.062)
            +vvMesa*vec3(-.039,.021,.047)
            +vvMushroom*vec3(.047,-.019,.044);
 return mix(horizon,zenith,altitude)*weight;
}
#endif
#define MOONLIGHT 0.6 // [0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
#define NIGHT_BRIGHTNESS 0.6 // [0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
const vec3 moonTint=vec3(.78,.82,1.);
float nightFill(){return NIGHT_BRIGHTNESS*(1.-day());}
// Iris swaps the shadow caster at the horizon, independently of sky brightness.
bool lunarSource(vec3 L){return dot(L,sun())<0.;}
#define BIOME_WATER 0.9 // [0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
float moonPower(){
 float phase=.5+.5*cos(float(moonPhase)*.7853981634);
 return MOONLIGHT*phase*smoothstep(.0,.23,-sun().y)*(1.-rainStrength);
}
#ifndef VV_UNLIT
vec3 skyFill(){
 vec3 night=vec3(.067,.084,.123)+moonTint*(.32*NIGHT_BRIGHTNESS+.27*moonPower());
 vec3 fill=mix(night,vec3(.57,.646,.782),day());
 #ifdef OVERWORLD
 fill+=.38*climateTint(.25);
 #endif
 return fill;
}
vec3 waterHue(vec3 tintColor){
 return mix(vec3(.106,.182,.276),tintColor*.48+vec3(.029,.039,.043),BIOME_WATER);
}
float waterLight(){return mix(.12+.18*NIGHT_BRIGHTNESS+.26*moonPower(),1.,day());}
#define UNDERWATER_FOG 0.5 // [0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
#define DEEP_CLARITY 0.6 // [0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
float depthClarity(float depth){
 return mix(1.,DEEP_CLARITY,smoothstep(2.,28.,depth));
}
vec3 submergedFog(){
 return mix(vec3(.037,.345,.389)*waterLight(),fogColor,BIOME_WATER);
}
#endif
float dusk(){return 1.-smoothstep(.05,.65,abs(sun().y));}
vec3 directTint(vec3 L){
 if(lunarSource(L))return moonTint*(.5*moonPower());
 return mix(vec3(.704,.522,.324),vec3(1.02,.52,.235),dusk())*day();
}
vec3 sky(vec3 d){
 vec3 s=sun();
 float up=sat(d.y), a=max(dot(d,s),0.);
 vec3 h=mix(vec3(.105,.124,.18)+moonPower()*vec3(.078,.103,.155),vec3(.76,.815,.91),day());
 h=mix(h,vec3(1.,.745,.553),dusk()*(.14+.49*a));
 vec3 zen=mix(vec3(.021,.032,.069)+moonPower()*vec3(.052,.073,.114),vec3(.311,.449,.651)+.12*(skyColor-vec3(.5,.7,1)),day());
 float altitude=pow(smoothstep(-.08,.82,up),.48);
 vec3 c=mix(h,zen,altitude);
 #ifdef OVERWORLD
 c+=climateTint(altitude);
 // Blend the daytime sky before adding the sun, moon and weather.
 // RGB and weight fade together when crossing into an unknown biome.
 if(isEyeInWater==0 && vvSkyWeight>.001){
  vec3 tint=vec3(vvSkyR,vvSkyG,vvSkyB)/(255.*vvSkyWeight);
  vec3 target=mix(mix(h,tint,.24),tint,altitude);
  float strength=BIOME_SKY*vvSkyWeight*smoothstep(.04,.52,s.y);
  c=mix(c,target,strength*smoothstep(0.,.65,altitude));
 }
 #endif
 c+=vec3(1,.728,.436)*pow(a,10.)*(.046+.201*dusk())+vec3(1,.63,.215)*pow(a,47.)*.38;
 c+=moonTint*.39*pow(max(dot(d,normalize(world(moonPosition))),0.),44.)*moonPower();
#define PACK_SKY
 #ifndef PACK_SKY
 vec3 tangent=normalize(cross(s,vec3(0,0,1)));
 vec2 disc=abs(vec2(dot(d,tangent),dot(d,cross(s,tangent))));
 if(a>.97)c+=vec3(1.4,1.31,1.13)*(1.-smoothstep(.056,.059,max(disc.x,disc.y)));
 #endif
 c+=moonTint*.045*nightFill();
 return mix(c,vec3(.47,.53,.60)*(.24+.76*day()),rainStrength*.86);
}
#ifndef VV_UNLIT
#define HAZE 0.75 // [0.1 0.25 0.5 0.75 1.0]
#ifdef OVERWORLD
vec3 lakeDetail(vec3 c,vec3 p,int id){
 if(isEyeInWater!=0)return c;
 float dist=length(p);
 if(id==10006){
  // Distant pads catch the same sky fill as the surrounding water.
  float fill=smoothstep(14.,86.,dist)*day();
  c=mix(c,skyFill()*vec3(.62,.79,.69),fill*.56);
 }else if(id==11103 || (id>=11007 && id<=11009)){
  // Limit bright lamp faces at the waterline before bloom and reflections.
  float lake=1.-smoothstep(1.,4.,abs(cameraPosition.y+p.y-63.));
  float peak=max(c.r,max(c.g,c.b));
  float limit=.64+.17*(1.-day());
  c*=mix(1.,limit/max(peak,limit),lake*smoothstep(8.,40.,dist));
 }
 return c;
}
#endif
vec3 fogged(vec3 c,vec3 pos,float skylight){
 float dist=length(pos);
 if(isEyeInWater==1){
  float density=.144*UNDERWATER_FOG;
  #ifdef OVERWORLD
  // Estimate average ocean depth along the underwater segment.
  density/=depthClarity(63.-cameraPosition.y-.5*pos.y);
  #endif
  return mix(submergedFog(),c,exp(-dist*density));
 }
 if(isEyeInWater>1)return mix(c,fogColor,smoothstep(.0,3.,dist));
 vec3 d=normalize(pos);
 #ifdef OVERWORLD
 // Atmospheric scattering without projecting the solar disc onto terrain.
 float low=exp(-max(0.,cameraPosition.y+.5*pos.y-65.)*.011);
 float path=dist*HAZE*(.69+.31*low);
 float mist=1.-exp(-path*(.0028+.0037*dusk()+rainStrength*.011));
 float forward=max(0.,dot(d,sun()));
 vec3 scatter=mix(vec3(.114,.129,.19)+moonTint*(.08*NIGHT_BRIGHTNESS+.045*moonPower()),vec3(.61,.701,.838),day());
 scatter+=climateTint(0.);
 scatter=mix(scatter,vec3(.813,.512,.227),pow(forward,4.)*sqrt(dusk()));
 float exposure=mix(.56,1.,skylight)*smoothstep(.0,.13,skylight);
 // Outdoor air scatters light even when the ray ends on unlit stone.
 // Use the same path for chunks and LODs, retaining local darkness underground.
 float outdoors=smoothstep(24.,192.,float(eyeBrightnessSmooth.y));
 exposure=mix(exposure,1.,outdoors*smoothstep(8.,48.,dist));
 // Lowland haze builds across open water before the render-distance fade.
 float lowland=1.-smoothstep(8.,34.,abs(cameraPosition.y+pos.y-63.));
 float horizon=1.-smoothstep(.12,.42,abs(d.y));
 float layer=outdoors*lowland*horizon*day()*smoothstep(22.,148.,dist);
 mist+=(1.-mist)*layer*(1.-exp(-2.2*HAZE));
 vec3 air=mix(c,scatter,mist*exposure);
 // Mineral haze only in the unlit part of sulfur caves.
 float sulfur=vvSulfur*(1.-smoothstep(.05,.52,skylight));
 air=mix(air,vec3(.22,.29,.077),sulfur*(1.-exp(-path*.043)));
 #if defined(VOXY) || defined(VV_LOD)
 // Soften the open-water skyline without cutting off distant hills.
 float skyline=layer*(1.-smoothstep(.035,.12,abs(d.y)))*smoothstep(128.,340.,dist);
 if(skyline>0.)air=mix(air,min(sky(d),vec3(.96,.895,.81)),skyline*(1.-exp(-5.*HAZE)));
 return air;
 #else
 if(dist<=.72*far)return air;
 return mix(air,min(sky(d),vec3(.96,.895,.81)),smoothstep(.72,1.,dist/far));
 #endif
 #elif defined(NETHER_PASS)
 return c; // Apply the volume once in composite.
 #else
 return mix(c,fogColor,1.-exp(-dist*.013*HAZE));
 #endif
}

#endif
