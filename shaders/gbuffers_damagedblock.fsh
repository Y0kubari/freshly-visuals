#version 330 compatibility
uniform sampler2D gtexture;
in vec2 uv;
in vec4 tint;
/* DRAWBUFFERS:0 */
void main(){
 // The crumbling blend multiplies the already lit surface.
 vec4 crack=texture(gtexture,uv)*tint;
 if(crack.a<.1)discard;
 gl_FragData[0]=crack;
}
