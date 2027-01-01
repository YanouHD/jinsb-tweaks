// Curtains of light in perspective, above a lake. They spread and brighten on the Home Screen.
vec3 glow(vec2 p){
  vec3 rd=normalize(vec3(p.x,p.y+.10,1.05)),c=vec3(0.);float s=h33(vec3(gl_FragCoord.xy,1.)).x;
  for(int i=0;i<13;i++){                                          // thirteen slices of altitude, from the green base to the purple top
    float a=(float(i)+s)/13.,t=(1.+a*mix(.55,1.05,Z))/(rd.y+.22);vec2 q=vec2(rd.x,rd.z)*t;
    float bend=gn(vec3(q*.42,T*.045)),k=abs(gn(vec3(q.x*.62+bend*1.5,q.y*.85+bend*.9,T*.06+3.))+.10*sin(q.x*2.1+T*.13)),ray=.62+.55*gn(vec3(q*3.6,T*.30));
    c+=mix(mix(B,C,smoothstep(.30,.70,a)),D,smoothstep(.55,1.,a))*(1.25-.5*a)*exp(-k*mix(24.,18.,Z))*ray*exp(-a*1.25)*smoothstep(0.,.07,a);
  }
  c=1.-exp(-c*mix(.36,.64,Z));return c*smoothstep(-.02,.22,p.y)*smoothstep(1.35,.5,p.y);
}
vec3 stars(vec2 p){vec3 c=vec3(0.);for(int i=0;i<2;i++){float f=float(i);vec2 q=p*(26.+24.*f);vec3 h=h33(vec3(floor(q),4.+f));c+=D*step(.84,h.x)*smoothstep(.10,0.,length(fract(q)-.5-(h.yz-.5)*.7))*(.5+.5*sin(T*(1.+2.*h.y)+h.z*30.))*(.9-.4*f);}return mix(c,vec3(dot(c,vec3(.5))),.6);}
void main(){
  vec2 u=scr();float lake=-.34;vec2 p=vec2(u.x,u.y-lake);bool up=p.y>0.;float d=-p.y;
  if(!up){float k=.006+.05*d;p=vec2(u.x+k*gn(vec3(u.x*7.,d*60./(1.+d*3.),T*.5)),d*1.05+k*1.6*gn(vec3(u.x*5.,d*85./(1.+d*4.),T*.7)));}
  float a=.060+.11*abs(gn(vec3(p.x*1.9+4.,0.,0.)))+.05*gn(vec3(p.x*6.,2.,0.))+.014*gn(vec3(p.x*24.,2.,0.)),b=.016+.014*gn(vec3(p.x*9.,7.,0.))+.016*max(0.,gn(vec3(p.x*85.,1.,0.)))+.010*gn(vec3(p.x*40.,4.,0.)),e=.0022;
  vec3 g3=glow(p),sky=mix(A*1.7+B*.05,A*.40,smoothstep(0.,.95,p.y))+stars(p)*smoothstep(.05,.3,p.y)+g3;
  vec3 c=mix(sky,A*.55+C*.045+g3*.05,smoothstep(e,-e,p.y-a));c=mix(c,A*.16,smoothstep(e,-e,p.y-b));
  if(!up)c=c*mix(.72,.26,smoothstep(0.,.42,d))+A*.14+B*.035*exp(-d*30.);
  done(c);
}
