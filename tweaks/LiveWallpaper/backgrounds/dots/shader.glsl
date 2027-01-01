// A sea of dots: it breathes on the lock screen, and rises on the Home Screen.
float wave(vec2 p){return (.50*sin(p.x*.55+T*.45+.5*sin(p.y*.4))+.42*sin(p.y*.8-T*.55+.6*sin(p.x*.3))+.55*gn(vec3(p*.34,T*.13)))*mix(.35,1.05,Z);}
void main(){
  vec2 u=scr();float y=u.y-.30;vec3 c=mix(A*.45,A*1.25+B*.30,exp(-abs(y)*4.2))+C*.13*exp(-y*y*60.)*(.7+.3*Z),ro=vec3(T*.28,mix(3.5,2.7,Z),T*.34),rd=normalize(vec3(u,1.05));rd.yz=rot(.34+.08*(1.-Z))*rd.yz;
  if(rd.y<-.015){
    float t=-ro.y/rd.y;for(int i=0;i<6;i++){vec3 p=ro+rd*t;t+=(wave(p.xz)*.8-p.y)/rd.y*.55;}
    vec2 g2=(ro+rd*t).xz,q=g2*3.1,id=floor(q)+.5,d=q-id;float far=ro.y/-rd.y,px=far*3.1/(R.y*.72)*1.3,h=wave(id/3.1),e=clamp(.46+h*.46,0.,1.),fog=exp(-far*.085),r=.085+.20*e*e;
    d.y*=mix(1.,.72,smoothstep(3.,12.,far));float l=length(d),k=smoothstep(r+px,r-px,l)*min(1.,r*r*9./(px*px+.02)),s=exp(-l*l*11.)*e*e;
    vec3 b=pal(.30+.70*e);c+=(b*(k*1.35+s*.34)+D*k*smoothstep(.72,1.,e)*.25)*fog*smoothstep(.0,.10,-rd.y)*mix(.85,1.,Z);
  }
  done(c);
}
