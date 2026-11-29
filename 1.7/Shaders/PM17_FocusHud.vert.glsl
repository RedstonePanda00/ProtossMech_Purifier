#version 450
layout(location=0) in vec3 inPosition; // @vertex Position required
layout(location=2) in vec4 inColor; // @vertex Color optional @default = vec4(1.0)
layout(location=3) in vec2 inUv; // @vertex TexCoord0 optional @default = vec4(0.0)
layout(push_constant) uniform Push { mat4 modelMatrix; } push;
layout(set=0,binding=0) uniform VertexUniforms { mat4 ViewProj; } uVertex;
layout(location=1) out vec2 vUv;
layout(location=0) out vec4 vColor;
void main(){gl_Position=uVertex.ViewProj*push.modelMatrix*vec4(inPosition,1);vUv=inUv;vColor=inColor;}
