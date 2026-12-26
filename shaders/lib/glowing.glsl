// Glowing-OF 0.5.0 by 7777777_4547. Shader data built for Java 26.3.
// Identify a texel by its position and four exact base colours within
// the 16x16 tile. Atlas layout may change on every resource reload.
#define GLOWING_ELEMENTS
#ifdef GLOWING_ELEMENTS
uniform sampler2D vvGlowTable;
uint vvBaseRGB(ivec2 origin,ivec2 local){
 uvec4 v=uvec4(texelFetch(gtexture,origin+(local&ivec2(15)),0)*255.+.5);
 return v.a==0u?0u:v.r|(v.g<<8u)|(v.b<<16u);
}
vec4 vvEmission(vec2 coord,int blockId){
 ivec2 size=textureSize(gtexture,0);
 if(any(lessThan(size,ivec2(16)))||any(notEqual(size%16,ivec2(0))))return vec4(0.);
 ivec2 pos=ivec2(fract(coord)*vec2(size)),local=pos&ivec2(15);
 ivec2 origin=pos-local;
 uint k=uint(local.x+local.y*16+1)+(blockId==10005?256u:0u);
 uint base=vvBaseRGB(origin,local);
 // Match build.py even when a filtered mip covers a transparent base texel.
 if(base==0u)return vec4(0.);
 uint a=vvBaseRGB(origin,local+ivec2(1,3));
 uint b=vvBaseRGB(origin,local+ivec2(7,8));
 uint c=vvBaseRGB(origin,local+ivec2(12,11));
 #if defined(BLOCK) || defined(ENTITY)
 // Sign glyphs are white masks. Let Minecraft handle their text colour and glow.
 if(base==0xffffffu && (a==0u || a==base) && (b==0u || b==base) && (c==0u || c==base))return vec4(0.);
 #endif
 k=(k^base)*16777619u;
 k=(k^a)*16777619u;
 k=(k^b)*16777619u;
 k=(k^c)*16777619u;
 k=(k^(k>>16u))*2246822519u;
 for(uint i=0u;i<4u;i++){
  uint index=(k+i*7919u)&1048575u;
  ivec2 at=ivec2((index&1023u)*2u,index>>10u);
  uvec4 bytes=uvec4(texelFetch(vvGlowTable,at,0)*255.+.5);
  uint check=bytes.r|(bytes.g<<8u)|(bytes.b<<16u)|(bytes.a<<24u);
  if(check==0u)break;
  if(check==k){
   #if defined(ENTITY) || defined(BLOCK)
   // Require a real source mask match before lighting entities or glyphs.
   const ivec2 extra[16]=ivec2[16](ivec2(1,0),ivec2(0,1),ivec2(15,0),ivec2(0,15),
                                 ivec2(2,2),ivec2(13,14),ivec2(4,5),ivec2(9,3),
                                 ivec2(3,7),ivec2(6,12),ivec2(11,6),ivec2(15,15),
                                 ivec2(13,1),ivec2(8,8),ivec2(10,14),ivec2(1,10));
   uint sig=k;
   for(int t=0;t<16;t++)sig=(sig^vvBaseRGB(origin,local+extra[t]))*16777619u;
   const ivec2 anchors[4]=ivec2[4](ivec2(4),ivec2(8),ivec2(11),ivec2(3,12));
   for(int t=0;t<4;t++)sig=(sig^vvBaseRGB(origin,anchors[t]))*16777619u;
   for(uint t=0u;t<12u;t++){
    uint slot=(sig+t*7919u)&524287u;
    uvec4 v=uvec4(texelFetch(vvGlowTable,ivec2(int(slot&2047u),1024+int(slot>>11u)),0)*255.+.5);
    uint expected=v.r|(v.g<<8u)|(v.b<<16u)|(v.a<<24u);
    if(expected==0u)break;
    if(expected==sig)return texelFetch(vvGlowTable,at+ivec2(1,0),0);
   }
   return vec4(0.);
   #endif
   return texelFetch(vvGlowTable,at+ivec2(1,0),0);
  }
 }
 return vec4(0.);
}
#endif
