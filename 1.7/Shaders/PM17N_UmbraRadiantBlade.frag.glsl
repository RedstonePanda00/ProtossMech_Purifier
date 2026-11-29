#version 450
layout(location = 0) in vec4 tint;
layout(location = 1) in vec4 profile;
layout(location = 2) in vec3 volumePosition;
layout(location = 3) in vec3 localPoint;
layout(location = 4) in vec3 localRay;
layout(location = 5) in vec4 dimensions;
layout(location = 0) out vec4 outColor;

vec3 energyColor(float along) {
    vec3 middle=vec3(.62,.72,1.0);
    return along<.45?mix(vec3(.30,.16,1.0),middle,smoothstep(0.0,.45,along))
        :mix(middle,vec3(1.0,.70,.10),smoothstep(.45,1.0,along));
}

float gradient(ivec3 cell,vec3 offset) {
    uvec3 v=uvec3(cell);
    uint h=(v.x*1597334677u)^(v.y*3812015801u)^(v.z*2798796415u);
    h^=h>>16; h*=2246822519u; h^=h>>13;
    vec3 g=vec3(float(h&1u),float((h>>1)&1u),float((h>>2)&1u))*2.0-1.0;
    g[int((h>>3)%3u)]=0.0;
    return dot(g,offset)*.707107;
}
float noise(vec3 p) {
    ivec3 i=ivec3(floor(p)); vec3 f=fract(p);
    vec3 s=f*f*f*(f*(f*6.0-15.0)+10.0);
    float n=mix(mix(mix(gradient(i,f),gradient(i+ivec3(1,0,0),f-vec3(1,0,0)),s.x),
                    mix(gradient(i+ivec3(0,1,0),f-vec3(0,1,0)),gradient(i+ivec3(1,1,0),f-vec3(1,1,0)),s.x),s.y),
                mix(mix(gradient(i+ivec3(0,0,1),f-vec3(0,0,1)),gradient(i+ivec3(1,0,1),f-vec3(1,0,1)),s.x),
                    mix(gradient(i+ivec3(0,1,1),f-vec3(0,1,1)),gradient(i+ivec3(1,1,1),f-vec3(1,1,1)),s.x),s.y),s.z);
    return clamp(.5+n*1.25,0.0,1.0);
}
// Density, temperature and halo are independent fields.
vec3 gasAt(vec3 q) {
    float clock=profile.w;
    if(profile.z<10.5) {
        float u=(q.x+.87)/1.81,width=dimensions.w;
        vec3 p=q*dimensions.xyz;
        float center=floor(u*59.0),core=0.0,halo=0.0;
        float tipFlow=noise(vec3(u*20.0-clock*11.0,p.y*4.0,p.z*4.0));
        // Sixty overlapping axial lobes; only the nine with nonzero local support are evaluated.
        for(int j=-4;j<=4;j++) {
            float layer=center+float(j);
            if(layer<0.0||layer>59.0) continue;
            float along=layer/59.0,dx=u-along;
            float longitudinal=1.0-smoothstep(.018,.060,abs(dx));
            float pulse=.88+.12*sin(layer*.75-clock*24.0);
            float jitter=(1.0-along)*width;
            vec2 shift=vec2(sin(layer*.71-clock*17.0),cos(layer*.53-clock*13.0))*jitter*.48;
            vec2 tilt=vec2(sin(layer*.87-clock*11.0),cos(layer*.64-clock*9.0))*jitter*dx*16.0;
            float radius=width*(1.80-.35*along)*pulse*(1.0+smoothstep(.70,1.0,along)*(tipFlow-.5)*.5);
            float radial=length(p.yz-shift-tilt)/max(.001,radius);
            core+=exp(-radial*radial*2.7)*longitudinal;
            halo+=exp(-radial*radial*.31)*longitudinal;
        }
        float tipEnd=.985+(tipFlow-.5)*.07;
        float axial=smoothstep(0.0,.025,u)*(1.0-smoothstep(tipEnd-.06,tipEnd+.02,u));
        return vec3(core*.30*axial,.97,halo*.13*axial);
    }
    if(profile.z<11.5) {
        float r=length(q.xy)*1.35,theta=atan(q.y,q.x),halfArc=dimensions.w;
        float phase=clamp((theta+halfArc)/(2.0*halfArc),0.0,1.0);
        float angular=pow(max(0.0,sin(phase*3.14159265)),.65)*(.30+.70*phase);
        angular*=1.0-smoothstep(halfArc-.10,halfArc+.04,abs(theta));
        float warp=noise(vec3(theta*3.1-clock*2.0,r*6.0,q.z*5.0));
        float streak=noise(vec3(theta*10.0-clock*4.0,r*3.5,q.z*3.0));
        float center=.63+.06*sin(theta*1.3)+(warp-.5)*.025;
        float radial=(r-center)/(.23+.035*phase);
        float thickness=q.z/(.033+.018*warp);
        float smear=exp(-radial*radial*1.6-thickness*thickness*2.0)*angular;
        float fringe=exp(-radial*radial*.65-thickness*thickness*.23)*angular;
        float age=max(0.0,profile.x);
        float brightness=(1.0-pow(.5,age*60.0))*pow(.8,max(0.0,age-.10)*60.0);
        float breakup=.80+.20*smoothstep(.18,.80,streak);
        float heat=.59+.39*brightness*sqrt(smear);
        return vec3(smear*breakup*brightness*.90,heat,fringe*brightness*.48);
    }
    if(profile.z>13.5) {
        float r=length(q);
        return vec3(exp(-r*r*18.0),.98,exp(-r*r*4.0)*.35);
    }
    if(profile.z>12.5) {
        float flow=noise(vec3(q.x*2.5-profile.w*8.0,q.y*3.0,q.z*3.0));
        q.yz+=(flow-.5)*.16;
        float t=clamp((q.x+1.0)*.5,0.0,1.0);
        float width=.62*sqrt(t)*pow(1.0-t,.75);
        float axial=smoothstep(0.0,.08,t)*(1.0-smoothstep(.98,1.0,t));
        float beam=max(0.0,1.0-length(q.yz)/max(.001,width))*axial;
        float halo=exp(-dot(q.yz,q.yz)/max(.003,width*width*4.0))*axial*.20;
        return vec3(beam,.84+.15*flow,halo);
    }
    vec3 flow=vec3(q.x*2.1-profile.w*6.0,q.y*2.8,q.z*2.8);
    float roll=noise(flow*.6),n=noise(flow+roll),fine=noise(flow*2.0+n);
    q+=(vec3(roll,n,fine)-.5)*.85;
    float boundary=1.0-smoothstep(.42,1.0,length(q));
    float fuel=n*.72+fine*.28;
    float density=smoothstep(.46,.73,fuel)*boundary;
    return vec3(density,clamp(.49+.43*roll+.32*(n-.5),0.0,1.0),density*.20);
}
void main() {
    if(profile.z<9.5) {
        float radial=1.0-abs(profile.y);
        float alpha=tint.a*smoothstep(0.0,.2,profile.x)*radial*.7;
        outColor=vec4(mix(tint.rgb,vec3(1,.82,.69),radial*.65)*alpha,alpha);
        return;
    }
    vec3 ray=normalize(localRay);
    vec3 safeRay=sign(ray+vec3(1e-8))*max(abs(ray),vec3(1e-6));
    vec3 bounds=vec3(1,1,profile.z<10.5?.60:(profile.z<11.5?.25:1.0));
    vec3 t0=(-bounds-localPoint)/safeRay,t1=(bounds-localPoint)/safeRay;
    vec3 lo=min(t0,t1),hi=max(t0,t1);
    float enter=max(lo.x,max(lo.y,lo.z)),leave=min(hi.x,min(hi.y,hi.z));
    if(leave<=enter) discard;
    float transmission=1.0,halo=0.0;
    vec3 radiance=vec3(0),haloColor=vec3(0);
    float stepSize=(leave-enter)/32.0;
    for(int j=0;j<32;j++) {
        vec3 q=localPoint+ray*(enter+(float(j)+.5)*stepSize);
        vec3 gas=gasAt(q);
        float absorbed=1.0-exp(-gas.x*stepSize*(profile.z<10.5?20.0:(profile.z<11.5?24.0:15.0)));
        float along=profile.z<10.5?clamp((q.x+.87)/1.81,0.0,1.0):clamp(length(q.xy)*1.35,0.0,1.0);
        vec3 spectrum=profile.z<11.5?energyColor(along):tint.rgb;
        vec3 col=mix(spectrum*.30,spectrum,smoothstep(.18,.59,gas.y));
        col=mix(col,vec3(1.0,.98,.93),smoothstep(.63,.91,gas.y));
        radiance+=transmission*absorbed*col;
        transmission*=1.0-absorbed;
        halo+=gas.z*stepSize;
        haloColor+=spectrum*gas.z*stepSize;
    }
    float glow=min(.34,halo*2.2);
    float opacity=1.0-transmission;
    radiance+=transmission*glow*haloColor/max(halo,.001);
    if((opacity+glow)*tint.a<.003) discard;
    bool light=profile.z<11.5||profile.z>12.5;
    outColor=vec4(radiance*tint.a,light?0.0:opacity*tint.a);
}
