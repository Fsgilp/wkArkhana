const fs=require('fs'),vm=require('vm'),assert=require('assert'),{createCanvas,Image}=require('@napi-rs/canvas');
const file=process.argv[2]||'output/ARKHANA_EDITOR_MODULAR_V2.html';
const src=fs.readFileSync(file,'utf8').match(/<script>([\s\S]*?)<\/script>/)[1];
let all=[],ids={};
function attach(e){e.dataset={};e.attrs={};e.children=[];e.style={setProperty(k,v){this[k]=v}};e.classList={toggle(){}};e.setAttribute=(k,v)=>e.attrs[k]=String(v);e.getAttribute=k=>e.attrs[k]??(k.startsWith("data-")?e.dataset[k.slice(5).replace(/-([a-z])/g,(_,v)=>v.toUpperCase())]:null);e.append=(...x)=>e.children.push(...x);e.querySelector=(n)=>e.children.find(x=>x.tag===n);e.focus=()=>{};all.push(e);return e}
function E(tag='div'){let e=attach({tag});e.hidden=true;return e}
function get(id){return ids[id]??(ids[id]=id==='view'?attach(createCanvas(768,1024)):E())}
const sex=['male','female'].map(v=>{let e=E('button');e.dataset.sex=v;return e});
const views=['full','face'].map(v=>{let e=E('button');e.dataset.view=v;return e});
function qsa(s){const m=s.match(/^\[data-([\w-]+)(?:="([^"]+)")?\]$/);if(!m)throw Error('unknown selector '+s);let k=m[1].replace(/-([a-z])/g,(_,v)=>v.toUpperCase());return all.filter(e=>k in e.dataset&&(m[2]===undefined||e.dataset[k]===m[2]))}
const doc={getElementById:get,createElement:n=>n==='canvas'?Object.assign(attach(createCanvas(1,1)),{tag:'canvas'}):E(n),querySelectorAll:qsa,addEventListener(){},documentElement:{style:{setProperty(){}}},fullscreenElement:null};
const ctx=vm.createContext({document:doc,window:{addEventListener(){}},innerWidth:1920,innerHeight:1080,Image,requestAnimationFrame:cb=>cb(),console,setTimeout,Blob,URL});
vm.runInContext(src,ctx);
const state=()=>JSON.parse(vm.runInContext('JSON.stringify(p)',ctx));
const isReady=()=>vm.runInContext('ready',ctx);
(async()=>{for(let k=0;k<50&&!isReady();k++)await new Promise(r=>setTimeout(r,50));assert(isReady(),'images load');
 assert.equal(get('clan').children.length,14);
 for(const c of get('clan').children){get('clan').value=c.value;get('clan').onchange();assert.equal(state().clan_id,c.value)}
 assert.equal(qsa('[data-style]').length,6);assert.equal(qsa('[data-eye-shape]').length,3);get('clan').value='vessa';get('clan').onchange();assert.equal(state().eye_shape,'almond');qsa('[data-eye-shape]').find(x=>x.dataset.eyeShape==='open').onclick();assert.equal(state().eye_shape,'open');get('clan').value='portos';get('clan').onchange();assert.equal(state().skin_color,'dark');
 const color=(type,id)=>qsa('[data-color-type="'+type+'"]').find(x=>x.dataset.color===id);
 color('skin','porcelain').onclick();assert.equal(state().skin_color,'porcelain');
 color('eye','sky').onclick();assert.equal(state().eye_color,'sky');
 color('hair','copper').onclick();assert.equal(state().hair_color,'copper');
 let style=id=>qsa('[data-style]').find(x=>x.dataset.style===id);
 style('punk').onclick();assert.equal(state().hair_style,'punk');assert.equal(state().eye_color,'sky');assert.equal(state().skin_color,'porcelain');
 style('bald').onclick();assert(color('hair','copper').disabled);assert.equal(state().hair_color,'copper');style('crop').onclick();assert(!color('hair','copper').disabled);assert.equal(state().hair_color,'copper');
 sex[1].onclick();assert.equal(state().sex,'female');assert.equal(state().skin_color,'porcelain');
 views[1].onclick();assert.equal(get('view').width,620);assert.equal(get('view').height,690);
 views[0].onclick();assert.equal(get('view').width,450);assert.equal(get('view').height,1024);
 get('confirm').onclick();assert(!get('summary').hidden);assert(get('chosen').textContent.includes('Portos'));get('close').onclick();assert(get('summary').hidden);
 get('reset').onclick();assert.equal(state().skin_color,'dark');assert.equal(state().sex,'female');get('random').onclick();assert(vm.runInContext('ArkhanaRender.validateProfile(p,catalog,clans.map(c=>c.id))',ctx));
 for(const [w,h] of [[1280,720],[1920,1080],[1917,926],[1366,768],[2560,1440],[3840,2160]]){let s=vm.runInContext('ArkhanaRender.fitViewport('+w+','+h+')',ctx);assert(1280*s<=w+1e-8&&720*s<=h+1e-8);}
 console.log('PASS: real canvas in simulated DOM, 14 clans, 6 hairstyles, 3 eye shapes, independent options, defaults/editability, bald, both models, both views, confirm/reset/random; viewport geometry fits 6 tested desktop resolutions.');
})().catch(e=>{console.error(e);process.exit(1)});
