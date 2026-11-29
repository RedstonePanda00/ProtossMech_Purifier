#version 450
layout(set=2,binding=0) uniform MaterialUniforms { vec4 _ScreenParams; } mat;
layout(set=2,binding=1) uniform sampler2D _ModelMask;
layout(location=0) in vec4 screen;
layout(location=0) out vec4 outColor;
void main(){
    vec2 uv=screen.xy/screen.w;
    float center=texture(_ModelMask,uv).r;
    float outer=center;
    for(int i=0;i<12;i++){
        float a=float(i)*6.2831853/12.;
        outer=max(outer,texture(_ModelMask,uv+1.35*vec2(cos(a),sin(a))/mat._ScreenParams.xy).r);
    }
    float alpha=clamp(outer-center,0.,1.);
    if(alpha<.015)discard;
    outColor=vec4(.025,.022,.018,alpha);
}
