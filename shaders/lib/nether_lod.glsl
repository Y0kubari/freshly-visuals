#include "/lib/illumination.glsl"
layout(location=0) out vec4 vvColor;
layout(location=1) out vec4 vvEmission;
void voxy_emitFragment(VoxyFragmentParameters f){
 // Write un-fogged distant terrain. Composite integrates the same atmosphere
 // over vanilla and Voxy depths and must not add another layer of haze here.
 vec4 base=f.sampledColour*f.tinting;
 float b=clamp((f.lightMap.x-.03125)/.9375,0.,1.);
 vec3 light=vec3(.2,.15,.15)+.09*fogColor+vec3(1.94,1.635,1.245)*pow(b,1.94)*BLOCK_LIGHT;
 if(f.customId==10003u || f.customId==11305u || (f.customId>11100u && f.customId<=11113u))
  light=max(light,vec3(1.62,1.42,1.22));
 float alpha=1.;
 #ifdef VV_TRANSLUCENT
 alpha=base.a;
 #endif
 vvColor=vec4(base.rgb*light,alpha);
 vvEmission=vec4(0.,0.,0.,1.);
}
