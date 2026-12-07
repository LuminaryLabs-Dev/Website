void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime;vec2 q=rot(.52)*p; q.x-=.48*sin(t*.23);q.y+=.10*sin(t*.31);
 vec3 c=vec3(.001,.003,.012)+vec3(.009,.022,.048)*exp(-dot(p,p)*.6);c+=star(p*65.)*.9;
 float tail2=max(0.,.38-q.x);float tr=1.;vec3 acc=vec3(0.);int steps=uQuality>.5?28:18;
 for(int i=0;i<28;i++){if(q.x>.61||abs(q.y)>.18+.32*tail2)break;if(i>=steps)break;float z=-.8+1.6*(float(i)+.5)/float(steps);float tail=max(0.,.38-q.x);float wid=.038+.13*tail;vec3 v=vec3(q.x,q.y,z);float r=length(v.yz+vec2(.025*sin(tail*14.-t*2.)*tail,.018*sin(tail*17.+t)*tail));float wake=exp(-r*r/(wid*wid))*smoothstep(0.,.12,tail)*exp(-tail*1.8);float head=exp(-dot(v-vec3(.38,0,0),v-vec3(.38,0,0))*420.);float dens=(wake*(.22+.78*noise3(v*12.+vec3(t*1.5,0,0)))+head*3.)*2.;float a=1.-exp(-dens*1.6/float(steps));vec3 e=mix(vec3(.75,.065,.012),vec3(1.8,1.15,.42),exp(-tail*2.)+head*.2);acc+=tr*a*e*4.;tr*=1.-a;}
 float spark=star(vec2((q.x+t*.22)*60.,q.y*120.))*exp(-abs(q.y)*32.)*smoothstep(0.,.18,tail2)*exp(-tail2*2.8);color=vec4(tone(c*tr+acc+vec3(1.,.27,.04)*spark),1.);
}
