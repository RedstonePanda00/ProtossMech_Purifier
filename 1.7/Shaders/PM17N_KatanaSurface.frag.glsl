#version 450
layout(set=2,binding=0) uniform MaterialUniforms { float _Surface; } mat;
layout(set=2,binding=1) uniform sampler2D _MainTex;
layout(location=0) in vec2 texUV;
layout(location=1) in vec3 modelNormal;
layout(location=0) out vec4 outColor;
void main(){
    vec3 base=texture(_MainTex,fract(vec2(texUV.x,-texUV.y))).rgb;
    vec3 n=normalize(modelNormal);
    float key=dot(n,normalize(vec3(-.45,.8,.55)));
    float gloss=pow(max(0.,dot(n,normalize(vec3(-.32,.91,.25)))),mat._Surface<.5?20.:9.);
    float strength=mat._Surface<.5?.30:(mat._Surface<1.5?.14:.025);
    vec3 lit=base*(.80+.32*key)+vec3(gloss*strength);
    outColor=vec4(mat._Surface>2.5?vec3(1.,.66,.17):lit,1.);
}
