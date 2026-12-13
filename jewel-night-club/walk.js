import { createView } from './view.js'

const $ = s => document.querySelector(s)
const canvas = $('#venue'), select = $('#jump'), help = $('dialog'), stick = $('#stick')
const places = [
  ['Dance floor',22.53,9.79,180,2],
  ['Canal Street',24,-12.4,113,14],
  ['Main entrance',13.63,0.76,38,-5],
  ['Stage',15.26,9.72,5,-9],
  ['Back room',11.39,9.02,150,-5],
  ['Green room',14.3,18.04,180,-5],
  ['Staging',22.55,19.56,143,-9],
  ['Sound desk',23.25,13.33,54,-13],
  ['Island bar',26.45,6.1,47,-5],
  ['Window lounge',34.52,3.81,-23,0]
]
const clamp = (n,a,b) => Math.max(a,Math.min(n,b))
let x,y,z,yaw,pitch,target,draw,floor,anim,previous,drag,thumb
const keys = new Set()
const pad = {x:0,y:0}
function level(a,b) {
  // 5 cm steps in plan. Zero marks blocked cells, other values are centimetres above -1 m.
  const i=Math.round(a*20), j=Math.round(b*20)+260
  return i<0||i>=900||j<0||j>=800 ? 0 : floor[j*900+i]
}
function room(){
  if(y<0) return 1
  if(y>17.38 && x<15.85) return 5
  if(y>=18 && x>=18) return 6
  if(x<13.73 && y>5 && y<15.2) return 4
  if(target>180) return 3
  if(x>32 && y<15.5) return 9
  if(y<3) return 2
  if(x>=26.1 && y>=4 && y<15) return 8
  if(x>20 && x<26 && y>13.25 && y<17.4) return 7
  if(x>20.8 && x<26.2 && y>=6.25 && y<=13.95) return 0
  return -1
}
function render() {
  const label = places[room()]?.[0] ?? (y>15.1 ? 'Rear hall' : 'Main hall')
  if ($('h1').textContent!==label) $('h1').textContent=label
  draw(x,y,z,yaw,pitch)
}
function jump(i){
  clear()
  const [,a,b,h,v]=places[i]
  x=a; y=b; target=level(x,y); z=.65+target/100
  yaw=h*Math.PI/180; pitch=v*Math.PI/180
  select.value=''
  canvas.focus({preventScroll:true})
  render()
}
function move(dx,dy) {
  // Substeps and separate axes allow sliding along walls without crossing a stair or stage edge.
  const n=Math.ceil(Math.hypot(dx,dy)/.021)
  for(let i=0;i<n;i++){
    const tx=level(x+dx/n,y)
    if(tx && Math.abs(tx-target)<=18){ x+=dx/n; target=tx }
    const ty=level(x,y+dy/n)
    if(ty && Math.abs(ty-target)<=18){ y+=dy/n; target=ty }
  }
}
function tick(now){
  anim=0
  const dt=Math.min(.085,(now-previous)/1000)
  previous=now
  const axis=(a,b)=>Number(keys.has(a))-Number(keys.has(b))
  yaw+=axis('ArrowLeft','ArrowRight')*dt*1.8
  pitch=clamp(pitch+axis('ArrowUp','ArrowDown')*dt*1.4,-1.32,1.32)
  const f=axis('KeyW','KeyS')-pad.y, r=axis('KeyD','KeyA')+pad.x
  const speed=dt*2.05/Math.max(1,Math.hypot(f,r))
  move((f*Math.cos(yaw)+r*Math.sin(yaw))*speed,(f*Math.sin(yaw)-r*Math.cos(yaw))*speed)
  const dz=.65+target/100-z
  z+=dz*(1-Math.exp(-18*dt))
  render()
  if(keys.size || pad.x || pad.y || Math.abs(dz)>.001) anim=requestAnimationFrame(tick)
}
function wake(){
  document.body.classList.add('used')
  if(!anim){previous=performance.now();anim=requestAnimationFrame(tick)}
}
function release(){
  thumb=null;pad.x=pad.y=0
  stick.firstElementChild.style.transform=''
}
function clear(){
  keys.clear();drag=null;release();cancelAnimationFrame(anim);anim=0
}
function controls(){
  places.forEach(([name],i)=>select.add(new Option(name,i)))
  select.disabled=false
  select.onchange=()=>jump(Number(select.value))
  select.onfocus=clear
  window.onblur=clear
  document.addEventListener('visibilitychange',clear)
  window.addEventListener('resize',render)
  window.addEventListener('keydown',e=>{
    if(help.open || e.target===select || e.ctrlKey || e.metaKey || e.altKey)return
    if(e.code==='KeyR')return jump(0)
    if(!['KeyW','KeyS','KeyA','KeyD','ArrowUp','ArrowDown','ArrowLeft','ArrowRight'].includes(e.code))return
    e.preventDefault();keys.add(e.code);wake()
  })
  window.addEventListener('keyup',e=>keys.delete(e.code))
  canvas.onpointerdown=e=>{
    if(drag || e.button!==0)return
    canvas.focus();canvas.setPointerCapture(e.pointerId)
    drag={id:e.pointerId,x:e.clientX,y:e.clientY}
  }
  canvas.onpointermove=e=>{
    if(e.pointerId!==drag?.id)return
    const factor=3.4/Math.max(520,Math.min(innerWidth,innerHeight))
    yaw-=(e.clientX-drag.x)*factor
    pitch=clamp(pitch-(e.clientY-drag.y)*factor,-1.32,1.32)
    drag.x=e.clientX;drag.y=e.clientY;wake()
  }
  canvas.onlostpointercapture=()=>drag=null
  function steer(e){
    if(e.pointerId!==thumb)return
    const b=stick.getBoundingClientRect(), r=b.width/2
    const a=e.clientX-b.left-r, v=e.clientY-b.top-r
    const norm=Math.max(r*.62,Math.hypot(a,v))
    pad.x=a/norm;pad.y=v/norm
    stick.firstElementChild.style.transform='translate('+pad.x*r*.57+'px,'+pad.y*r*.57+'px)'
    wake()
  }
  stick.onpointerdown=e=>{
    if(thumb!=null)return
    thumb=e.pointerId;stick.setPointerCapture(thumb);steer(e)
  }
  stick.onpointermove=steer
  stick.onlostpointercapture=release
  $('#help').onclick=()=>{clear();help.showModal()}
  help.onclose=()=>canvas.focus()
  const full=$('#screen')
  if(document.fullscreenEnabled){
    full.hidden=false
    full.onclick=async()=>{
      try {
        if(document.fullscreenElement) await document.exitFullscreen()
        else await document.documentElement.requestFullscreen()
      }catch{full.hidden=true}
    }
    document.onfullscreenchange=()=>{
      full.title=document.fullscreenElement?'Exit full screen':'Full screen'
      full.setAttribute('aria-label',full.title)
    }
  }
}
async function start(){
  const gl=canvas.getContext('webgl2',{alpha:false,antialias:true})
  if(!gl || !window.DecompressionStream)throw new Error('compatibility')
  const response=await fetch('house.bin')
  if(!response.ok)throw new Error('download')
  const buffer=await new Response(response.body.pipeThrough(new DecompressionStream('gzip'))).arrayBuffer()
  floor=new Uint8Array(buffer,8,720000)
  if(places.some(([,a,b])=>!level(a,b)))throw new Error('start outside floor')
  draw=createView(gl,buffer)
  controls();jump(0)
  $('#status').hidden=true;$('#hud').hidden=false
  canvas.addEventListener('webglcontextlost',()=>fail(new Error('context lost')))
}
function fail(e){
  console.error(e);clear()
  $('#hud').hidden=true;$('#status').hidden=false
  $('#status p').textContent=e.message==='compatibility'?'This tour needs a recent browser with WebGL 2.':'The 3D tour could not load.'
  const link=document.createElement('a');link.href='./#gallery';link.textContent='Explore the photo gallery instead'
  $('#status').append(link)
}
start().catch(fail)
