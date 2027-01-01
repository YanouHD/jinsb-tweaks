// One translucent sheet, folded and seen from the side: it lights up wherever it is seen edge-on, as in the menus of the time.
float sheet(float x,float z){
  return .62*sin(x*1.55+z*.35+T*.16)+(.68+.20*sin(x*.9-T*.07))*sin(z*2.3+x*1.25-T*.13)*cos(z*.9-x*.75+T*.10)+.13*sin(z*5.2+x*2.3+T*.17)+.26*z;
}
void main(){
  vec2 u=scr();float amp=mix(.075,.120,Z),mid=mix(-.13,-.02,Z),y=(u.y-mid)/amp,x=u.x*2.5;
  vec3 c=mix(A,B,smoothstep(-.85,.25,u.y+u.x*.55));c=mix(c,C,.92*smoothstep(-.10,1.15,u.y+u.x*.55));
  if(abs(y)<1.75){
    const int N=44;float px=1.7/(min(R.x,R.y)*amp),dz=2.2/float(N),z=-1.1,a=sheet(x,z),b=sheet(x,z+dz),sa=(b-a)/dz,light_=0.,line_=0.;
    for(int i=0;i<N;i++){
      float e=sheet(x,z+2.*dz),sb=(e-a)/(2.*dz),lo=min(a,b),hi=max(a,b);
      if(y>lo-px&&y<hi+px){
        float in_=clamp((y-lo)/px+.5,0.,1.)*clamp((hi-y)/px+.5,0.,1.),k=clamp((y-a)/(abs(b-a)<1e-4?1e-4:b-a),0.,1.),s=abs(mix(sa,sb,k))*.95;
        float edge=1.-s/sqrt(1.+s*s),near=smoothstep(-1.1,-.85,z)*smoothstep(1.1,.85,z);   // 1 where the sheet is seen edge-on
        light_+=in_*(.050+.16*edge+.52*edge*edge*edge)*near;line_+=in_*pow(edge,8.)*.42*near;
      }
      a=b;b=e;sa=sb;z+=dz;
    }
    c=mix(c,mix(C,D,.72),1.-exp(-light_*mix(1.05,1.35,Z)));c+=D*line_*.5;
  }
  done(c*mix(.84,1.,Z));
}
