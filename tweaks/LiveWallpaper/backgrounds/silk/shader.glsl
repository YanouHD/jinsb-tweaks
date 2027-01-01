// A cloth in waves. Almost smooth on the lock screen, it folds on the way to the Home Screen.
float cloth(vec2 p){
  p*=rot(.5);float w=mix(.62,.92,Z);
  for(int i=1;i<6;i++){float f=float(i);p+=w/f*sin(f*p.yx*1.15+vec2(T*.15+f*1.7,f*.9-T*.12));}
  return sin(p.x*1.3+p.y*.5)+.32*sin(p.y*2.6-p.x+T*.1)+.07*sin(p.x*7.+p.y*3.);
}
void main(){
  vec2 p=uv(1.12)*2.1,e=vec2(.012,0.);float h=cloth(p);vec2 s=vec2(cloth(p+e)-h,cloth(p+e.yx)-h)/e.x;
  vec3 n=normalize(vec3(-s*.42,1.)),l=normalize(vec3(-.5,.65,.6)),v=normalize(l+vec3(0.,0.,1.));float d=max(0.,dot(n,l)),k=max(0.,dot(n,v)),f=1.-n.z;
  vec3 b=mix(pal(.46+.40*h),mix(A,B,.6),.22);                     // the hue follows the depth of the fold
  vec3 c=b*(.10+.95*d*d)+mix(C,D,.55)*pow(k,26.)*.42+D*pow(k,120.)*.30+mix(B,C,.6)*f*f*.45;
  done(c*mix(.82,1.,Z)*(1.-.10*dot(p,p)*.25));
}
