// Plays an asciinema recording: its bytes at its times. A 24-row terminal that knows what these recordings use, and throws on anything else.
function screens(cast,from,to,rows=24){
  const cols=cast.width; let g=[[]],x=0,y=0,st='',cur=true; const out=[];
  const nl=()=>{ if(++y>=rows){g.shift();y=rows-1} g[y]??=[] };
  for(const [t,k,data] of cast.events){ if(k!=='o'||t<from)continue; if(t>=to)break;
    for(let i=0;i<data.length;){ const c=data[i];
      if(c==='\x1b'){ const m=/^\x1b\[([?0-9;]*)([A-Za-z])/.exec(data.slice(i)); if(!m)throw Error('escape at '+t); i+=m[0].length;
        if(m[2]==='m'){for(const n of (m[1]||'0').split(';'))st=n==='0'?'':st+' c'+n}
        else if(m[2]==='J'&&m[1]==='2'){g=[[]];x=y=0} else if(m[2]==='H'&&!m[1]){x=y=0} else if(m[2]==='F'){y=Math.max(0,y-(+m[1]||1));x=0} else if(m[2]==='J'&&!m[1]){g.length=y+1;g[y].length=Math.min(x,g[y].length)} else if(m[1]+m[2]==='?25l')cur=false; else if(m[1]+m[2]==='?25h')cur=true;
        else throw Error('unknown escape '+JSON.stringify(m[0])+' at '+t); continue }
      const ch=String.fromCodePoint(data.codePointAt(i)); i+=ch.length;
      if(ch==='\n')nl(); else if(ch==='\r')x=0; else if(ch==='\t')x=Math.min(cols-1,(x>>3)+1<<3);
      else if(ch<' ')throw Error('control '+ch.charCodeAt(0)); else { if(x>=cols){x=0;nl()} g[y][x++]=[ch,st] } }
    let h=''; for(let r=0;r<g.length;r++){ let last=null; const w=Math.max(g[r].length,cur&&r===y?x+1:0);
      for(let q=0;q<w;q++){ const [ch,s]=g[r][q]||[' ','']; const cls=s+(cur&&r===y&&q===x?' cur':''); if(cls!==last){h+=(last!==null?'</span>':'')+`<span class="${cls}">`;last=cls} h+=esc(ch) } if(last!==null)h+='</span>'; h+='\n' }
    out.push([t-from,h]); }
  return out }
