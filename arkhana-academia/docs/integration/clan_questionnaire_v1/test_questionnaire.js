'use strict';
const assert=require('node:assert/strict');
const fs=require('node:fs');
const path=require('node:path');
const Q=require('./questionnaire_engine.js');
const data=JSON.parse(fs.readFileSync(path.join(__dirname,'clan_questionnaire.json'),'utf8'));
const clans=data.eligible_clan_ids;
assert.equal(clans.length,14);
assert.equal(new Set(clans).size,14);
assert.equal(data.questions.length,14);
assert(!data.excluded_clan_ids.some(x=>clans.includes(x)));
assert.deepEqual([...data.excluded_clan_ids].sort(),['auguste','chronos','hire','sentimiento']);
const primary=Object.fromEntries(clans.map(x=>[x,0])),secondary={...primary};
const qids=new Set(),oids=new Set();
for(const q of data.questions){
  assert(!qids.has(q.id));qids.add(q.id);assert.equal(q.options.length,4);
  const seen=new Set();
  for(const field of [q.title,q.question])for(const lang of ['es','en'])assert(field[lang].trim());
  for(const o of q.options){
    assert(!oids.has(o.id));oids.add(o.id);assert.equal(Object.keys(o.weights).length,2);
    assert.deepEqual(Object.values(o.weights).sort(),[1,2]);
    for(const lang of ['es','en'])assert(o.text[lang].trim());
    for(const [id,w] of Object.entries(o.weights)){
      assert(clans.includes(id));assert(!seen.has(id));seen.add(id);
      (w===2?primary:secondary)[id]++;
    }
  }
  assert.equal(seen.size,8);
}
for(const c of clans){
  assert.equal(primary[c],4);assert.equal(secondary[c],4);
  assert.equal(primary[c]*2+secondary[c],data.settings.max_score_per_clan);
  for(const lang of ['es','en'])assert(data.reasons[c][lang].trim());
}
let state=314159;const rand=()=>{state=(Math.imul(state,1664525)+1013904223)>>>0;return state/2**32;};
const attempt=Q.createAttempt(data,rand);
const originalOrder=JSON.stringify(attempt.order);
assert.throws(()=>Q.analyze(data,attempt.answers));
assert.throws(()=>Q.setAnswer(data,attempt,'q01','q02_1'));
for(const q of data.questions){
 assert.deepEqual([...attempt.order[q.id]].sort(),q.options.map(o=>o.id).sort());
 Q.setAnswer(data,attempt,q.id,attempt.order[q.id][0]);
}
assert.equal(JSON.stringify(attempt.order),originalOrder);
const first=data.questions[0];
Q.setAnswer(data,attempt,first.id,first.options[1].id);
assert.equal(attempt.answers[first.id],first.options[1].id);
const result=Q.analyze(data,attempt.answers);
assert.equal(Object.values(result.scores).reduce((a,b)=>a+b,0),42);
assert.deepEqual(Q.analyze(data,attempt.answers),result);
assert.throws(()=>Q.analyze(data,{...attempt.answers,q01:'invalid'}));
assert.throws(()=>Q.analyze(data,{...attempt.answers,unknown:'q01_1'}));
const uniqueWinners=new Set();let tieLeaders=0,tieCutoff=0;
for(let i=0;i<20000;i++){
 const a={};
 for(const q of data.questions)a[q.id]=q.options[Math.floor(rand()*4)].id;
 const r=Q.analyze(data,a);
 assert.equal(Object.values(r.scores).reduce((x,y)=>x+y,0),42);
 assert(r.ranked.every(x=>x.score>=0&&x.score<=12));
 assert(r.recommendations.length>=3);
 assert.deepEqual(r.recommendations,r.ranked.filter(x=>x.score>=r.ranked[2].score));
 if(r.leaders.length===1)uniqueWinners.add(r.leaders[0].id);else tieLeaders++;
 if(r.recommendations.length>3)tieCutoff++;
}
assert.equal(uniqueWinners.size,14);assert(tieLeaders>0);assert(tieCutoff>0);
// Each clan can attain its maximum, since its exposures occur in eight distinct questions.
for(const id of clans){
 const a=Object.fromEntries(data.questions.map(q=>[q.id,(q.options.find(o=>o.weights[id])||q.options[0]).id]));
 assert.equal(Q.analyze(data,a).scores[id],12);
}
console.log('PASS: 14 clans, 14 questions, 56 options; primary/secondary 4+4 per clan, maximum 12; 42 points per attempt.');
console.log('PASS: validation, fixed per-attempt option order, overwrite, deterministic scores, cutoff ties.');
console.log('PASS: 20,000 simulated attempts; all 14 clans can be unique leaders; leader ties:',tieLeaders,'cutoff ties:',tieCutoff);
