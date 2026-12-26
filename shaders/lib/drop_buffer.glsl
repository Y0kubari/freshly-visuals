#define DROP_LIGHTS
#ifdef DROP_LIGHTS
layout(std430,binding=0) buffer ItemLights {
 uint samplesVV[128];
 vec4 dropsVV[32];
 uint countVV;
};
#endif
