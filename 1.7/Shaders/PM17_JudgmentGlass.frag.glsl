#version 450
layout(location=0) in vec2 vUv;
layout(location=1) in vec4 vColor;
layout(location=2) in vec4 vShard;
layout(location=0) out vec4 outColor;
layout(set=2,binding=0) uniform MaterialUniforms { float _Fall; // @default = 0.0
} uMaterial;
layout(set=2,binding=1) uniform sampler2D _Grab_PMJudgmentScene;
vec4 Cut(int i) {
 if(i==0) return vec4(-.10,.20,1.10,.72);
 if(i==1) return vec4(.10,-.10,.82,1.10);
 if(i==2) return vec4(-.10,.85,1.10,.32);
 if(i==3) return vec4(.76,-.10,.30,1.10);
 if(i==4) return vec4(-.10,.52,1.10,.44);
 if(i==5) return vec4(.38,-.10,.48,1.10);
 if(i==6) return vec4(-.10,.96,1.10,.12);
 if(i==7) return vec4(-.10,.66,1.10,.64);
 if(i==8) return vec4(.68,-.10,.70,1.10);
 if(i==9) return vec4(-.10,.76,1.10,.91);
 return vec4(0);
}
float Hash(float key){return fract(sin(key*127.1+311.7)*43758.5453);}
vec2 PaneOffset(float key,float parity){
 float side=mod(parity,2.0)<0.5?-1.0:1.0;
 return vec2(side*(0.028+0.008*Hash(key)),(Hash(key+93.0)-0.5)*0.050);
}

void main(){
 if(vColor.a<0.015)discard;
 vec2 size=vec2(textureSize(_Grab_PMJudgmentScene,0));
 vec2 scale=vec2(size.x/size.y,1.0),p=vUv*scale;
 float edge=min(min(vUv.x,1.0-vUv.x),min(vUv.y,1.0-vUv.y));
 float paneKey=0.0,paneParity=0.0;
 for(int i=0;i<10;i++){
  vec4 cut=Cut(i);vec2 a=cut.xy*scale,d=(cut.zw-cut.xy)*scale;
  edge=min(edge,abs(d.x*(p.y-a.y)-d.y*(p.x-a.x))/length(d));
  vec2 normal=normalize(vec2(-d.y,d.x));
  float bit=step(0.0,dot(p-a,normal));paneKey+=bit*exp2(float(i));paneParity+=bit;
 }
 vec2 shear=PaneOffset(paneKey,paneParity);
 float breakup=smoothstep(0.015,0.18,uMaterial._Fall);
 vec2 reflected=vColor.xy-(vUv-vColor.xy);
 vec2 source=mix(vUv,reflected,breakup*(0.10+0.08*sin(uMaterial._Fall*5.0+vColor.z*6.28)))+shear/scale;
 vec3 rgb=texture(_Grab_PMJudgmentScene,clamp(source,1.5/size,1.0-1.5/size)).rgb;
 float pixel=1.0/size.y;
 float glint=1.0-smoothstep(pixel*0.7,pixel*2.6,edge);
 vec3 bary=vec3(vShard.xy,1.0-vShard.x-vShard.y);
 vec3 mask=vec3(mod(floor(vShard.z),2.0),mod(floor(vShard.z/2.0),2.0),mod(floor(vShard.z/4.0),2.0));
 vec3 anti=smoothstep(vec3(0),max(fwidth(bary)*1.3,vec3(0.00001)),bary);
 float shardEdge=1.0-min(min(mix(1.0,anti.x,mask.x),mix(1.0,anti.y,mask.y)),mix(1.0,anti.z,mask.z));
 float reflection=pow(max(0.0,sin((p.x*0.8+p.y)*9.0+vColor.z*6.28+uMaterial._Fall*2.0)),18.0);
 rgb*=mix(0.97,0.62+vColor.z*0.50,breakup);
 rgb+=vec3(0.66,0.84,1.0)*(glint*0.55+shardEdge*breakup*(0.30+vShard.w*0.18)+reflection*breakup*0.20);
 outColor=vec4(rgb,vColor.a);
}
