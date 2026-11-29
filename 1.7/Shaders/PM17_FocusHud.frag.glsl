#version 450
layout(location=1) in vec2 vUv;
layout(location=0) in vec4 vColor;
layout(location=0) out vec4 outColor;
layout(set=2,binding=0) uniform MaterialUniforms {
    vec4 _Vitals; // @default = vec4(1,1,0,0)
    vec4 _Spirit; // @default = vec4(0,0,-1,0)
    vec4 _Recovery; // @default = vec4(1,1,0,0)
    float _Clock; // @default = 0.0
} uMaterial;
const vec3 gold=vec3(.62,.60,.43);
vec4 ink=vec4(0);
float aa;
float segment(vec2 p,vec2 a,vec2 b){vec2 d=b-a;return length(p-a-d*clamp(dot(p-a,d)/dot(d,d),0.,1.));}
float stroke(float d,float w){return 1.-smoothstep(w-aa,w+aa,d);}
void over(vec3 rgb,float a){a=clamp(a,0.,1.);ink.rgb=rgb*a+ink.rgb*(1.-a);ink.a=a+ink.a*(1.-a);}
void line(vec2 p,vec2 a,vec2 b,vec3 rgb,float alpha){over(rgb,stroke(segment(p,a,b),.55)*alpha);}
float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float noise(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1)),f.x),f.y);}
void ornament(vec2 p,float y,bool vital){
    vec2 q=p-vec2(25,y);
    float shape=vital?abs(length(q)-6.):abs(abs(q.x)+abs(q.y)-6.);
    over(gold,stroke(shape,.65)*.85);
    over(vital?vec3(.36,.80,.37):gold,stroke(length(q),1.6)*.9);
    for(int i=0;i<4;i++){
        float a=float(i)*1.5707963;vec2 d=vec2(cos(a),sin(a));
        line(q,d*9.,d*11.5,gold,.7);
    }
    line(p,vec2(1,y+2),vec2(8,y),gold,.65);
    line(p,vec2(8,y),vec2(12,y+2),gold,.65);
    line(p,vec2(12,y+2),vec2(16,y),gold,.65);
}
void track(vec2 p,float y){
    line(p,vec2(41,y),vec2(418,y),vec3(.025,.03,.025),.9);
    line(p,vec2(41,y),vec2(418,y),gold,.36);
    line(p,vec2(415,y-4),vec2(419,y),gold,.7);
    line(p,vec2(419,y),vec2(415,y+4),gold,.7);
    line(p,vec2(422,y-7),vec2(422,y+7),gold,.6);
    line(p,vec2(419,y),vec2(426,y),gold,.7);
}
float wave(float x,float t){
    // Broad travelling folds and a small faster ripple; no danger/attack prediction.
    float breathe=.7+.3*sin(t*2.7);
    return sin(x*3.14159265)*(sin(x*15.-t*4.2)*2.1+sin(x*29.+t*2.3)*.8)*breathe;
}
void ribbon(vec2 p,float amount,vec3 rgb){
    if(amount<=0.)return;
    float t=uMaterial._Clock,x=clamp((p.x-41.)/371.,0.,1.);
    float end=41.+371.*amount;
    float live=step(41.,p.x)*(1.-smoothstep(end-aa,end+aa,p.x));
    float hit=uMaterial._Vitals.z,heal=uMaterial._Vitals.w;
    float y=24.+wave(x,t)*(1.+hit*.8)+sin(x*58.-t*29.)*hit*1.7*sin(x*3.14159265);
    float swell=pow(.5+.5*sin(x*24.-t*4.8),5.)*2.6;
    float width=.95+swell*sin(x*3.14159265);
    float d=abs(p.y-y);
    over(vec3(.015,.025,.02),exp(-d*d/30.)*live*.65);
    over(rgb,exp(-d*d/36.)*live*(.16+hit*.12+heal*.12));
    // Cyan is composited last: shield depletion reveals the underlying green HP.
    over(rgb,stroke(d,width)*live*.98);
    float filament=abs(p.y-y+width*.55);
    over(mix(rgb,vec3(1),.52),stroke(filament,.35)*live*.8);
    float tipY=24.+wave(amount,t)*(1.+hit*.8)+sin(amount*58.-t*29.)*hit*1.7*sin(amount*3.14159265);
    vec2 tip=p-vec2(end,tipY);
    over(rgb,exp(-dot(tip/vec2(5.,12.),tip/vec2(5.,12.)))*.25);
    over(mix(rgb,vec3(1),.45),exp(-abs(tip.x)*1.4)*max(0.,1.-abs(tip.y)/10.));
}
vec3 gradeColor(float g){return g<.5?gold:g<1.5?vec3(.87,.93,.94):g<2.5?vec3(1.,.86,.16):vec3(1.,.18,.26);}
void sword(vec2 p){
    float grade=uMaterial._Spirit.y,amount=clamp(uMaterial._Spirit.x,0.,1.);
    vec3 rgb=gradeColor(grade);
    vec2 q=p-vec2(48,88);
    // Flat spine, curved point, narrow guard and wrapped grip.
    float blade=max(max(-q.x,q.x-209.),max(-q.y-5.,q.y-5.+6.*pow(clamp((q.x-191.)/18.,0.,1.),2.)));
    over(vec3(.025,.03,.025),stroke(blade,1.3)*.85);
    over(rgb,exp(-max(blade,0.)/3.)*(grade<.5?.04:.20));
    over(rgb,stroke(abs(blade),.65)*.9);
    float fill=step(0.,q.x)*step(q.x,207.*amount)*(1.-smoothstep(-1.8,-.9,blade));
    float grain=noise(q*vec2(.45,.7)+vec2(-uMaterial._Clock*5.,uMaterial._Clock*2.));
    vec3 body=grade<2.5?mix(vec3(.36,.39,.36),vec3(.89,.93,.88),grain):mix(rgb*.45,rgb,grain);
    over(body,fill*.98);
    float flow=abs(q.y-1.8*sin(q.x*.065-uMaterial._Clock*4.));
    over(mix(rgb,vec3(1),.5),exp(-flow*1.7)*fill*(grade>2.5?.9:.18));
    float end=207.*amount;
    over(mix(rgb,vec3(1),.6),exp(-abs(q.x-end)*1.2)*stroke(abs(q.y),4.)*step(.001,amount)*(.7+uMaterial._Spirit.w*.3));
    line(p,vec2(41,80),vec2(41,96),gold,1.);
    line(p,vec2(45,78),vec2(45,97),gold,.9);
    line(p,vec2(41,80),vec2(47,77),gold,.8);
    line(p,vec2(16,88),vec2(40,88),gold,.85);
    over(gold,stroke(abs(length(p-vec2(12,88))-3.),.55)*.8);
    for(int i=0;i<3;i++)line(p,vec2(22+float(i)*5.,85),vec2(26+float(i)*5.,91),gold,.6);
}
void main(){
    vec2 p=vec2(vUv.x,1.-vUv.y)*vec2(440,120);
    aa=max(.45,fwidth(p.x)*.6);
    // Local shadows only; no opaque window panel.
    track(p,24.);ornament(p,24.,true);
    if(uMaterial._Recovery.y>uMaterial._Recovery.x){
        float start=41.+371.*uMaterial._Recovery.x,end=41.+371.*uMaterial._Recovery.y;
        float d=segment(p,vec2(start,24),vec2(end,24));
        over(vec3(.98,.12,.09),exp(-d*d/18.)*.28);
        over(vec3(.95,.20,.16),stroke(d,1.6)*.92);
    }
    ribbon(p,clamp(uMaterial._Vitals.x,0.,1.),vec3(.23,.96,.32));
    ribbon(p,clamp(uMaterial._Vitals.y,0.,1.),vec3(.08,.83,.96));
    track(p,49.);ornament(p,49.,false); // Stamina reserved, empty.
    if(uMaterial._Spirit.z>=0.){
        float fill=clamp(uMaterial._Spirit.z,0.,1.);
        line(p,vec2(42,66),vec2(178,66),gold,.3);
        over(vec3(.72,.82,.86),stroke(segment(p,vec2(42,66),vec2(42.+136.*max(.001,fill),66)),1.3)*step(.001,fill));
    }
    sword(p);
    outColor=vec4(ink.rgb/max(ink.a,.0001),ink.a)*vColor;
}
