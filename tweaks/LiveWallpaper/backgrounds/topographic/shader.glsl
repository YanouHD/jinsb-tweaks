// Contour lines on a slowly changing relief.
float hgt(vec2 p){vec3 q=vec3(p,T*.03);float w=gn(q*.6+vec3(7.,3.,0.));return gn(q+vec3(w*.9,-w*.7,0.))+.34*gn(q*2.03+vec3(3.,8.,0.))+.07*gn(q*4.5+5.);}
float line(float n,float w){float d=abs(fract(n-.5)-.5)/max(fwidth(n),1e-4);return 1.-smoothstep(w-.6,w+.6,d);}
void main(){vec2 u=uv(1.35)*1.5;float h=hgt(u),e=clamp(.5+h*.95,0.,1.),n=h*17.;
 vec2 s=vec2(dFdx(h),dFdy(h))*(P*260.*S*mix(1.,1.35,Z));float lit=dot(normalize(vec3(-s*.55,1.)),normalize(vec3(-.5,.6,.75)));
 vec3 k=pal(e),c=mix(A*.72,A+k*.13*step(.004,A.r+A.g+A.b),e);c*=.62+.5*lit;
 float crowd=1./(1.+max(0.,fwidth(n)*P-.35)*2.);
 c=mix(c,k,line(n,.42*P)*.34*crowd);c=mix(c,mix(k,vec3(1.),.12),line(n/5.,.7*P)*.85);
 done(c*(1.-.16*dot(u,u)*.25));}
