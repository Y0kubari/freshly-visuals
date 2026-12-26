// RGB emission and falloff radius in blocks at full range.
vec4 sourceLight(int kind){
 if(kind>100)kind-=100;
 if(kind==2)return vec4(.19,1.29,2.1,10.);
 if(kind==3)return vec4(.91,1.79,1.88,15.);
 if(kind==4)return vec4(2.4,.11,.05,8.);
 if(kind==5)return vec4(2.35,.72,.18,15.);
 if(kind==6)return vec4(2.06,1.52,.62,14.);
 if(kind==7)return vec4(1.71,1.41,1.94,14.);
 if(kind==8)return vec4(.45,1.98,1.02,14.);
 if(kind==9)return vec4(2.16,1.31,.38,15.);
 if(kind==10)return vec4(1.13,.25,2.04,10.);
 if(kind==11)return vec4(1.63,.69,2.02,6.);
 if(kind==12)return vec4(.19,1.93,1.48,13.);
 return vec4(1.95,1.35,.65,14.);
}
