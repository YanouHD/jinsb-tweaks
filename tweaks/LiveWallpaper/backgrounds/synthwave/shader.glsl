// The sun sets behind the mountains on the lock screen, and rises on the Home Screen.
float ridge(float x,float f){return gn(vec3(x,f,0.))+.5*gn(vec3(x*2.3,f,1.))+.22*gn(vec3(x*5.1,f,2.));}
void main(){
  vec2 u=scr();float hz=-.12,y=u.y-hz,up=mix(-.10,.27,Z);vec3 c;
  if(y>0.){
    c=mix(mix(B,C,mix(.18,.42,Z)),A*.55,smoothstep(0.,mix(.42,.66,Z),y));
    vec2 g2=u*34.;vec3 h=h33(vec3(floor(g2),2.));c+=D*step(.90,h.x)*smoothstep(.13,0.,length(fract(g2)-.5-(h.yz-.5)*.6))*smoothstep(mix(.02,.22,Z),.5,y)*(.55+.45*sin(T*1.6+h.y*40.))*mix(1.,.65,Z);
    vec2 s=u-vec2(0.,hz+up);float l=length(s),k=(s.y+.25)/.5,gap=mix(.62,.05,clamp(k*1.55,0.,1.)),bar=abs(fract(k*8.-T*.10)-.5)*2.,w=fwidth(k*8.)*2.,cut=smoothstep(gap-w,gap+w,bar);
    c+=mix(C,D,.25)*.42*exp(-max(l-.25,0.)*6.5)*(.55+.45*Z);c=mix(c,mix(C,D,smoothstep(0.,.95,k))*1.04,smoothstep(.2515,.2485,l)*cut);
    c+=C*.16*exp(-y*16.)*(.6+.4*sin(u.x*5.+T*.2));                // haze on the horizon
    for(int i=0;i<3;i++){float f=float(i),x=u.x*(4.2-f*1.1)+f*9.+4.,m=.035+(.20-.05*f)*abs(ridge(x,f))*smoothstep(.0,.42,abs(u.x)+.10*f);float d=y-m,a=fwidth(y)*1.2;
      vec3 r=mix(mix(B,C,.35)*.55,A*.38,f*.5);r+=C*.10*smoothstep(-.12,0.,d)*(1.-f*.3);c=mix(c,r,smoothstep(a,-a,d));c+=mix(C,D,.15)*.50*exp(-abs(d)*260.)*(1.-.25*f);}
  }else{
    float z=.16/(-y+.004);vec2 q=vec2(u.x*z*2.6,z*1.6+T*.8+Z*1.5),w=fwidth(q),f=abs(fract(q)-.5);vec2 k=smoothstep(.5-w*1.1-.012,vec2(.5),f)*smoothstep(1.1,.35,w),b=smoothstep(.26,.5,f)*smoothstep(1.,.3,w);float fade=exp(-z*.085);
    c=mix(A*.30,mix(B,C,.25)*.55,exp(y*8.));c+=mix(C,D,.22)*max(k.x,k.y)*fade*.95+C*.20*max(b.x,b.y)*fade;
    float sun=exp(-u.x*u.x*mix(60.,26.,Z)*(1.+y*.6))*exp(y*5.)*(.72+.28*sin(y*(190.+y*130.)+T*2.2+sin(u.x*24.)));c+=mix(C,D,.45)*sun*mix(.16,.50,Z); // reflection of the sun
  }
  done(c);
}
