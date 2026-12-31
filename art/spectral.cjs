// ZAVOLUTION. Original, deterministic transparent volume slices and optical textures.
// No image inputs, external dependencies or network access. Run with Node 22+.
const fs=require('node:fs'), z=require('node:zlib')
const {cos,sin,pow,hypot,exp,sqrt,PI,abs,atan2,floor,min,max,log}=Math
let seed=97135
function rand(){seed=(Math.imul(seed,1664525)+1013904223)>>>0;return seed/4294967296}
const noiseTable=Float32Array.from({length:65536},()=>rand()*2-1)
const clamp=x=>max(0,min(1,x)), smooth=t=>t*t*(3-2*t), step=(a,b,v)=>smooth(clamp((v-a)/(b-a)))
function noise(x,y){
 let i=floor(x),j=floor(y),a=smooth(x-i),b=smooth(y-j),k=i+256*j
 return (1-b)*((1-a)*noiseTable[k&65535]+a*noiseTable[(k+1)&65535])+b*((1-a)*noiseTable[(k+256)&65535]+a*noiseTable[(k+257)&65535])
}
function fb(x,y,n=6){
 let sum=0,amp=.56
 for(let i=0;i<n;i++){sum+=amp*noise(x,y);let k=x;x=1.77*x+1.13*y+11;y=-1.13*k+1.77*y-19;amp*=.57}
 return sum
}
const mix=(a,b,t)=>a.map((v,i)=>v+(b[i]-v)*t), mul=(a,t)=>a.map(v=>v*t), add=(a,b)=>a.map((v,i)=>v+b[i])
const int=n=>{let b=Buffer.alloc(4);b.writeUInt32BE(n);return b}
function chunk(tag,bytes){let body=Buffer.concat([Buffer.from(tag),bytes]);return Buffer.concat([int(bytes.length),body,int(z.crc32(body))])}
function image(name,n,fn){
 let buf=Buffer.alloc(n*(4*n+1)), k=0
 for(let j=0;j<n;j++){k++;for(let i=0;i<n;i++){
 let [r,g,b,a]=fn((i+.5)*2/n-1,(j+.5)*2/n-1)
 for(let c of [r,g,b,a*255])buf[k++]=max(0,min(255,Math.round(c)))
 }}
 fs.writeFileSync(name+'.png',Buffer.concat([Buffer.from('89504e470d0a1a0a','hex'),chunk('IHDR',Buffer.concat([int(n),int(n),Buffer.from([8,6,0,0,0])])),chunk('IDAT',z.deflateSync(buf)),chunk('IEND',Buffer.alloc(0))]))
}
if(process.argv.includes("--reef")){reef();process.exit(0)}
function light(c,a=1){
 let m=max(...c,1),alpha=clamp(m/235)*a
 return [...mul(c,max(1,235/m)),alpha]
}
image('halo',256,(x,y)=>{let r=hypot(x,y);return [255,255,255,clamp((exp(-r*4.3)+.35*exp(-r*r*74))*step(1,.65,r))]})
image('star',256,(x,y)=>{
 let r=hypot(x,y)
 return [255,255,255,step(1,.62,r)*(.62*exp(-r*6)+exp(-r*r*820)+.85*exp(-abs(y)*190-abs(x)*4)+.5*exp(-abs(x)*165-abs(y)*6))]
})
image('fire',1024,(x,y)=>{
 let r=hypot(x,y),t=atan2(y,x),w=fb(4*x,4*y),v=fb(11*x+w*3,11*y+w*3+17),a=fb(30*x+5*v,30*y-3*w)
 let R=r+.14*w+.09*v+.034*a
 let heat=.37+.42*sin(9*R+v*5)+.37*v+.3*a
 let f=step(.95,.6,r)*(.42*exp(-2.3*r)+1.5*exp(-36*(R-.49)**2)+.48*exp(-1100*(R-.61)**2))
 let rays=fb(75*cos(t)+3*r,75*sin(t)+3*r,4)
 let c=mix([119,24,95],[255,96,21],step(-.28,.4,heat))
 c=mix(c,[255,240,152],step(.26,1,heat))
 return light(add(mul(c,f*(.67+heat*.55)),[255,202,149].map(h=>h*(.75*exp(-r*4)+max(0,rays)*3*exp(-r*3.2))*step(1,.7,r))))
})
image('dust',512,(x,y)=>{
 let r=hypot(x,y),a=fb(3*x,3*y),b=fb(4*x+1.8*a,4*y+a*2.4+9),d=fb(10*x+3*b,10*y-3*a)
 let v=abs(b+.35*d+.25*a),h=step(1,.15,r)*(.15+exp(-v*5)*.65+.32*d+.22*a)
 return [232+42*d,222+73*d,255,clamp(h)]
})
image('galaxy',1024,(x,y)=>{
 let r=hypot(x,y),ang=atan2(y,x),w=fb(7*x,7*y),u=fb(x*25+3*w,y*25+3*w),v=fb(x*62,y*62,4)
 let t=ang-3.65*log(.135+r)+.25*w+.095*u
 let arm=.5+.5*cos(2*t+.57*sin(3*ang+4*r)+u*.23)
 let ridge=pow(arm,3)+.35*pow(.5+.5*cos(4*t+.72),6)
 let den=(.22+ridge)*max(.04,1+1.05*w+.84*u+.81*v)*step(.98,.42,r)
 let cloud=mix([69,80,226],[120,225,255],clamp(.6+v+u*.4))
 let c=mul(cloud,(.26+den*1.06)*exp(-r*.95)*step(1,.44,r))
 let hot=pow(max(0,u+.34),3)*den
 c=add(c,mul([246,50,130],hot*1.3))
 c=add(c,mul([255,164,80],exp(-r*6.1)*1.55))
 c=mul(c,1-.86*pow(.5+.5*cos(2*t+1+w*.6),9)*step(.04,.25,r)*clamp(.65+u))
 c=add(c,mul([255,231,211],exp(-r*17)*2))
 if(rand()<den*.1+.025*step(.86,0,r))c=add(c,mul([252,247,255],rand()**3*1.5))
 return light(c)
})
image('sun',512,(x,y)=>{
 let r=hypot(x,y),v=fb(x*8,y*8),w=fb(x*38+3*v,y*38+3*v)
 let k=clamp(1.2-r*r+.5*v+.46*w),c=mix([255,89,14],[255,252,185],k)
 if(r>.735)return [255,152+v*120,52,step(.99,.73,r)*exp(-14*(r-.73))*clamp(.8+v+w)]
 return [...c,1]
})
image('pelagos',1024,(u,v)=>{
 const x=u/.826,y=v/.826,r=hypot(x,y),z=sqrt(max(0,1-r*r))
 const incidence=-.75*x-.49*y+.44*z
 if(r>1)return [57,193,255,clamp(exp(-(r-1)*23)*(.39+.55*incidence))*step(1.19,1,r)]
 let X=atan2(x,z)*3,Y=Math.asin(y)*3
 let a=fb(X,Y),b=fb(3*X+1.6*a,3*Y+12),h=a+.48*b+.19*fb(15*X,15*Y)
 let shallow=step(-.22,.25,h), land=step(.255,.285,h)*step(.26,.49,r)
 let water=mix([5,42,127],[11,194,199],shallow)
 let rock=mix([194,150,86],[50,86,71],step(.21,.5,h+.1*b))
 let c=mix(water,rock,land)
 let cloud=fb(1.6*X+1.2*a,3*Y+2*a+21)+.28*fb(13*X+4*b,18*Y+3*b)
 c=mix(c,[237,252,255],step(.05,.55,cloud)*step(.06,.32,r))
 c=add(c,mul([220,236,227],.72*exp(-35*((x+.38)**2+(y+.23)**2))*(1-land)))
 c=mul(c,.085+1.15*step(-.20,.73,incidence))
 c=add(c,mul([32,173,255],pow(1-z,2.3)*(.28+1.4*step(-.38,.5,incidence))))
 return [...c,1]
})
image('brine',768,(x,y)=>{
 let w=fb(x*3,y*3),a=fb(x*6+2*w,y*6+1.5*w),b=fb(x*9-2*a,y*9+2*w)
 let L=exp(-12*abs(a+.28*b))+.33*exp(-18*abs(b+.27*w))
 return [78+136*L,201+55*L,250,(.1+.52*L+.23*w)*step(1,.4,hypot(x,y))]
})
image('cell',512,(x,y)=>{
 let w=fb(x*3+1,y*5),b=fb(x*31,y*31),u=x+.066*sin(5*y)+w*.034,v=y+.08*sin(x*3)+w*.026
 let r=hypot(max(0,abs(u)-.36),v)/.438
 let core=abs(fb(u*5,v*4+12,4)+.1*w),strand=exp(-core*25)*step(.44,.19,hypot(u,v*1.4))
 let rim=exp(-abs(r-.95)*64)+.5*exp(-abs(r-.81)*70)
 let l=exp(-3*abs(r-.92)),f=step(1.01,.98,r)
 let c=mix([3,70,88],[86,255,185],clamp(.22+w*.36+b*.51+l*.48))
 c=add(c,mul([167,255,206],rim+.62*strand+max(0,b-.26)*.9))
 return [...c,clamp(.61*f+.34*rim+.22*l+.3*strand)*step(1.32,1,r)]
})
// Four feeding styles, four separate silhouettes each. White detail accepts lineage tint.
function reef(){
 const beads=Array.from({length:16},()=>Array.from({length:19},()=>[rand()*1.4-.7,rand()*1.3-.65,.024+.083*rand()]))
 image('reef',1024,(X,Y)=>{
 let i=floor(2*(X+1)),j=floor(2*(Y+1)),n=i+j*4
 let x=(X+1)*4-i*2-1,y=(Y+1)*4-j*2-1
 let w=fb(x*4+n*13,y*4),b=fb(x*23,y*23+n)
 let u=x+.015*w,v=y+.018*w
 let t=atan2(v,u),r=hypot(u,v)
 if(j===0)r=hypot(u,v*1.12)/(.70+.059*cos((i+3)*t)+.04*sin(3*t)+.05*w)
 if(j===1)r=hypot(max(abs(u)-.32,0),v+.14*sin(u*(2+i)+i))/(.45+.036*sin(5*t)+.021*w)
 if(j===2)r=hypot(u,v*(1.26+.24*u))/(.74+.073*cos((i+2)*t)+.09*cos(t)+.03*w)
 if(j===3)r=hypot(u,v*1.11)/(.63+.10*sin((4+i)*t)+.076*cos(3*t)+.06*w)
 let hair=step(.96,1,r)*step(1.25,1,r)*max(0,cos((38+i*7)*t+r*3))**8
 let inside=step(1,.974,r),rim=exp(-67*abs(r-.96))+.46*exp(-85*abs(r-.865))
 let c=mix([8,24,49],[145,226,239],clamp(.28+.48*w+.33*b+.35*r*r))
 let strand=exp(-abs(fb(5*x+n,5*y)) *30)*step(.68,.27,r)
 for(let [a,d,k] of beads[n]){
 let q=hypot(x-a,y-d)/k
 if(q<1.3)c=mix(c,[255,239,182],.88*exp(-5*abs(q-.76))+.25*step(1,0,q))
 }
 c=add(c,mul([208,255,249],rim+.72*strand+.26*exp(-16*((x+.25)**2+(y+.25)**2))+hair))
 return [...c,clamp(inside*(.86+.12*b)+rim+.77*hair+.29*exp(-15*abs(r-1)))*step(.99,.92,max(abs(x),abs(y)))]
 })
}
