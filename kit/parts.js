// The pieces every video shares. Load after kit.js (and run.js).
const A=location.pathname.includes('/kit/')?'assets/':'../../kit/assets/', esc=s=>s.replace(/&/g,'&amp;').replace(/</g,'&lt;');
function add(html,parent=document.body){const d=document.createElement('div');d.innerHTML=html.trim();const e=d.firstChild;parent.appendChild(e);return e}
function chrome(name,tag){add(`<div id="mark"><img src="${A}logo-mark.png" alt="">${name}</div>`);add(`<div id="tag">${tag}</div>`);add('<div id="cap"></div>')}
function card(name,h1,p,t0,t1,end){
  const e=add(`<div class="scene brandcard${end?' end':''}"><img class="art" src="${A}stones.jpg" alt=""><div class="copy"><div class="who"><img src="${A}logo-mark.png" alt="">${name}</div><h1>${h1}</h1><p>${p}</p></div></div>`);
  show(e,t0,t1,.5,0); if(!end)anim(e.querySelector('.art'),'s',[[t0,1.06],[t1,1]]); return e}
// the caption strip leaves while a card is up
const capsOff=pairs=>anim('#cap','o',pairs.flatMap(([a,b])=>[[a-.1,1],[a+.2,0],...(b?[[b-.3,0],[b,1]]:[])]));
const scene=(t0,t1)=>{const s=add('<div class="scene"></div>');show(s,t0,t1,.4,0);return s};
// marks: [[text, class, t0, t1]]: the text is lit from t0 to t1
function code(parent,src,css,marks=[]){let h=esc(src);marks.forEach(([m],i)=>{if(!src.includes(m))throw Error('not in the code: '+m);h=h.replace(esc(m),`<mark data-i="${i}">${esc(m)}</mark>`)});
  const e=add(`<pre class="abs mono code" style="${css}">${h}</pre>`,parent);marks.forEach(([,c,a,b],i)=>on(e.querySelector(`[data-i="${i}"]`),c,a,b));return e}
// a terminal: the command is typed from t0, the output follows
function term(parent,cmd,out,t0,css){const e=add(`<pre class="abs mono term" style="${css}"><b>$ </b><span></span>\n<i>${out}</i></pre>`,parent);show(e,t0-.5,0);
  const n=cmd.length,d=Math.min(1.4,n*.04);tracks.push({el:e.querySelector('span'),text:[...Array(n+1).keys()].map(i=>[i?t0+d*i/n:-1,cmd.slice(0,i)])});
  anim(e.querySelector('i'),'o',[[t0+d+.35,0],[t0+d+.5,1]]);return e}
const ready=()=>document.fonts.ready.then(()=>seek(0));
// what the run printed (render.py reads it from expected.txt): the one step with this command
const STEP=c=>{const m=RUN.steps.filter(s=>s.command===c||s.command.includes(c)),e=m.filter(s=>s.command===c);const r=e.length===1?e:m;if(r.length!==1)throw Error(r.length+' steps for '+c);return r[0]};
const line=(f,s)=>{const l=(RUN.files[f]||'').split('\n').find(x=>x.includes(s));if(!l)throw Error(f+' has no '+s);return l.trim()};
const must=(ok,what)=>{if(!ok)throw Error('not what the run says: '+what)};
const step=(s,n,t)=>add(`<div class="step">${n?`<b>${n}</b>`:''}${t}</div>`,s);
const LINKS=where=>`<b style="color:#fff">cancho.dev</b><br>The code of this video:<br>github.com/alpibrusl/cancho-videos`;
// the closing card, with the picture of the terminal video (YouTube's end-screen element goes on it)
function ending(h1,t){add(`<div class="proof"><b>Watch the real commands</b><img src="${RUN.proof}" alt=""></div>`,card(RUN.name,h1,LINKS(),t,0,true))}
// four languages, the same beat for each
function langs(s,rows,t0){return rows.map(([n,pre],i)=>{const e=add(`<div class="abs lang" style="left:${100+i%2*880}px;top:${216+(i>>1)*326}px"><h3>${n}</h3><pre class="mono">${pre}</pre></div>`,s);show(e,t0+i*.25,0);return e})}
function verdict(e,t,txt,cls){const o=add(`<div class="out ${cls}">${txt}</div>`,e);show(o,t,0,.3,0);on(e,cls,t)}
