// The marching and the waves come from "Water [237]" by Matt Vianueva (MIT licence, see config.json). Colors, sun and foam are new.
void main(){
  vec2 u=(gl_FragCoord.xy-.5*R)/R.y/S*mix(1.,.90,Z),sun=vec2(.12,mix(.27,.37,Z)),v=u-vec2(.3,mix(.26,.30,Z));float s=.3,i=0.,n=0.,t=T*.55;vec3 p=vec3(0.);
  for(;i++<40.&&++s>.001;)for(p+=vec3(v*s,s),s=p.y,n=.01;n<1.;n+=n)s+=abs(dot(sin(p.z+t+p/n),vec3(1.)))*n*.1;
  float f=clamp(i/40.,0.,1.),far=smoothstep(.42,.86,f),r=length(u-sun),h=v.y+.115;
  vec3 sky=mix(mix(C,D,.55),mix(B,C,.55),smoothstep(0.,.42,h))+D*(.55*exp(-r*r*700.)+.24*exp(-r*7.));
  sky=mix(sky,mix(B,C,.55)+D*.20*exp(-pow((u.x-sun.x)*5.,2.))*(.5+Z),smoothstep(.004,-.03,h)); // the sea far away, where the marching stops
  vec3 c=mix(A*.75,B,smoothstep(.10,.34,f))+C*.55*smoothstep(.24,.52,f);               // dark troughs, bright crests
  c+=D*.26*pow(smoothstep(.30,.62,f),2.)*(.25+.75*exp(-pow((u.x-sun.x)*5.,2.)))*(1.+.5*Z);  // the sun on the crests
  done(mix(c,sky,far)*mix(.80,1.,Z));
}
