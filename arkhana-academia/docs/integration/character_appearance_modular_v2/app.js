const $=id=>document.getElementById(id);
let p=ArkhanaRender.defaultProfile(catalog),mode='full',ready=false,thumbSex=null;
let rawCache={},images={},renderCache=new Map();
function canvas(w,h){let c=document.createElement('canvas');c.width=w;c.height=h;return c}
function setData(c,d){const t=c.getContext('2d',{willReadFrequently:true}),im=t.createImageData(c.width,c.height);im.data.set(d);t.putImageData(im,0,0)}
function extract(img){const c=canvas(img.width,img.height),t=c.getContext('2d',{willReadFrequently:true});t.drawImage(img,0,0);return t.getImageData(0,0,c.width,c.height).data}
function material(part,profile,isBody){const key=[part.image,profile.skin_color,isBody?'':profile.hair_color,isBody?'':profile.eye_color,isBody?'':profile.eye_shape].join(':');
 if(renderCache.has(key))return renderCache.get(key);
 if(!rawCache[part.image])rawCache[part.image]={image:extract(images[part.image]),mask:extract(images[part.mask])};
 const data=rawCache[part.image];let pix=ArkhanaRender.renderMaterials(data.image,data.mask,profile,catalog,isBody);
 if(!isBody)pix=ArkhanaRender.warpEyes(pix,part.width,part.height,part.eyes,catalog.eye_shapes.find(s=>s.id===profile.eye_shape).scale);
 const c=canvas(part.width,part.height);setData(c,pix);
 renderCache.set(key,c);if(renderCache.size>45)renderCache.delete(renderCache.keys().next().value);return c;
}
function composite(profile,view){const part=catalog.parts[profile.sex][profile.hair_style],body=catalog.body[profile.sex],h=material(part,profile,false),b=material(body,profile,true),pos=ArkhanaRender.headPlacement(part,body);
  // One common world coordinate system for both views. The portrait renders the original high-detail head,
  // not a magnification of the low-res full figure. Collar occludes the neck naturally.
  const isFace=view==='face',w=isFace?620:450,ht=isFace?690:1024,c=canvas(w,ht),t=c.getContext('2d');
  if(isFace){const s=2.40;const center=(body.eyes[0][0]+body.eyes[1][0])/2;
    t.setTransform(s,0,0,s,w/2-center*s,-5);
  }else t.setTransform(1,0,0,1,-159,0);
  t.drawImage(h,pos.x,pos.y,part.width*pos.scale,part.height*pos.scale);
  t.drawImage(b,0,0);
  return c;
}
function paint(){if(!ready)return;const full=composite(p,mode),c=$('view'),t=c.getContext('2d');c.width=full.width;c.height=full.height;t.drawImage(full,0,0);$('stage').classList.toggle('face',mode==='face');$('stage').classList.toggle('full',mode==='full');$('view').setAttribute('aria-label','Vista de '+clans.find(x=>x.id===p.clan_id).name+', '+(p.sex==='male'?'chico':'chica')+', '+catalog.hair_styles.find(x=>x.id===p.hair_style).label)}
function get(k){return catalog[k].find(x=>x.id===p[k.replace('_colors','_color').replace('_styles','_style').replace('_shapes','_shape')])}
function sync(){let clan=clans.find(c=>c.id===p.clan_id);$('clan').value=p.clan_id;$('clan-name').textContent=clan.name;$('emblem').src=clan.emblem;$('emblem').alt='Emblema '+clan.name;
 for(const [sel,key] of [['sex','sex'],['view','view'],['style','hair_style'],['eye-shape','eye_shape']])document.querySelectorAll('[data-'+sel+']').forEach(b=>b.setAttribute('aria-pressed',String(b.getAttribute('data-'+sel)===(key==='view'?mode:p[key]))));
 $('hair-style-label').textContent=get('hair_styles').label;
 for(const type of ['hair','eye','skin']){$(type+'-color-label').textContent=get(type+'_colors').label;document.querySelectorAll('[data-color-type="'+type+'"]').forEach(b=>{b.setAttribute('aria-pressed',String(b.dataset.color===p[type+'_color']));b.disabled=type==='hair'&&p.hair_style==='bald'})}
 $('hair-palette').classList.toggle('disabled',p.hair_style==='bald');
 $('hint').textContent=p.hair_style==='bald'?'El tono de cabello queda guardado al volver a elegir un peinado.':'Los rasgos del clan son iniciales y pueden modificarse.';
 if(ready&&thumbSex!==p.sex){thumbSex=p.sex;for(const b of document.querySelectorAll('[data-style]')){const st=b.dataset.style,c=b.querySelector('canvas'),t=c.getContext('2d'),prof={...ArkhanaRender.defaultProfile(catalog,'phalantas',p.sex),hair_style:st};const h=material(catalog.parts[p.sex][st],prof,false);t.clearRect(0,0,c.width,c.height);t.drawImage(h,0,0,c.width,c.height);}}
 paint();
}
let scheduled=false;function update(){if(scheduled)return;scheduled=true;requestAnimationFrame(()=>{scheduled=false;sync()})}
function resize(){document.documentElement.style.setProperty('--scale',ArkhanaRender.fitViewport(innerWidth,innerHeight))}
function initialize(){
 for(const c of clans){const o=document.createElement('option');o.value=c.id;o.textContent=c.name;$('clan').append(o)}
 for(const st of catalog.hair_styles){const b=document.createElement('button');b.dataset.style=st.id;b.type='button';b.title=st.label;const v=canvas(112,112),l=document.createElement('span');l.textContent=st.label;b.append(v,l);b.onclick=()=>{p.hair_style=st.id;update()};$('styles').append(b)}
 for(const s of catalog.eye_shapes){const b=document.createElement('button');b.dataset.eyeShape=s.id;b.type='button';b.title='Forma '+s.label+' de los ojos';b.textContent=s.label;b.onclick=()=>{p.eye_shape=s.id;update()};$('eye-shapes').append(b)}
 for(const type of ['hair','eye','skin'])for(const ch of catalog[type+'_colors']){let b=document.createElement('button');b.type='button';b.className='swatch';b.dataset.colorType=type;b.dataset.color=ch.id;b.style.setProperty('--color',ch.hex);b.title=ch.label;b.setAttribute('aria-label',ch.label);b.onclick=()=>{if(!b.disabled){p[type+'_color']=ch.id;update()}};$(type+'-colors').append(b)}
 $('clan').onchange=()=>{p=ArkhanaRender.defaultProfile(catalog,$('clan').value,p.sex);update()};
 document.querySelectorAll('[data-sex]').forEach(b=>b.onclick=()=>{p.sex=b.dataset.sex;update()});document.querySelectorAll('[data-view]').forEach(b=>b.onclick=()=>{mode=b.dataset.view;update()});
 $('reset').onclick=()=>{p=ArkhanaRender.defaultProfile(catalog,p.clan_id,p.sex);update()};
 $('random').onclick=()=>{const choose=v=>v[Math.floor(Math.random()*v.length)].id;p={...p,hair_style:choose(catalog.hair_styles),hair_color:choose(catalog.hair_colors),eye_color:choose(catalog.eye_colors),skin_color:choose(catalog.skin_colors),eye_shape:choose(catalog.eye_shapes)};update()};
 $('confirm').onclick=()=>{if(!ready||!ArkhanaRender.validateProfile(p,catalog,clans.map(c=>c.id)))return;$('chosen').textContent=[clans.find(c=>c.id===p.clan_id).name,p.sex==='male'?'Chico':'Chica',get('hair_styles').label,get('eye_colors').label,get('eye_shapes').label,get('skin_colors').label].join(' · ');$('summary').hidden=false;$('close').focus()};
 $('close').onclick=()=>{$('summary').hidden=true;$('confirm').focus()};document.addEventListener('keydown',e=>{if(e.key==='Escape'&&!$('summary').hidden)$('close').click()});
 $('export').onclick=()=>{let data=JSON.stringify({appearance_profile:p},null,2),url=URL.createObjectURL(new Blob([data],{type:'application/json'})),a=document.createElement('a');a.href=url;a.download='arkhana_aspecto_v3.json';a.click();setTimeout(()=>URL.revokeObjectURL(url),2000)};
 $('fullscreen').onclick=async()=>{try{if(document.fullscreenElement)await document.exitFullscreen();else await document.documentElement.requestFullscreen()}catch{}};
 document.addEventListener('fullscreenchange',()=>{$('fullscreen').textContent=document.fullscreenElement?'Salir de pantalla completa':'Pantalla completa';resize()});
 window.addEventListener('resize',resize);resize();sync();Promise.all(Object.entries(textures).map(([k,url])=>new Promise((resolve,reject)=>{let im=new Image();im.onload=()=>{images[k]=im;resolve()};im.onerror=()=>reject(Error('No se pudo cargar '+k));im.src=url}))).then(()=>{ready=true;sync()}).catch(e=>{$('error').textContent=e.message;$('error').hidden=false});
}
initialize();
