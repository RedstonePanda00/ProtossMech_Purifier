#version 450
layout(set=2,binding=0) uniform MaterialUniforms { vec4 _Color; vec4 _CoreColor; float _Opacity; } mat;
layout(set=2,binding=1) uniform sampler2D _MainTex;
layout(location=0) in vec2 texUV;
layout(location=1) in vec3 modelNormal;
layout(location=0) out vec4 outColor;
void main(){
    // v03 gives the luminous edge separate faces with tiled metal UVs.
    bool rim=texUV.x>2.;
    vec3 field=texture(_MainTex,vec2(texUV.x,1.-texUV.y)).rgb;
    vec3 color=rim?mat._CoreColor.rgb:mat._Color.rgb*(.52+.48*field.r);
    float alpha=mat._Opacity*(rim?1.:mix(.38,.76,field.g));
    outColor=vec4(color,clamp(alpha,0.,1.));
}
