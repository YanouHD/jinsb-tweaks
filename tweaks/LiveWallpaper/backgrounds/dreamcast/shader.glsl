// Pale clouds above still water, and the rings left by a drop. A new drop falls on the way to the Home Screen.
float fbm(vec2 p,float z){float s=0.,a=.6;for(int i=0;i<4;i++){s+=a*gn(vec3(p,z));p=rot(.5)*p*2.05+2.3;z+=3.1;a*=.5;}return s;}
float ring(float r,float at,float w){float d=(r-at)/w;return -d*exp(-d*d);}               // slope of one round wave
void main(){
  vec2 u=scr();float yc=-.36,x=u.x,y=u.y;
  vec3 c=mix(A,C,smoothstep(-.72,-.02,y));c=mix(c,mix(C,D,.45),smoothstep(-.10,.34,y));c=mix(c,D,smoothstep(.20,.62,y));
  vec2 q=vec2(x*1.25,y*2.1);q+=.35*vec2(fbm(q*.9+T*.010,T*.018),fbm(q*.9+9.,T*.018));float n=fbm(q*1.5+vec2(T*.014,0.),T*.02),sky=smoothstep(.02,.42,y);
  c=mix(c,mix(B,C,.45),sky*.72*smoothstep(-.02,.34,n));c=mix(c,mix(D,vec3(1.),.25),sky*.85*smoothstep(-.02,.30,-n));          // folds of blue and white in the clouds
  vec2 w=vec2(x,(y-yc)/.235)*1.72;w+=.17*vec2(fbm(w*1.3,T*.05),fbm(w*1.3+5.,T*.05));float r=length(w),th=w.y/(r+.05),fade=smoothstep(.16,-.06,y-yc-.16)*smoothstep(1.75,.9,r);
  float beat=T*.11,ph=fract(beat),s=ring(r,1.02+.05*sin(T*.31),.15)*.62+ring(r,.52+.03*sin(T*.43),.16)*.28;                                  // the lasting rings
  s+=ring(r,ph*1.9,.13+.10*ph)*1.1*(1.-ph)*smoothstep(0.,.08,ph)+ring(r,Z*1.55,.17)*2.1*abs(H);                                             // the travelling ones
  float side=.55+.75*abs(w.x)/(r+.05),k=-s*th*1.35,blur=fbm(vec2(w.x*1.5,w.y*2.6)+T*.02,T*.06+6.);
  float white=max(k,0.)*.85+1.05*exp(-pow((abs(w.x)-.40+.22*w.y)/.21,2.)-pow((w.y+.10)/.36,2.))*(.70+1.3*blur),blue=max(-k,0.)*1.25+1.9*smoothstep(.42,.05,abs(w.x)-.42*(w.y-.05))*smoothstep(.36,.20,w.y)*smoothstep(-.42,.10,w.y)*(.85+.7*blur);
  c=mix(c,B,clamp(blue*side*.62,0.,.80)*fade);c=mix(c,mix(D,vec3(1.),.45),clamp(white*(.9+.6*blur),0.,.86)*fade);
  float lip=exp(-pow((w.y-.30+.02+.16*w.x*w.x)/.055,2.))*exp(-pow(w.x/.42,2.));c=mix(c,vec3(1.),lip*.80);                               // the bright far edge of the hollow
  c=mix(c,mix(B,C,.55),.20*smoothstep(.05,.35,blur)*smoothstep(.1,-.25,y));
  done(c*mix(.74,.98,Z));
}
