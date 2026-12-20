const fs=require('fs'),path=require('path'),assert=require('assert'),{createCanvas,loadImage}=require('@napi-rs/canvas');
const C=require('./catalog.json'),R=require('./render.js'), assets=path.join(__dirname,'assets');
const cache={};async function raw(p){if(!cache[p.image]){let im=await loadImage(path.join(assets,p.image)),mask=await loadImage(path.join(assets,p.mask)),c=createCanvas(im.width,im.height),t=c.getContext('2d');t.drawImage(im,0,0);let a=t.getImageData(0,0,c.width,c.height).data;t.clearRect(0,0,c.width,c.height);t.drawImage(mask,0,0);let m=t.getImageData(0,0,c.width,c.height).data;cache[p.image]={a,m}}return cache[p.image]}
async function mat(part,p,b=false){const {a,m}=await raw(part);let d=R.renderMaterials(a,m,p,C,b);if(!b)d=R.warpEyes(d,part.width,part.height,part.eyes,C.eye_shapes.find(s=>s.id===p.eye_shape).scale);let c=createCanvas(part.width,part.height),t=c.getContext('2d'),im=t.createImageData(c.width,c.height);im.data.set(d);t.putImageData(im,0,0);return c}
async function composite(p,face){const part=C.parts[p.sex][p.hair_style],body=C.body[p.sex],h=await mat(part,p),b=await mat(body,p,true),pos=R.headPlacement(part,body),w=face?620:450,ht=face?690:1024,c=createCanvas(w,ht),t=c.getContext('2d');if(face){let s=2.4,center=(body.eyes[0][0]+body.eyes[1][0])/2;t.setTransform(s,0,0,s,w/2-center*s,-5)}else t.setTransform(1,0,0,1,-159,0);t.drawImage(h,pos.x,pos.y,part.width*pos.scale,part.height*pos.scale);t.drawImage(b,0,0);return c}
(async()=>{
let checks=0;
for(let sex of ['male','female'])for(let st of C.hair_styles){let part=C.parts[sex][st.id],{a,m}=await raw(part),p={...R.defaultProfile(C,'phalantas',sex),hair_style:st.id},base=R.renderMaterials(a,m,p,C);
 for(let [type,channel] of [['skin',0],['eye',1],['hair',2]])for(let sw of C[type+'_colors']){
  let cur=R.renderMaterials(a,m,{...p,[type+'_color']:sw.id},C);
  for(let i=0;i<cur.length;i+=4){assert(cur[i+3]===base[i+3]);if(!m[i+channel])assert(cur[i]===base[i]&&cur[i+1]===base[i+1]&&cur[i+2]===base[i+2]);}
  checks++;
 }
 for(const shape of C.eye_shapes){let d=R.warpEyes(base,512,512,part.eyes,shape.scale);assert(d.length===base.length);if(shape.scale!==1)assert(d.some((x,i)=>x!==base[i]));checks++}
}
console.log('PASS',checks,'independent color/eye-shape checks, alpha preserved for palette changes.');
let gallery=createCanvas(6*235,2*335),t=gallery.getContext('2d');t.fillStyle='#192532';t.fillRect(0,0,gallery.width,gallery.height);
let combos=[{skin_color:'fair',hair_color:'chestnut',eye_color:'brown',eye_shape:'natural'},{skin_color:'deep_brown',hair_color:'black',eye_color:'amber',eye_shape:'almond'},{skin_color:'tan',hair_color:'copper',eye_color:'sky',eye_shape:'open'},{skin_color:'dark',hair_color:'black',eye_color:'green',eye_shape:'natural'},{skin_color:'porcelain',hair_color:'platinum',eye_color:'blue',eye_shape:'almond'},{skin_color:'olive',hair_color:'green',eye_color:'gray',eye_shape:'natural'}];
for(let sy=0;sy<2;sy++)for(let i=0;i<6;i++){let sex=sy?'female':'male',p={...R.defaultProfile(C,'phalantas',sex),hair_style:C.hair_styles[i].id,...combos[i]};let c=await composite(p,true);t.drawImage(c,i*235,sy*335,235,262);t.fillStyle='#e7d4ae';t.font='17px Georgia';t.textAlign='center';t.fillText(C.hair_styles[i].label+' · '+(sy?'Chica':'Chico'),i*235+117,sy*335+286);t.fillStyle='#c2b9a2';t.font='14px Georgia';t.fillText(C.skin_colors.find(x=>x.id===p.skin_color).label,i*235+117,sy*335+309);}
fs.writeFileSync(path.join(__dirname,'muestras/RETRATOS.png'),gallery.toBuffer('image/png'));
let full=createCanvas(6*130,2*340),f=full.getContext('2d');f.fillStyle='#192532';f.fillRect(0,0,full.width,full.height);
for(let sy=0;sy<2;sy++)for(let i=0;i<6;i++){let sex=sy?'female':'male',p={...R.defaultProfile(C,'phalantas',sex),hair_style:C.hair_styles[i].id,...combos[i]},c=await composite(p,false);f.drawImage(c,i*130,sy*340,130,296);f.fillStyle='#e7d4ae';f.font='15px Georgia';f.textAlign='center';f.fillText(C.hair_styles[i].label,i*130+65,sy*340+320);}
fs.writeFileSync(path.join(__dirname,'muestras/CUERPOS.png'),full.toBuffer('image/png'));
console.log('Contact sheets written');
})().catch(e=>{console.error(e);process.exit(1)});
