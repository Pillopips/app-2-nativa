// Extrae del editor web los datos portables: parámetros, filtros (VSLIB), looks y tablas 3D. Uso: node extract_data.js editor.html outdir
const fs=require('fs'),zlib=require('zlib'),path=require('path');
const [,, src, out]=process.argv; const t=fs.readFileSync(src,'utf8');
function grab(name){ // devuelve el literal tras "const NAME =" con corchetes equilibrados
  let i=t.indexOf('const '+name+' ='); if(i<0) i=t.indexOf('var '+name+' ='); if(i<0) i=t.indexOf('let '+name+' ='); if(i<0) throw new Error('no '+name);
  let j=t.indexOf('=',i)+1; while(/\s/.test(t[j]))j++;
  const o=t[j], c=o==='['?']':'}'; let d=0,k=j,q=null;
  for(;k<t.length;k++){const ch=t[k]; if(q){ if(ch==='\\'){k++;continue;} if(ch===q)q=null; continue;}
    if(ch==="'"||ch==='"'||ch==='`'){q=ch;continue;} if(ch===o)d++; else if(ch===c){d--; if(d===0)break;}}
  return (0,eval)('('+t.slice(j,k+1)+')');
}
const GROUPS=grab('GROUPS'), BANDS=grab('BANDS'), VSLIB=grab('VSLIB'), PRESETS=grab('PRESETS'), TREND=grab('TREND');
let FILM={}; try{FILM=grab('FILM');}catch(e){console.error('FILM',e.message)}
const params=[]; GROUPS.forEach(g=>g[2].forEach(p=>params.push({id:p[0],label:p[1],min:p[2],max:p[3],step:p[4],def:p[5],group:g[0]})));
['H','S','L'].forEach(k=>BANDS.forEach((b,i)=>params.push({id:'hsl'+k+i,label:b[0]+' '+k,min:-1,max:1,step:0.01,def:0,group:'HSL'})));
fs.mkdirSync(out,{recursive:true});
fs.writeFileSync(path.join(out,'params.json'),JSON.stringify(params));
fs.writeFileSync(path.join(out,'filters.json'),JSON.stringify(VSLIB.map(([col,n,c])=>({id:col+' '+n,col,name:n,c}))));
const mk=o=>Object.entries(o).map(([n,p])=>({name:n,c:p.c,d:p.d}));
fs.writeFileSync(path.join(out,'looks.json'),JSON.stringify({looks:mk(PRESETS),trend:mk(TREND),film:mk(FILM)}));
const m=t.match(/const VSLUT_B64 = '([^']+)'/); const z=Buffer.from(m[1],'base64'); const d=zlib.inflateRawSync(z);
for(let i=3;i<d.length;i++) d[i]=(d[i]+d[i-3])&255;
fs.writeFileSync(path.join(out,'vslut.bin'),d);
globalThis.T=(grain,grainSize,grainRough,grainColor,grainSoft,grainClump,grainOutlier,grainShadow,grainMid,grainHigh)=>({grain,grainSize,grainRough,grainColor,grainSoft,grainClump,grainOutlier,grainShadow,grainMid,grainHigh});
const ui={ adj:grab('ADJ_GROUPS'), fx:grab('FX_GROUPS'), bands:grab('BANDS'), leakTypes:grab('LEAK_TYPES'), grainTypes:grab('GRAIN_TYPES'),
  dzLooks:grab('DZ_LOOKS').map(l=>({group:l[0],name:l[1],c:l[2],d:l[3]})), dzPieces:grab('DZ_PIECES'),
  frStyles:grab('FR_STYLES'), frSugg:grab('FR_SUGG'), frColors:grab('FR_COLORS'), toolIcon:grab('TOOL_ICON'), labelIcon:grab('LABEL_ICON') };
fs.writeFileSync(path.join(out,'ui.json'),JSON.stringify(ui));
console.log('params',params.length,'filtros',VSLIB.length,'lut bytes',d.length,'esperado',VSLIB.length*25*25*25*3,'looks',Object.keys(PRESETS).length,Object.keys(TREND).length,Object.keys(FILM).length);
