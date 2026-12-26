#define VV_LOD
#define OVERWORLD
#include "/lib/common.glsl"
#include "/lib/illumination.glsl"
layout(location=0) out vec4 vvColor;
layout(location=1) out vec4 vvMask;
void voxy_emitFragment(VoxyFragmentParameters f){
 // Voxy supplies the Iris-compatible inverse projection in [-1,1] NDC.
 vec4 h=vxViewProjInv*vec4(vec3(gl_FragCoord.xy/vec2(viewWidth,viewHeight),gl_FragCoord.z)*2.-1.,1.);
 vec3 p=h.xyz/h.w;
 vec3 dir=f.face<2u?vec3(0,1,0):(f.face<4u?vec3(0,0,1):vec3(1,0,0));
 if((f.face&1u)==0u)dir=-dir;
 vec2 lm=clamp((f.lightMap-.03125)/.9375,0.,1.);
 vec3 L=normalize(world(shadowLightPosition));
 float direct=max(dot(dir,L),0.)*smoothstep(.55,.93,lm.y)*(1.-rainStrength)*smoothstep(.0,.21,L.y);
 vec3 light=vec3(.044)+vec3(1.94,1.635,1.245)*pow(lm.x,1.94)*BLOCK_LIGHT;
 light+=skyFill()*SKY_FILL*pow(lm.y,1.65)*(.84+.16*dir.y);
 vec3 beam=directTint(L);
 light+=beam*direct*SUNLIGHT;
 if(f.customId==10003u || f.customId==11305u || (f.customId>11100u && f.customId<=11113u))light=max(light,vec3(1.62,1.42,1.22));
 vec4 base=f.sampledColour*f.tinting;
 vec3 rgb=base.rgb*light;
 float fill=sqrt(lm.y)*(day()+.92*nightFill())*(1.-.85*direct);
 rgb+=vec3(.032,.036,.049)*fill*(1.-smoothstep(.12,.54,dot(rgb,vec3(.22,.71,.07))));
 rgb=mix(rgb,vec3(dot(rgb,vec3(.22,.71,.07))),fill*.138);
 rgb*=1.-.139*dusk()*day()*lm.y;
 float alpha=1.;
 #ifdef VV_TRANSLUCENT
 alpha=base.a;
 if(f.customId==10001u){
  vec3 ray=normalize(p);
  float grazing=pow(1.-abs(ray.y),2.62);
  vec3 water=waterHue(f.tinting.rgb)*waterLight();
  vec3 reflection=min(sky(reflect(ray,vec3(0,1,0))),vec3(.95,.86,.72));
  rgb=mix(water,reflection,.12+.38*grazing)*lm.y;
  alpha=.95;
 }
 #endif
 rgb=lakeDetail(rgb,p,int(f.customId));
 vvColor=vec4(fogged(rgb,p,lm.y),alpha);
 vvMask=vec4(0.,0.,0.,1.);
}
