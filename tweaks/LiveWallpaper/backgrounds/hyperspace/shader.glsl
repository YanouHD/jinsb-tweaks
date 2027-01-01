// A calm journey among the stars. H, the pace of the change, stretches them for a moment on the way home; on the way to the lock screen they slow down, without a flash.
void main(){
  vec2 u=scr();float r=length(u)+1e-3,a=atan(u.y,u.x)/6.28318+.5,go=max(H,0.)*max(H,0.),back=max(-H,0.);
  float n1=gn(vec3(u*1.9,T*.02))+.5*gn(vec3(u*4.3+4.,T*.03));vec3 c=A*.55+mix(B,C,.25+.5*n1)*max(0.,n1+.12)*.20+B*.14*exp(-r*3.2)+mix(C,D,.3)*go*.20*exp(-r*4.5);
  for(int i=0;i<8;i++){
    float f=float(i),n=floor(34.+f*21.),x=a*n,id=floor(x);vec3 h=h33(vec3(id,f,1.));float k=.09+.60*h.x,s=fract(k/r*.16+T*(.022+.020*h.z)+Z*.34+h.y*7.);
    float near=smoothstep(.0,.55,r),wd=(.0013+.0030*h.z*h.z)*(.45+near),dot_=wd*2.2*.16*k/(r*r),len=dot_+go*(.10+.16*h.z)+back*.012,e=abs(fract(x)-.5)/n*6.28318*r;
    float b=smoothstep(len,len*.25*(1.-go),s)*smoothstep(0.,dot_*.45,s)*smoothstep(wd,wd*.2,e)*smoothstep(.015,.22,r);
    c+=mix(D,pal(.45+.55*h.y),.5)*b*(.55+.9*h.z)*mix(1.15,.62,go)*mix(.8,1.,Z);
  }
  done(c);
}
