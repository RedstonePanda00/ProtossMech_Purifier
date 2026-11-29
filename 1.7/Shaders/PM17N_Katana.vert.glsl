#version 450
layout(push_constant) uniform Push { mat4 modelMatrix; } push;
layout(set=0,binding=0) uniform VertexUniforms { mat4 ViewProj; } uVertex;
layout(location=0) in vec3 position; // @vertex Position required
layout(location=1) in vec3 normal; // @vertex Normal required
layout(location=3) in vec2 uv; // @vertex TexCoord0 required
layout(location=0) out vec2 texUV;
layout(location=1) out vec3 modelNormal;
void main() {
    gl_Position=uVertex.ViewProj*push.modelMatrix*vec4(position,1);
    texUV=uv;
    mat3 basis=mat3(push.modelMatrix);
    // Undo the map's vertical compression for lighting on the metal bevels.
    for(int i=0;i<3;i++){
        basis[i].y/=0.015;
        basis[i].z-=0.55*basis[i].y;
    }
    modelNormal=transpose(inverse(basis))*normal;
}
