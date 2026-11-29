#version 450
layout(push_constant) uniform Push { mat4 modelMatrix; } push;
layout(set = 0, binding = 0) uniform VertexUniforms { mat4 ViewProj; } uVertex;
layout(location = 0) in vec3 position; // @vertex Position required
layout(location = 2) in vec4 color; // @vertex Color required
layout(location = 3) in vec4 surface; // @vertex TexCoord0 required
layout(location = 4) in vec4 flight; // @vertex TexCoord1 required
layout(location = 5) in vec4 center; // @vertex TexCoord2 required
layout(location = 6) in vec4 axisX; // @vertex TexCoord3 required
layout(location = 0) out vec4 tint;
layout(location = 1) out vec4 profile;
layout(location = 2) out vec3 volumePosition;
layout(location = 3) out vec3 localPoint;
layout(location = 4) out vec3 localRay;
layout(location = 5) out vec4 dimensions;
void main() {
    vec3 p=position;
    localPoint=vec3(0); localRay=vec3(0,0,1); dimensions=vec4(1);
    if(surface.z>9.5) {
        vec3 axis=normalize(axisX.xyz),side=normalize(flight.xyz);
        vec3 up=normalize(cross(axis,side));
        mat3 basis=mat3(axis,side,up);
        vec3 sizes=vec3(length(axisX.xyz),center.w,center.w);
        mat4 invVP=inverse(uVertex.ViewProj);
        vec4 n=invVP*vec4(0,0,0,1),f=invVP*vec4(0,0,1,1);
        vec3 ray=inverse(mat3(push.modelMatrix))*(f.xyz/f.w-n.xyz/n.w);
        localPoint=transpose(basis)*(p-center.xyz)/sizes;
        localRay=normalize(transpose(basis)*ray/sizes);
        dimensions=vec4(sizes,flight.w);
        if(surface.z>10.5&&surface.z<11.5) dimensions.z=axisX.w;
    } else {
        float age=max(flight.w,0.0);
        p+=flight.xyz*age-vec3(0,2.8*age*age,0);
    }
    tint=color; profile=surface; volumePosition=p;
    gl_Position=uVertex.ViewProj*push.modelMatrix*vec4(p,1);
}
