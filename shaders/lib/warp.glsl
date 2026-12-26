vec3 warp(vec3 p){
 p.xy/=length(p.xy)*.83+.17;
 p.z*=.38;
 return p;
}
