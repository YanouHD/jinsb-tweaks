// The sky seen from below: a layer of clouds in perspective, lit by comparing the thickness towards the light.
float fb(vec3 p,int n){float s=0.,a=.56;for(int i=0;i<n;i++){s+=a*gn(p);p.xy=rot(.62)*p.xy*2.03+3.1;p.z=p.z*1.3+1.7;a*=.52;}return s;}

// The clouds close in on the lock screen; on the way home they open up, and a shooting star goes by.
vec3 stars(vec2 p,float n,float cut){vec2 q=p*n;vec3 h=h33(vec3(floor(q),n));float s=(h.x-cut)/(1.-cut);if(s<0.)return vec3(0.);return mix(D,mix(C,D,.45)*1.1,h.y)*(.25+.75*s*s)*smoothstep(.05+.09*s,0.,length(fract(q)-.5-(h.yz-.5)*.7))*(.72+.28*sin(T*(1.+3.*h.z)+h.y*40.));}
void main(){
  vec2 u=scr();float k=mix(1.5,1.28,Z)/(u.y+1.28);vec2 q=vec2(u.x*k,k*1.5)*1.45+vec2(T*.013,T*.008)+9.;vec3 w=vec3(q,T*.018);q+=.22*vec2(gn(w*1.3),gn(w*1.3+7.));w.xy=q;
  float n=fb(w*1.15,5),open=mix(-.12,.13,Z),d=smoothstep(open,open+.38,n+.12*gn(w*.45+5.));vec2 mo=vec2(.20,.42),l=normalize(mo-u+1e-4);float m=fb(vec3(q+l*.12,w.z)*1.15,3),r=length(u-mo);
  vec3 c=mix(B*1.05,A,smoothstep(-.75,.45,u.y));vec2 s=rot(T*.0018)*(u+vec2(0.,.9));vec2 b=rot(.62)*u;float band=exp(-b.x*b.x*16.),dust=gn(vec3(b*vec2(5.,2.6),2.))+.5*gn(vec3(b*vec2(11.,6.),5.));
  c+=mix(B,C,.6)*band*max(0.,.42+.75*dust)*1.05;c+=stars(s,19.,.76)*1.6+stars(s,44.,.74)*.85+stars(s,80.,.72-.25*band)*.55;
  float disc=smoothstep(.0735,.0705,r);vec2 f=(u-mo)/.072;float z=sqrt(max(0.,1.-dot(f,f))),sea=smoothstep(.0,.42,gn(vec3(f*1.5+2.,3.))+.35*gn(vec3(f*4.,1.)));
  c=mix(c,D*(.74+.26*z)*(1.-.26*sea),disc);c+=mix(C,D,.45)*(.26*exp(-max(r-.07,0.)*17.)+.10*exp(-r*3.2))*(1.-disc);
  vec2 a=mix(vec2(-.62,.66),vec2(.30,.02),smoothstep(.12,.95,Z)),v=normalize(vec2(.92,-.64)),g2=u-a;float x=-dot(g2,v),e=abs(dot(g2,vec2(-v.y,v.x)));c+=D*max(0.,H)*smoothstep(.36,0.,x)*smoothstep(-.004,.006,x)*smoothstep(.0050*(1.-x*2.4)+.0008,0.,e)*1.7;
  float lit=clamp(.45+(n-m)*1.9,0.,1.),near=exp(-r*3.4);vec3 cloud=mix(A*1.1+B*.25,mix(B,C,.75),lit*.55+.12)+mix(C,D,.6)*near*(.16+.95*lit)*(1.-.55*smoothstep(.2,.8,n));
  done(mix(c,cloud,d*mix(.97,.90,near)));
}
