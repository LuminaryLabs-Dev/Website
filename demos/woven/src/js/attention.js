/* Brief contact sparks after a successful action. All discovery and
   hover feedback is drawn on the workshop meshes. */
(function(){
'use strict';
class Attention {
  constructor(canvas,renderer){
    this.canvas=canvas;this.ctx=canvas.getContext('2d',{alpha:true});this.renderer=renderer;
    this.particles=[];
    this.reduced=!!(window.matchMedia && matchMedia('(prefers-reduced-motion: reduce)').matches);
    this.pixelRatio=1;this.width=0;this.height=0;
    this.resize();
  }
  resize(){
    const d=Math.min(1.6,window.devicePixelRatio||1),w=Math.max(1,Math.round(this.canvas.clientWidth*d)),h=Math.max(1,Math.round(this.canvas.clientHeight*d));
    if(w!==this.canvas.width||h!==this.canvas.height){this.canvas.width=w;this.canvas.height=h;}
    this.pixelRatio=d;this.width=this.canvas.clientWidth||innerWidth;this.height=this.canvas.clientHeight||innerHeight;
    this.ctx.setTransform(d,0,0,d,0,0);
  }
  suspend(keepBurst=false){
    if(keepBurst||!this.particles.length)return;
    this.particles.length=0;
    this.ctx.clearRect(0,0,this.width,this.height);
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
      this.particles.push({x:p.x,y:p.y,vx:Math.cos(theta)*speed,vy:Math.sin(theta)*speed-24,r:.8+Math.random()*1.55,life:.29+Math.random()*.25,color:i%5===0?'#bbdded':'#ffe5a4',kind:'burst'});
    }
    if(this.particles.length>48)this.particles.splice(0,this.particles.length-48);
  }
  update(dt){
    if(!this.particles.length)return;
    this.resize();const c=this.ctx;
    c.clearRect(0,0,this.width,this.height);
    if(this.reduced||this.renderer.quiet){this.particles.length=0;return;}
    c.save();c.globalCompositeOperation='lighter';
    for(let i=this.particles.length-1;i>=0;i--){
      const p=this.particles[i];p.life-=dt;if(p.life<=0){this.particles.splice(i,1);continue;}
      p.vy+=83*dt;
      p.x+=p.vx*dt;p.y+=p.vy*dt;p.vx*=Math.pow(.91,dt*60);p.vy*=Math.pow(.98,dt*60);
      const alpha=Math.max(0,Math.min(1,p.life/.36));
      c.globalAlpha=Math.min(.92,alpha)*.78;
      c.fillStyle=p.color;c.shadowBlur=12;c.shadowColor=p.color;
      c.beginPath();c.arc(p.x,p.y,p.r*Math.min(1,alpha*1.5),0,Math.PI*2);c.fill();
    }
    c.restore();
  }
}
window.WovenAttention={Attention};
})();
