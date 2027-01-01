// The sky seen from below: a layer of clouds in perspective, lit by comparing the thickness towards the light.
float fb(vec3 p,int n){float s=0.,a=.56;for(int i=0;i<n;i++){s+=a*gn(p);p.xy=rot(.62)*p.xy*2.03+3.1;p.z=p.z*1.3+1.7;a*=.52;}return s;}

void main(){
  vec2 u=scr();float k=mix(1.5,1.28,Z)/(u.y+1.28);vec2 q=vec2(u.x*k,k*1.5)*1.25+vec2(T*.016,T*.010);vec3 w=vec3(q,T*.022);
  q+=.22*vec2(gn(w*1.3),gn(w*1.3+7.));w.xy=q;float n=fb(w*1.25,6),open=mix(-.20,-.06,Z),d=smoothstep(open,open+.26,n+.16*gn(w*.45+5.));
  vec2 sun=vec2(.30,.50),l=normalize(sun-u+1e-4);float m=fb(vec3(q+l*.13,w.z)*1.25,4),lit=clamp(.60+(n-m)*1.7-.45*smoothstep(.15,.75,n),0.,1.),r=length(u-sun);
  vec3 c=mix(B,A,smoothstep(-.75,.70,u.y));c=mix(c,mix(B,D,.5),.35*exp(-r*2.6));c+=D*(.45*exp(-r*r*90.)+.12*exp(-r*5.));
  vec3 cloud=mix(C,D,smoothstep(.05,.85,lit));cloud=mix(cloud,mix(B,D,.35),.22*smoothstep(.1,-.75,u.y))+D*.12*exp(-r*3.);
  done(mix(c,cloud,d*.96)*mix(.91,.98,Z));
}
