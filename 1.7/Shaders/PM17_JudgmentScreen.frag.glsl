#version 450
layout(location=0) in vec2 vUv;
layout(location=1) in vec4 vColor;
layout(location=0) out vec4 outColor;
layout(set=2,binding=0) uniform MaterialUniforms {
 float _Desaturate; // @default = 0.0
 float _Darken; // @default = 0.0
 float _CutClock; // @default = -1.0
 float _CutInterval; // @default = 0.014222
 float _CutReveal; // @default = 0.012
 float _ImpactAge; // @default = -1.0
 float _Fracture; // @default = 0.0
 float _PhaseTime; // @default = 0.0
 float _ShakePixels; // @default = 0.0
 vec4 _ChargeCenter; // @default = vec4(0.5,0.5,0.1,0.0)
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

float Noise(vec2 p){
 vec2 i=floor(p),f=fract(p);f=f*f*(3.0-2.0*f);
 return mix(mix(Hash(dot(i,vec2(1,57))),Hash(dot(i+vec2(1,0),vec2(1,57))),f.x),
  mix(Hash(dot(i+vec2(0,1),vec2(1,57))),Hash(dot(i+vec2(1,1),vec2(1,57))),f.x),f.y);
}
vec2 TracePoint(int index,float along,float age,vec2 scale){
 vec4 cut=Cut(index);vec2 a=cut.xy*scale,b=cut.zw*scale,delta=b-a;
 vec2 normal=normalize(vec2(-delta.y,delta.x));
 float settle=1.0-smoothstep(0.0,0.085,age),phase=float(index)*2.399963;
 float bend=sin(along*3.14159265)*(0.16*sin(phase+along*5.0+age*32.0)
  +0.045*sin(along*16.0-age*65.0+phase))*settle;
 return mix(a,b,along)+normal*bend;
}
void main(){
 vec2 size=vec2(textureSize(_Grab_PMJudgmentScene,0));
 vec2 screen=gl_FragCoord.xy/size;
 vec2 jitter=vec2(sin(uMaterial._PhaseTime*59.0),sin(uMaterial._PhaseTime*71.0))*uMaterial._ShakePixels/size;
 vec2 scale=vec2(size.x/size.y,1.0),p=screen*scale;
 vec2 freshWarp=vec2(0); float paneKey=0.0,paneParity=0.0,core=0.0,glow=0.0,head=0.0;
 vec2 chargeDelta=(screen-uMaterial._ChargeCenter.xy)*scale;
 float chargeRadius=max(0.001,uMaterial._ChargeCenter.z),radial=length(chargeDelta)/chargeRadius;
 vec2 chargeNormal=normalize(chargeDelta+vec2(0.00001));
 float angle=atan(chargeNormal.y,chargeNormal.x),time=uMaterial._PhaseTime;
 vec2 flow=chargeNormal*8.0+vec2(radial*3.0-time*4.5,radial*5.0+time*2.0);
 float turbulence=Noise(flow)*0.65+Noise(flow*2.9)*0.35;
 float wave=0.0,flame=0.0,flameCore=0.0;
 for(int ring=0;ring<3;ring++){
  float elapsed=mod(time,0.34)+float(ring)*0.34;
  if(elapsed>time||elapsed>0.85)continue;
  float q=elapsed/0.85,front=0.16+1.65*q;
  float roughFront=front+(turbulence-0.5)*0.19;
  float delta=radial-roughFront,tail=0.08+0.19*turbulence;
  float life=smoothstep(0.0,0.045,elapsed)*pow(1.0-q,0.65);
  wave+=exp(-pow(delta/0.11,2.0))*life;
  flame+=exp(-pow(delta/(delta<0.0?tail:0.035),2.0))*life*(0.3+0.7*turbulence);
  flameCore+=exp(-pow((delta+0.025)/0.028,2.0))*life*smoothstep(0.30,0.70,turbulence);
 }
 float strength=uMaterial._ChargeCenter.w;
 float rays=pow(Noise(chargeNormal*25.0+vec2(time*0.6)),3.0);
 float field=exp(-radial*radial*0.85)*smoothstep(0.03,0.25,radial);
 vec2 chargeWarp=(chargeNormal*(wave*0.24+field*radial*(0.08+0.30*rays))
  +vec2(-chargeNormal.y,chargeNormal.x)*field*(turbulence-0.5)*0.045)*chargeRadius*strength;

 for(int i=0;i<10;i++){
  float age=uMaterial._CutClock-float(i)*uMaterial._CutInterval;
  if(age<=0.0)continue;
  vec4 line=Cut(i);vec2 a=line.xy*scale,b=line.zw*scale,d=b-a;
  float progress=smoothstep(0.0,uMaterial._CutReveal,age);
  float along=clamp(dot(p-a,d)/dot(d,d),0.0,progress);
  vec2 at=TracePoint(i,along,age,scale);
  for(int k=0;k<2;k++){
   float lo=max(0.0,along-0.002),hi=min(1.0,along+0.002);
   vec2 tangent=(TracePoint(i,hi,age,scale)-TracePoint(i,lo,age,scale))/max(0.0001,hi-lo);
   along=clamp(along+dot(p-at,tangent)/max(0.00001,dot(tangent,tangent)),0.0,progress);
   at=TracePoint(i,along,age,scale);
  }
  float dist=length(p-at);
  float aa=max(fwidth(dist),0.0004);
  vec2 warpNormal=normalize(p-at+vec2(0.00001));
  freshWarp+=warpNormal*exp(-dist/0.027)*(1.0-smoothstep(0.01,0.11,age))*0.006;

  float freshness=1.0-smoothstep(0.035,0.18,age);
  float lineWidth=mix(0.00022,0.00065,freshness)*(0.70+0.30*sin(along*12.0+float(i)));
  core=max(core,(1.0-smoothstep(lineWidth,lineWidth+aa*1.2,dist))*mix(0.24,1.0,freshness));
  glow=max(glow,exp(-dist/0.0035)*0.28*mix(0.10,1.0,freshness));
  head=max(head,exp(-length(p-TracePoint(i,progress,age,scale))/0.006)*clamp(1.0-age/0.085,0.0,1.0));
  vec2 normal=normalize(vec2(-d.y,d.x));
  float side=step(0.0,dot(p-at,normal));
  float reached=smoothstep(0.0,0.06,progress-dot(p-a,d)/dot(d,d));
  reached=mix(reached,1.0,smoothstep(0.90,1.0,progress));
  float bit=side*step(0.5,reached);
  paneKey+=bit*exp2(float(i));paneParity+=bit;
 }
 vec2 shear=PaneOffset(paneKey,paneParity)*uMaterial._Fracture;
 vec2 safe=1.5/size;
 vec2 sceneUv=clamp(screen+(shear+freshWarp+chargeWarp)/scale+jitter,safe,1.0-safe);
 vec2 chroma=(freshWarp*0.34+chargeWarp*0.22)/scale;
 vec3 rgb=vec3(texture(_Grab_PMJudgmentScene,clamp(sceneUv+chroma,safe,1.0-safe)).r,
  texture(_Grab_PMJudgmentScene,sceneUv).g,
  texture(_Grab_PMJudgmentScene,clamp(sceneUv-chroma,safe,1.0-safe)).b);
 rgb+=(vec3(0.08,0.35,1.0)*flame*1.9+vec3(0.60,0.88,1.0)*flameCore*1.2
  +vec3(0.08,0.20,0.55)*wave*0.35)*strength;
 float luma=dot(rgb,vec3(0.2126,0.7152,0.0722));
 rgb=mix(rgb,vec3(luma),uMaterial._Desaturate)*(1.0-uMaterial._Darken);
 float fade=uMaterial._ImpactAge<0.0?1.0:1.0-smoothstep(0.0,0.13,uMaterial._ImpactAge);
 rgb+=((vec3(0.65,0.76,1.0)*glow)+(vec3(0.91,0.97,1.0)*core*0.92)+vec3(head))*fade;
 float flash=uMaterial._ImpactAge>=0.0?exp(-uMaterial._ImpactAge/0.035)*0.12:0.0;
 outColor=vec4(rgb+vec3(flash),1.0);
}
