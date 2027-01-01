// Cut-out sheets and their shadows. On the lock screen the sun sets and the moon takes its place; it rises on the Home Screen.
float hill(float x,float f){return .060*sin(x*2.7+f*1.9)+.034*sin(x*5.9+f*4.1)+.012*sin(x*14.3+f*2.3);}
void main(){
  vec2 u=scr();float y=u.y,day=smoothstep(.10,.90,Z),dusk=4.*day*(1.-day),a=1.1/min(R.x,R.y);
  vec3 low=mix(mix(B,C,.22)*.62,mix(C,D,.55),day),top=mix(A*.55,mix(B,C,.30),day),c=mix(low,top,smoothstep(-.12,.72,y));c=mix(c,mix(C,D,.35),dusk*.42*exp(-abs(y-.05)*4.5));
  vec2 g2=u*17.;vec3 h=h33(vec3(floor(g2),2.));vec2 e=rot(h.y*3.)*(fract(g2)-.5-(h.yz-.5)*.5);float st=pow(abs(e.x),.55)+pow(abs(e.y),.55)-.30-.16*h.z;c=mix(c,mix(D,vec3(1.),.45),step(.80,h.x)*smoothstep(.05,-.05,st)*(1.-day)*smoothstep(.08,.3,y)*(.65+.35*sin(T*1.1+h.z*30.))); // cut-out stars
  vec2 su=u-vec2(mix(.20,.10,Z),mix(-.20,.39,Z)),mo=u-vec2(-.17,mix(.43,.98,Z));float l=length(su),m=length(mo);
  for(int i=3;i>0;i--){float f=float(i);c=mix(c,mix(c,D,.15),smoothstep(a,-a,l-.14-.082*f));c=mix(c,mix(c,mix(C,D,.5),.07),smoothstep(a,-a,m-.085-.06*f)*(1.-day));}
  c*=1.-.25*exp(-max(length(su+vec2(-.006,.012))-.14,0.)*70.)*step(.14,l);c=mix(c,mix(D,vec3(1.),.22),smoothstep(a,-a,l-.14));
  float moon=max(m-.085,.070-length(mo-vec2(.042,.022)));c*=1.-.25*exp(-max(moon,0.)*80.)*step(0.,moon)*(1.-day);c=mix(c,mix(D,vec3(1.),.62),smoothstep(a,-a,moon));
  for(int i=0;i<2;i++){float f=float(i),x=fract(u.x*.55+f*.47+T*.0045*(1.+.5*f))-.5;vec2 q=vec2(x/.55,y-.27-.17*f);float d=1.;for(int j=0;j<4;j++){float g3=float(j);d=min(d,length(q-vec2((g3-1.5)*.062,.016*sin(g3*2.1+f)))-.034-.014*sin(g3*1.7+1.));}d=max(d,-(q.y+.014));
    c*=1.-.20*exp(-max(d,0.)*60.)*step(0.,d);c=mix(c,mix(mix(B,C,.35)*.75,mix(D,vec3(1.),.35),day),smoothstep(a,-a,d)*.92);} // paper clouds
  for(int i=0;i<7;i++){float f=float(i),q=(f+1.)/7.,x=u.x*(1.05+q*.55)+f*5.3+T*.010*(1.+f),d=y-mix(.13,-.70,q*mix(.84,1.,Z))-hill(x,f)*(1.+q*.5);
    c*=1.-.46*exp(-max(d,0.)*24.)*step(0.,d);
    vec3 k=mix(mix(mix(B,C,.35)*.66,A*.50,pow(q,.7)),mix(mix(C,D,.30),mix(B,A,.50),pow(q,.85)),day);k=mix(k,mix(C,D,.3),dusk*.16*(1.-q));
    k*=1.+.09*smoothstep(-.30,0.,d)+.045*(h33(vec3(floor(gl_FragCoord.xy*.6),f)).x-.5);k=mix(k,D,mix(.12,.32,day)*smoothstep(-.0065,-.0015,d)); // grain and edge of the paper
    c=mix(c,k,smoothstep(a,-a,d));}
  done(c);
}
