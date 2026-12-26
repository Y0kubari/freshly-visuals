#version 330 compatibility
out vec4 lineColor;
void main(){
 gl_Position=gl_ProjectionMatrix*gl_ModelViewMatrix*gl_Vertex;
 lineColor=gl_Color;
}
