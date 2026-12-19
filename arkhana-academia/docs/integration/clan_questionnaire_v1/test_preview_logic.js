/* Lightweight DOM stub: exercises embedded controller logic, NOT browser rendering. */
'use strict';
const fs=require('node:fs'),vm=require('node:vm'),path=require('node:path'),assert=require('node:assert/strict');
const html=fs.readFileSync(path.join(__dirname,'ARKHANA_CUESTIONARIO_CLAN_V1.html'),'utf8');
const scripts=[...html.matchAll(/<script>([\s\S]*?)<\/script>/g)].map(x=>x[1]);
assert.equal(scripts.length,2);
assert(!html.includes('__ENGINE__')&&!html.includes('__DATA__')&&!html.includes('__FONT__'));
class Element{
 constructor(){this.handlers={};this.classList={toggle(){}};this.dataset={};this.disabled=false;this.checked=false;}
 addEventListener(event,fn){this.handlers[event]=fn;}
 setAttribute(){} focus(){} click(){if(!this.disabled)this.handlers.click?.();} change(){this.handlers.change?.();}
}
const fixed=new Map(['eyebrow','page-title','step-identity','step-clan','step-appearance','step-sheet','es','en','status','panel'].map(x=>[x,new Element()]));
let dynamic=new Map(),radios=[],cards=[],rendered='';
const panel=fixed.get('panel');
Object.defineProperty(panel,'innerHTML',{get(){return rendered},set(value){
 rendered=value;dynamic=new Map();radios=[];cards=[];
 for(const m of value.matchAll(/<(?:button|h2)\b[^>]*\bid="([^"]+)"[^>]*>/g)){const el=new Element();el.disabled=/\bdisabled\b/.test(m[0]);dynamic.set(m[1],el);}
 for(const m of value.matchAll(/<input type="radio" name="answer" value="([^"]+)"([^>]*)>/g)){const el=new Element();el.value=m[1];el.checked=m[2].includes('checked');radios.push(el);}
 for(const m of value.matchAll(/data-clan="([^"]+)"/g)){const el=new Element();el.dataset.clan=m[1];cards.push(el);}
}});
panel.querySelectorAll=sel=>sel==='input[name=answer]'?radios:sel==='[data-clan]'?cards:[];
panel.querySelector=sel=>cards.find(el=>sel.includes('"'+el.dataset.clan+'"'));
const document={getElementById:id=>dynamic.get(id)||fixed.get(id),documentElement:{lang:'es'}};
let seed=20261218;const math=Object.create(Math);math.random=()=>{seed=(Math.imul(seed,1664525)+1013904223)>>>0;return seed/2**32;};
const sandbox={Math:math,document,window:{scrollTo(){},confirm(){return true}},console};
vm.createContext(sandbox);for(const script of scripts)vm.runInContext(script,sandbox);
const click=id=>document.getElementById(id).click(),get=expr=>vm.runInContext(expr,sandbox);
assert.equal(get('mode'),'quiz');assert.equal(radios.length,4);assert(dynamic.get('next').disabled);
const first=radios[2].value;radios[2].change();assert(!dynamic.get('next').disabled);click('next');click('back');assert(radios.find(e=>e.value===first).checked);
click('en');assert.equal(document.documentElement.lang,'en');assert(radios.find(e=>e.value===first).checked);
click('es');click('direct');assert.equal(cards.length,14);click('return');assert.equal(get('mode'),'quiz');
for(let i=0;i<14;i++){radios[i%4].change();click('next');}
assert.equal(get('mode'),'results');assert(cards.length>=3);assert(dynamic.get('confirm').disabled);
const recommended=cards.map(x=>x.dataset.clan);click('all');const other=cards.find(x=>!recommended.includes(x.dataset.clan));assert(other);other.click();click('confirm');assert.equal(get('selected'),other.dataset.clan);assert.equal(get('mode'),'selected');
click('change');click('return');assert.equal(get('mode'),'results');click('review');assert.equal(get('mode'),'quiz');
click('direct');click('return');assert.equal(get('mode'),'quiz');assert.equal(Object.keys(get('attempt.answers')).length,14);
radios[0].change();assert.equal(get('result'),null);
for(let i=0;i<14;i++){radios[0].change();click('next');}
assert.equal(get('mode'),'results');click('restart');assert.equal(get('mode'),'quiz');assert.equal(Object.keys(get('attempt.answers')).length,0);assert(dynamic.get('next').disabled);
console.log('PASS: embedded JS syntax and controller logic using a DOM stub: answer, next/back, ES/EN, direct catalog, results, choose non-recommended clan, review, restart. No actual browser rendering tested.');
