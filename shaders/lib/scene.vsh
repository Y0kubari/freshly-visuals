#if defined(TERRAIN) || defined(WATER)
#extension GL_ARB_shader_storage_buffer_object : enable
#include "/lib/block_write.glsl"
uniform mat4 gbufferModelViewInverse;
#endif
#ifdef ENTITY
#include "/lib/drop_write.glsl"
uniform mat4 gbufferModelViewInverse;
#endif
#if defined(CLOUD) && defined(OVERWORLD)
uniform mat4 gbufferModelViewInverse,gbufferModelView;

#endif
out vec2 uv,lm;
out vec4 tint;
out vec3 normal,viewPos;
flat out int material;
#if defined(TERRAIN) || defined(WATER)
attribute vec4 mc_Entity;
#endif
void main(){
 gl_Position=ftransform();
 viewPos=(gl_ModelViewMatrix*gl_Vertex).xyz;
 #if defined(CLOUD) && defined(OVERWORLD)
 // Apply a single translation to the entire stack, preserving thickness and spacing.
 vec3 cloudPos=mat3(gbufferModelViewInverse)*viewPos;
 #define CLOUD_HEIGHT 192.33 // [112.0 128.0 136.0 148.0 160.0 180.0 192.0 192.33 220.0 256.0]
 cloudPos.y+=CLOUD_HEIGHT-192.33;
 viewPos=mat3(gbufferModelView)*cloudPos;
 gl_Position=gl_ProjectionMatrix*vec4(viewPos,1.);
 // Keep cloud parallax and layer ordering, but reserve the far end of
 // the depth range for the sky so peaks occlude every cloud layer.
 gl_Position.z=mix(gl_Position.w,gl_Position.z,.025);
 #endif
 #if defined(ENTITY) && defined(DROP_LIGHTS)
 recordDrop(mat3(gbufferModelViewInverse)*viewPos);
 #endif
 normal=gl_NormalMatrix*gl_Normal;
 uv=(gl_TextureMatrix[0]*gl_MultiTexCoord0).xy;
 lm=clamp(((gl_TextureMatrix[1]*gl_MultiTexCoord1).xy-.03125)/.9375,0.,1.);
 tint=gl_Color;
 material=0;
 #if defined(TERRAIN) || defined(WATER)
 material=int(mc_Entity.x+.5);
 recordBlock(material,mat3(gbufferModelViewInverse)*viewPos);
 #endif
}
