const { chromium } = require('playwright');
(async()=>{ const [,,q,out,secs,fps]=process.argv; const b=await chromium.launch({args:['--use-angle=swiftshader','--enable-unsafe-swiftshader','--ignore-gpu-blocklist']});
const p=await b.newPage({viewport:{width:1080,height:1920}}); p.on('console',m=>{const t=m.text(); if(!/GPU stall/.test(t)) console.log('C',t.slice(0,300))}); p.on('pageerror',e=>console.log('E',e.message));
await p.goto('http://localhost:8792/par.html?'+q); await p.waitForFunction(()=>window.__ready,null,{timeout:120000});
const N=Math.round(+secs*+fps); for(let i=0;i<N;i++){ await p.evaluate(t=>window.renderAt(t),i/+fps); await p.locator('canvas').screenshot({path:`${out}/${String(i).padStart(4,'0')}.png`}); }
await b.close(); })();
