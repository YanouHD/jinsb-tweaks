// Seven lights that chase one another in the dark, and the thin trails they leave. Gathered on the lock screen, wide apart on the Home Screen.
vec3 orb(float i,float t){                       // the ring tumbles slowly, and each light strays a little from it
  float a=i*.8976+t*.95+.16*sin(t*.53+i*2.1),w=1.+.10*sin(t*.61+i*1.7);vec3 p=vec3(cos(a)*w,sin(a)*w,.16*sin(t*.47+i*2.4));
  p.yz=rot(.72+.50*sin(t*.37))*p.yz;p.xz=rot(.62*sin(t*.31+1.))*p.xz;p.xy=rot(.35*sin(t*.15))*p.xy;return p;
}
void main(){
  vec2 u=scr();float big=mix(.155,.300,Z),t=T*.9+Z*1.4,l=length(u);vec3 c=A;
  c+=B*.16*exp(-pow((l-big*.86)/(big*.62),2.))*(1.+.5*gn(vec3(u*5.,T*.12)));             // the faint blue air around the ring
  if(l<big*1.9+.1)for(int i=0;i<7;i++){
    float f=float(i);vec3 p=orb(f,t);float z=1.+p.z*.30;vec2 o_=p.xy*big*z,v=(orb(f,t+.03).xy-p.xy);v=v/(length(v)+1e-4);
    vec2 d=u-o_;float along=dot(d,v),across=dot(d,vec2(-v.y,v.x)),r=length(vec2(along*(along<0.?.62:1.),across))/z;   // drawn out backwards
    c+=D*exp(-pow(r/.0100,2.))*1.05+mix(C,D,.35)*.50*exp(-pow(r/.0215,2.))+C*.34*exp(-r/.024)+B*.55*exp(-r/.060);
    vec2 q=o_;float best=0.;
    for(int j=1;j<15;j++){float k=float(j)/14.;vec3 e=orb(f,t-k*k*2.5-.03*k);vec2 n=e.xy*big*(1.+e.z*.30),s=n-q,w=u-q;float h=clamp(dot(w,s)/(dot(s,s)+1e-7),0.,1.),m=length(w-s*h);
      best=max(best,(1.-k)*(exp(-pow(m/.0030,2.))*.42+exp(-m/.0100)*.40));q=n;}
    c+=mix(B,C,.38)*best*.85;
  }
  done(c*mix(.88,1.,Z));
}
