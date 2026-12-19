/* Reference implementation for the standalone preview and data tests.
 * Native Godot integration should replicate this algorithm, not embed JS. */
(function(root,factory){const api=factory();if(typeof module==='object'&&module.exports)module.exports=api;else root.ClanQuiz=api;})(typeof globalThis!=='undefined'?globalThis:this,function(){
  'use strict';
  function createAttempt(data,rng=Math.random){
    return {answers:{},order:Object.fromEntries(data.questions.map(q=>{
      const a=q.options.map(o=>o.id);
      if(data.settings.shuffle_options_once_per_attempt){
        for(let i=a.length-1;i>0;i--){const j=Math.floor(rng()*(i+1));[a[i],a[j]]=[a[j],a[i]];}
      }
      return [q.id,a];
    }))};
  }
  function setAnswer(data,attempt,questionId,optionId){
    const q=data.questions.find(x=>x.id===questionId);
    if(!q||!q.options.some(o=>o.id===optionId))throw new Error('Invalid question/option');
    attempt.answers[questionId]=optionId;
  }
  function analyze(data,answers){
    const scores=Object.fromEntries(data.eligible_clan_ids.map(id=>[id,0]));
    if(Object.keys(answers).length!==data.questions.length)throw new Error('Incomplete or invalid questionnaire');
    for(const q of data.questions){
      const o=q.options.find(x=>x.id===answers[q.id]);
      if(!o)throw new Error('Missing or invalid option '+q.id);
      for(const [id,points] of Object.entries(o.weights)){
        if(!Object.hasOwn(scores,id)||![1,2].includes(points))throw new Error('Invalid affinity weight');
        scores[id]+=points;
      }
    }
    const ranked=Object.entries(scores).map(([id,score])=>({id,score})).sort((a,b)=>b.score-a.score||(a.id<b.id?-1:a.id>b.id?1:0));
    const limit=Math.min(data.settings.recommendation_limit,ranked.length);
    const cutoff=ranked[limit-1].score;
    const recommendations=ranked.filter((x,i)=>i<limit||data.settings.include_ties_at_cutoff&&x.score===cutoff);
    return {scores,ranked,recommendations,leaders:ranked.filter(x=>x.score===ranked[0].score)};
  }
  return {createAttempt,setAnswer,analyze};
});
