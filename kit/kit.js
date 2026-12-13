// A video is a page with a clock. Nothing here runs by itself: render.py calls seek(t) once per frame, so a render is the same every time.
const tracks=[], caps=[]; let DURATION=0;
const ease=x=>x<0?0:x>1?1:1-Math.pow(1-x,3), $=s=>document.querySelector(s);
// anim(el, prop, [[t,value],...]) : props x y s(cale) o(pacity); values hold before the first and after the last point
function anim(el,prop,pts){ tracks.push({el:typeof el==='string'?$(el):el,prop,pts}); }
const show=(el,t0,t1,d=.45,rise=26)=>{ anim(el,'o',[[t0,0],[t0+d,1],...(t1?[[t1-d,1],[t1,0]]:[])]); if(rise) anim(el,'y',[[t0,rise],[t0+d,0]]); };
const on=(el,cls,t0,t1=1e9)=>tracks.push({el:typeof el==='string'?$(el):el,cls,t0,t1});
const text=(el,pts)=>tracks.push({el:$(el),text:pts});
const cap=(t0,t1,s)=>caps.push([t0,t1,s]);
function val(p,t){ if(t<=p[0][0])return p[0][1]; for(let i=1;i<p.length;i++) if(t<=p[i][0]){const[a,u]=p[i-1],[b,v]=p[i];return u+(v-u)*ease((t-a)/(b-a||1));} return p[p.length-1][1]; }
function seek(t){
  const st=new Map();
  for(const k of tracks){
    if(k.cls){k.el.classList.toggle(k.cls,t>=k.t0&&t<k.t1);continue}
    if(k.text){let s='';for(const[a,v]of k.text)if(t>=a)s=v;if(k.el.textContent!==s)k.el.textContent=s;continue}
    if(!st.has(k.el))st.set(k.el,{x:0,y:0,s:1}); st.get(k.el)[k.prop]=val(k.pts,t);
  }
  for(const[el,v]of st){ el.style.transform=`translate(${v.x}px,${v.y}px) scale(${v.s})`; if('o'in v){el.style.opacity=v.o;el.style.visibility=v.o<.004?'hidden':'visible'} }
  const c=caps.find(([a,b])=>t>=a&&t<b); if($('#cap'))$('#cap').innerHTML=c?`<span style="opacity:${Math.min(1,(t-c[0])/.2)}">${c[2]}</span>`:'';
}
