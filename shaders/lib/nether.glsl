// Smoothed camera biomes. The remainder is Nether Wastes.
uniform float vvCrimson,vvWarped,vvValley,vvBasalt;
#define NETHER_LAVA 0.6 // [0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
#define NETHER_EMBERS 0.6 // [0.0 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
#define NETHER_AMBIENT 0.4 // [0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
vec3 netherPalette(vec3 w,vec3 c,vec3 t,vec3 s,vec3 b){
 return w+(c-w)*vvCrimson+(t-w)*vvWarped+(s-w)*vvValley+(b-w)*vvBasalt;
}
vec3 netherAmbient(vec3 n){
 vec3 tint=netherPalette(vec3(1.,.72,.63),vec3(1.,.61,.71),vec3(.43,.88,.92),vec3(.49,.74,.96),vec3(.72,.67,.68));
 return tint*NETHER_AMBIENT*(.45+.16*n.y);
}
