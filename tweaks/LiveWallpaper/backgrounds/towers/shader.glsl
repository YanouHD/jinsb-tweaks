// Pillars of pale stone seen from straight above, over a blue nebula, with dark cubes adrift and coloured lights. The camera plunges on the way home.
float fbm(vec3 p){return gn(p)+.5*gn(p*2.1+3.)+.26*gn(p*4.3+7.)+.13*gn(p*8.9+1.);}
vec3 stone(vec2 p,float s){float n=.5+.55*gn(vec3(p*9.,s))+.40*gn(vec3(p*23.,s+3.));return vec3(.90+.17*n)*vec3(.93,.95,1.06);}
vec4 cube(vec3 ro,vec3 rd,vec3 at,float s,float w){       // a translucent stone cube: both its faces show
  vec3 o_=ro-at,d=rd;mat2 a=rot(w),b=rot(w*.7+1.);o_.xy=a*o_.xy;d.xy=a*d.xy;o_.yz=b*o_.yz;d.yz=b*d.yz;
  vec3 m=1./d,n=m*o_,k=abs(m)*s,t1=-n-k,t2=-n+k;float tn=max(max(t1.x,t1.y),t1.z),tf=min(min(t2.x,t2.y),t2.z);if(tn>tf||tn<0.)return vec4(0.);vec3 am=abs(m);float cov=clamp((tf-tn)*min(R.x,R.y)*S/(1.06*max(tn*dot(step(vec3(tn),t1),am),tf*dot(step(t2,vec3(tf)),am))),0.,1.);
  vec3 q=(o_+d*tn)/s,f=(o_+d*tf)/s,h=step(vec3(tn),t1),g2=step(t2,vec3(tf));vec2 p=h.x>.5?q.yz:h.y>.5?q.xz:q.xy,r=g2.x>.5?f.yz:g2.y>.5?f.xz:f.xy;
  float e=smoothstep(.90,1.,max(abs(p.x),abs(p.y))),e2=smoothstep(.90,1.,max(abs(r.x),abs(r.y))),sh=dot(h,vec3(.55,.75,1.)),n1=.62+.38*gn(vec3(p*2.2,s*9.));
  return vec4(vec3(.155,.165,.190)*(sh*n1*1.5+.30*e+.12*e2),.80*cov);
}
void main(){
  vec2 u=scr();float roll=.22+T*.018+Z*.30,dive=Z*2.6;vec2 v=rot(roll)*u;vec3 ro=vec3(T*.05+3.,T*.03+1.,dive),rd=vec3(v*1.06,1.);float r=length(u);
  float n=fbm(vec3(u*2.3,T*.035)),m=fbm(vec3(u*3.4+n*.8+5.,T*.05));vec3 neb=B*pow(clamp(.50+.85*n+.45*m,0.,1.4),2.)*exp(-dot(u,u)*mix(5.0,3.6,Z))*1.75;
  vec3 c=A+neb;float t0=5.4+dive*.35;vec3 p=ro+rd*t0;vec2 id=floor(p.xy),sg=sign(rd.xy),inv=1./rd.xy,ai=abs(inv);float px=1.06/(min(R.x,R.y)*S),left_=1.;vec3 sum=vec3(0.);      // left_: what the pillars in front do not cover
  for(int i=0;i<34;i++){
    vec3 h=h33(vec3(id,1.));float away=length(id+.5-ro.xy-vec2(.6,.2)),full=.40+.20*gn(vec3(id*.33,2.))+.045*min(away,6.);
    vec2 x=(id+max(sg,0.)-ro.xy)*inv;
    if(h.x<full){
      float top=8.6+5.2*h.y*h.y+1.5*gn(vec3(id*.4,7.)),w=.455;vec2 k=(id+.5-ro.xy)*inv,e=abs(inv)*w,a=k-e,b=k+e;float zt=top-ro.z,s=max(a.x,a.y),f=min(b.x,b.y),t=max(s,zt);
      if(s<f&&t<f&&t>.3){
        vec3 q=ro+rd*t;vec2 l=q.xy-id-.5;float far=exp(-pow(length(rd.xy)/1.02,2.)*.9),lum=mix(.22,1.,smoothstep(.10,.45,h.z))*(.72+.28*h.x/full);float cov=clamp((f-t)/(f*px*(b.x<b.y?ai.x:ai.y)),0.,1.),face=clamp(.5+(zt-s)/(abs(s)*px*(a.x>a.y?ai.x:ai.y)+1e-5),0.,1.);vec3 up=vec3(0.),wall=up;      // share of the pixel, so that edges have no steps
        if(face>0.){float e2=smoothstep(w,w-.03,max(abs(l.x),abs(l.y)));up=mix(C*.75,D,lum*.9)*lum*stone(l+h.xy*7.,h.z*9.)*.97*mix(.78,1.,e2);}
        if(face<1.){bool sx=a.x>a.y;vec2 g2=sx?vec2(l.y,q.z):vec2(l.x,q.z);float deep=max(q.z-top,0.);wall=mix(C,D,.12)*stone(vec2(g2.x,g2.y*.35)+h.xy*5.,h.z*9.+4.)*(sx?.62:.42)*(.45+.55*lum)*exp(-deep*.26);wall+=neb*.85*smoothstep(0.,6.,deep);}
        sum+=left_*cov*(mix(wall,up,face)*far+neb*.10+B*.035);left_*=1.-cov;if(left_<.02)break;}
    }
    if(x.x<x.y)id.x+=sg.x;else id.y+=sg.y;
  }
  c=sum+c*left_;
  for(int i=0;i<4;i++){float f=float(i),a=f*1.571+.75+T*.02;vec4 q=cube(vec3(0.),vec3(v*1.06,1.),vec3(vec2(cos(a),sin(a))*(2.35+.5*sin(f*2.3)),6.6+f*.6-Z*1.1),.52+.10*sin(f*3.),T*.11+f*1.9);c=mix(c,q.rgb*1.15+c*.16+neb*.10,q.a);}
  for(int i=0;i<5;i++){                            // the lights wander in front, each with its thread
    float f=float(i);vec3 k=i==0?vec3(.25,1.,.12):i==1?vec3(1.,.13,.20):i==2?vec3(.42,.22,1.):i==3?vec3(1.,.28,.85):vec3(.25,.45,1.);vec2 q=vec2(0.);float best=0.;
    for(int j=0;j<13;j++){float s=T*.34-float(j)*.055+f*2.7+Z*.5;vec2 e=vec2(.34*sin(s*1.10+f)+.10*sin(s*2.3+f*2.),.46*cos(s*.83+f*1.9)+.10*sin(s*1.9))*(1.+.15*Z);
      if(j==0){float d=length(u-e);c+=k*(.9*exp(-pow(d/.0085,2.))+.38*exp(-d/.014))+D*.75*exp(-pow(d/.0040,2.));}
      else{vec2 g2=e-q,w=u-q;float h=clamp(dot(w,g2)/(dot(g2,g2)+1e-7),0.,1.);best=max(best,exp(-pow(length(w-g2*h)/.0019,2.))*(1.-float(j)/13.));}
      q=e;}
    c+=k*best*.55;
  }
  done(c*mix(.82,1.,Z));
}
