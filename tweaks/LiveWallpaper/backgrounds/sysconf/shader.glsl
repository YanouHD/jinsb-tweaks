// Twelve rods of glass set like a clock: as on the console, the lit one is the current hour. Lights circle in the middle, glass cubes tumble in front.
// The clock lies back on the lock screen, and turns to face you on the way to the Home Screen.
const float FAR=3.;                               // from the camera to the clock; 1 = radius of the clock
vec4 cube(vec3 ro,vec3 rd,vec3 at,float s,vec3 w,float px,float blue,vec3 back){
  mat2 a=rot(w.x),b=rot(w.y),k=rot(w.z);vec3 p=ro-at,d=rd;
  p.xy=k*p.xy;d.xy=k*d.xy;p.xz=a*p.xz;d.xz=a*d.xz;p.yz=b*p.yz;d.yz=b*d.yz;
  vec3 i=1./d,e=abs(i)*s,n=-p*i,t1=n-e,t2=n+e;float tn=max(max(t1.x,t1.y),t1.z),tf=min(min(t2.x,t2.y),t2.z),h=tf-tn;if(h<0.)return vec4(0.);
  vec3 f=step(vec3(tn),t1),q=p+d*tn,g2=d+.50*q/s*(1.-f)*length(d)*.62;                          // the glass spreads the view: the far face looks smaller
  vec3 j=1./g2,o2=(abs(j)*s-q*j)+f*1e-4;o2=mix(o2,abs(2.*s*j),f);float tb=dot(o2,f);vec3 o3=o2+f*1e3;float ts=min(min(o3.x,o3.y),o3.z),t=min(tb,ts);vec3 x=step(o3,vec3(ts)),r=(q+g2*t)/s;
  vec3 ai=abs(i);float cov=clamp(h*FAR/(px*max(tn*dot(f,ai),tf*dot(step(t2,vec3(tf)),ai))),0.,1.),through=clamp(.5+(ts-tb)*FAR/(tn*px*1.3*max(dot(x,abs(j)),dot(f,abs(j)))),0.,1.);      // both are shares of the pixel, so that edges have no steps
  vec3 nr=x*sign(g2);nr.yz=nr.yz*b;nr.xz=nr.xz*a;nr.xy=nr.xy*k;           // back to the camera's axes
  float li=pow(.5+.5*dot(nr,normalize(vec3(.35,.80,-.50))),1.6),gr=gn(vec3(r.xy*2.+r.z,w.z*3.))*.5+gn(vec3(r.yz*7.,r.x*7.))*.25;
  vec3 tint=mix(mix(A*1.9,D,.38),mix(B,C,.55)*vec3(.75,1.15,1.45),blue),side=tint*(.34+1.0*li)*(1.+gr*.7)+D*.75*pow(li,5.),deep=back*mix(.42,.25,blue)+tint*mix(.20,.50,blue)*(1.+gr);
  vec3 c=mix(side,deep,through);vec3 z=abs(q)/s*(1.-f);float rim=smoothstep(1.-px*2.8/s,1.-px*.9/s,max(z.x,max(z.y,z.z)));
  vec3 y=abs(r)*(1.-mix(x,f,step(.5,through)));float in_=smoothstep(.955,1.,max(y.x,max(y.y,y.z)));c=mix(c+tint*in_*.22,mix(tint*(.55+.6*li),D,.35)*.95,rim*.72);      // the rim also hides the break of the view between two faces
  return vec4(c,mix(.90,.82,through)*cov);
}
void main(){
  vec2 u=scr();float big=mix(.43,.49,Z);vec2 v=(u-vec2(.045,0.))/big;float px=1./(min(R.x,R.y)*big*S),l=length(v*vec2(1.,.92));
  float smoke=gn(vec3(u*2.2,T*.03))+.5*gn(vec3(u*5.+3.,T*.04))+.22*gn(vec3(u*vec2(30.,38.),2.));
  vec3 c=A*(1.+.34*smoke)*mix(.10,1.,smoothstep(.12,1.30,l+.16*smoke));
  // the clock
  vec3 ro=vec3(0.,0.,-FAR),rd=vec3(v/FAR,1.),p=ro,d=rd;mat2 tx=rot(mix(.82,.24,Z)+.34*sin(T*.19)),ty=rot(.42*sin(T*.143+1.));
  p.yz=tx*p.yz;d.yz=tx*d.yz;p.xz=ty*p.xz;d.xz=ty*d.xz;
  float now=floor(hour),next=smoothstep(.998,1.,fract(hour)),L=length(d);vec3 glow=vec3(0.);
  for(int i=0;i<12;i++){
    float f=float(i),a=1.5708-f*.5235988,ca=cos(a),sa=sin(a);vec3 q=vec3(ca*p.x+sa*p.y,ca*p.y-sa*p.x,p.z),e=vec3(ca*d.x+sa*d.y,ca*d.y-sa*d.x,d.z);
    vec4 O=vec4(q.x-.735,q.z,.866*q.y+.5*q.z,.5*q.z-.866*q.y),E=vec4(e.x,e.z,.866*e.y+.5*e.z,.5*e.z-.866*e.y),k=1./E,w=abs(k)*vec4(.265,.052,.052,.052),t1=-O*k-w,t2=-O*k+w;
    float tn=max(max(t1.x,t1.y),max(t1.z,t1.w)),tf=min(min(t2.x,t2.y),min(t2.z,t2.w)),h=tf-tn;if(h<-.35)continue;
    float lit=(1.-next)*step(abs(f-now),.5)+next*step(abs(f-mod(now+1.,12.)),.5);vec3 g2=q+e*(tn+tf)*.5;
    float in_=smoothstep(-.022,.045,h),across=abs(g2.y)/.060,end=smoothstep(.240,.266,abs(g2.x-.735));
    vec3 s=mix(B*.62,mix(B,C,.62),smoothstep(.30,.72,across)*.85)*(1.+.5*gn(vec3(g2.x*7.,f*3.,g2.y*16.)));s+=mix(C,D,.5)*end*.42+C*.20*smoothstep(.72,1.,across);
    s=mix(s,mix(C,D,.80)*(1.02-.20*across+.12*end),lit*.94);c=mix(c,s,in_*mix(.70,.97,lit));
    float near_=exp(min(h,0.)*16.)*(1.-in_);glow+=near_*(B*.20+lit*C*.55);
  }
  c+=glow;
  // the lights, and their threads in the plane of the clock
  float t0=-p.z/d.z;vec2 q=(p+d*t0).xy;float r=length(q),an=atan(q.y,q.x),turn=T*.55+Z*1.2;
  if(r<.9)for(int i=0;i<7;i++){
    float f=float(i),a=-turn-f*.72-.12*sin(T*.4+f*2.),rad=.345+.035*sin(T*.31+f*1.9);vec3 o_=vec3(cos(a)*rad,sin(a)*rad,.07*sin(T*.37+f*2.3));
    float m=length(cross(d,o_-p))/L,tail=mod(an-a,6.28319);c+=D*1.1*exp(-pow(m/.021,2.))+mix(C,D,.45)*.42*exp(-pow(m/.048,2.))+mix(B,C,.4)*.34*exp(-m/.075);
    c+=mix(B,C,.45)*.40*exp(-pow((r-rad)/.010,2.))*exp(-tail*1.7)*step(.02,tail);
  }
  // the cubes, on the left as in the menu; the blue one is the chosen one, and changes now and then
  float pick=mod(T/18.,5.),from=floor(pick),pass=smoothstep(.90,1.,fract(pick));
  for(int i=0;i<5;i++){
    float f=float(i);vec2 at=i==0?vec2(-.30,.66):i==1?vec2(-.80,.33):i==2?vec2(-.25,.03):i==3?vec2(-.77,-.29):vec2(-.31,-.62);at+=.022*vec2(sin(T*.23+f*2.),cos(T*.19+f*1.3));
    if(length(v-at)>.34)continue;float blue=(1.-pass)*step(abs(f-from),.5)+pass*step(abs(f-mod(from+1.,5.)),.5);
    vec3 w=vec3(.42*sin(T*.17+f*1.7)+(1.-Z)*(.9+.2*f),.40*sin(T*.13+f*2.6+1.)-(1.-Z)*.5,.35*sin(T*.11+f*1.1)+f*.4-.5);
    vec4 k=cube(ro,rd,vec3(at*(FAR-.45)/FAR,-.45),.118,w,px,blue,c);c=mix(c,k.rgb,k.a);
  }
  done(c*mix(.70,1.,Z));
}
