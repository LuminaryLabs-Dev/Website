/* WOVEN V7 — lightweight, fully local glimmer/particle direction system.
   Does not drive gameplay state. Active targets are supplied by the loom controller.
   All cues have a reduced-motion fallback and remain behind clickable objects. */
(function(){
'use strict';
class Attention {
  constructor(canvas,renderer){
    this.canvas=canvas;this.ctx=canvas.getContext('2d',{alpha:true});this.renderer=renderer;
    this.focus=[];this.particles=[];this.trails=[];this.time=0;this.spawnClock=0;
    this.reduced=!!(window.matchMedia && matchMedia('(prefers-reduced-motion: reduce)').matches);
    this.pixelRatio=1;this.width=0;this.height=0;this.lastFocus='';
    this.resize();
  }
  resize(){
    const d=Math.min(1.6,window.devicePixelRatio||1),w=Math.max(1,Math.round(this.canvas.clientWidth*d)),h=Math.max(1,Math.round(this.canvas.clientHeight*d));
    if(w!==this.canvas.width||h!==this.canvas.height){this.canvas.width=w;this.canvas.height=h;}
    this.pixelRatio=d;this.width=this.canvas.clientWidth||innerWidth;this.height=this.canvas.clientHeight||innerHeight;
    this.ctx.setTransform(d,0,0,d,0,0);
  }
  suspend(keepBurst=false){
    this.focus=[];this.lastFocus='';
    if(keepBurst)this.particles=this.particles.filter(p=>p.kind==='burst');
    else this.particles.length=0;
    this.trails.length=0;this.spawnClock=0;
    this.ctx.clearRect(0,0,this.width,this.height);
  }
  setFocus(entries){
    this.focus=(entries||[]).filter(x=>x && x.name);
    this.lastFocus=this.focus.map(x=>x.name).join('|');
    this.spawnClock=.05;
  }
  point(name){
    const node=this.renderer.node(name);
    if(!node?.visible)return null;
    // Use the projected interaction point for meshes with an off-center origin.
    const s=node.cuePoint||this.renderer.project(this.renderer.center(name));
    return s && Number.isFinite(s.x)&&Number.isFinite(s.y)&&s.z>-1 && s.z<1 ? s : null;
  }
  burst(name,count=20,contact){
    if(this.reduced||this.renderer.quiet)return;
    const p=contact||this.point(name);if(!p)return;
    const n=Math.min(16,count);
    for(let i=0;i<n;i++){
      const theta=(i/n)*Math.PI*2+Math.random()*.24, speed=17+Math.random()*49;
      this.particles.push({x:p.x,y:p.y,vx:Math.cos(theta)*speed,vy:Math.sin(theta)*speed-24,r:.8+Math.random()*1.55,life:.29+Math.random()*.25,maxLife:1,color:i%5===0?'#bbdded':'#ffe5a4',kind:'burst'});
    }
    if(this.particles.length>48)this.particles.splice(0,this.particles.length-48);
  }
  spawnAround(p,color){
    const a=Math.random()*Math.PI*2,rad=p.radius*(.43+Math.random()*.61);
    this.particles.push({x:p.x+Math.cos(a)*rad,y:p.y+Math.sin(a)*rad,vx:(Math.random()-.5)*13,vy:-14-Math.random()*18,r:.8+Math.random()*1.9,life:.6+Math.random()*.55,maxLife:1.2,color:color||'#ffdea4',kind:'focus'});
    if(this.particles.length>48)this.particles.splice(0,this.particles.length-48);
  }
  update(dt,hot){
    this.resize();const c=this.ctx,w=this.width,h=this.height;
    c.clearRect(0,0,w,h);this.time+=Math.min(dt,.08);
    const focusPts=[];
    if(this.reduced||this.renderer.quiet)return;
    for(const f of hot?[hot]:this.focus){
      const p=this.point(f.name);
      if(p&&p.x>=0&&p.y>=0&&p.x<w&&p.y<h)focusPts.push({...p,color:f.color,radius:f.radius,soft:f.secondary&&!hot});
    }
    if(!this.reduced && focusPts.length){
      this.spawnClock-=dt;
      if(this.spawnClock<=0){
        // Bound fill rate on older integrated GPUs, prioritize a single next action.
        const p=focusPts[Math.floor(Math.random()*focusPts.length)];
        this.spawnAround(p,p.color);
        if(hot)this.spawnAround(p,p.color);
        this.spawnClock=.055+Math.random()*.075;
      }
    }
    // Soft localized glints: the full-screen canvas stays transparent away from active parts.
    c.save();c.globalCompositeOperation='lighter';
    focusPts.forEach((p,i)=>{
      c.globalAlpha=p.soft ? .46 : hot ? 1 : .74;
      const radius=p.radius*(1+.12*Math.sin(this.time*3+i));
      const g=c.createRadialGradient(p.x,p.y,3,p.x,p.y,radius*2.2);
      g.addColorStop(0,'rgba(255,235,190,.13)');g.addColorStop(.48,'rgba(255,218,149,.07)');g.addColorStop(1,'rgba(255,214,140,0)');
      c.fillStyle=g;c.beginPath();c.arc(p.x,p.y,radius*2.2,0,Math.PI*2);c.fill();
      if(!this.reduced){
        const phase=this.time*2.6+i*1.8;
        const gx=p.x+Math.cos(phase)*radius*.8,gy=p.y+Math.sin(phase)*radius*.38;
        const size=(hot?7:5)*(.82+.25*Math.sin(phase*1.45));
        c.fillStyle=p.color;c.beginPath();c.moveTo(gx,gy-size*1.35);
        for(const [x,y] of [[1,0],[0,1.35],[-1,0],[0,-1.35]])c.quadraticCurveTo(gx,gy,gx+x*size,gy+y*size);
        c.fill();
      }
    });
    for(let i=this.particles.length-1;i>=0;i--){
      const p=this.particles[i];p.life-=dt;if(p.life<=0){this.particles.splice(i,1);continue;}
      if(p.kind==='burst')p.vy+=83*dt;
      p.x+=p.vx*dt;p.y+=p.vy*dt;p.vx*=Math.pow(.91,dt*60);p.vy*=Math.pow(.98,dt*60);
      const alpha=Math.max(0,Math.min(1,p.life/(p.kind==='burst' ? .36 : .92)));
      c.globalAlpha=Math.min(.92,alpha)*.78;
      c.fillStyle=p.color;c.shadowBlur=12;c.shadowColor=p.color;
      c.beginPath();c.arc(p.x,p.y,p.r*Math.min(1,alpha*1.5),0,Math.PI*2);c.fill();
    }
    c.restore();
  }
}
window.WovenAttention={Attention};
})();
