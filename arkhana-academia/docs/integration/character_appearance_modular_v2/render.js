/* ARKHANA appearance V2: deterministic raster compositor; pure reference for Godot. */
const ArkhanaRender=(()=>{
 const clamp=(n,lo=0,hi=255)=>Math.max(lo,Math.min(hi,n));
 const hex=s=>[parseInt(s.slice(1,3),16),parseInt(s.slice(3,5),16),parseInt(s.slice(5,7),16)];
 const luma=(r,g,b)=>.2126*r+.7152*g+.0722*b;
 const palette=(cat,k,id)=>cat[k].find(c=>c.id===id);
 const mix=(d,i,v,w)=>{for(let z=0;z<3;z++)d[i+z]=Math.round(clamp(d[i+z]*(1-w)+v[z]*w))};
 const shadowTint=(v,target,ref,gamma)=>{const a=Math.pow(Math.max(.02,luma(...v)/ref),gamma); return target.map(t=>clamp(t*a))};
 function skinTint(v,target){
   const ref=[244,190,152]; // proportional transfer, with warm natural shadows from the original art
   return v.map((x,j)=>clamp(target[j]+(x-ref[j])*(.55+.45*target[j]/ref[j])));
 }
 function renderMaterials(raw,mask,p,cat,isBody=false){
   const d=new Uint8ClampedArray(raw);
   const sc=hex(palette(cat,'skin_colors',p.skin_color).hex),ec=hex(palette(cat,'eye_colors',p.eye_color).hex),hc=hex(palette(cat,'hair_colors',p.hair_color).hex);
   for(let i=0;i<d.length;i+=4){if(!raw[i+3])continue;
     const v=[raw[i],raw[i+1],raw[i+2]];
     if(p.skin_color!=='fair'&&mask[i])mix(d,i,skinTint(v,sc),mask[i]/255);
     if(!isBody&&mask[i+1])mix(d,i,shadowTint(v,ec,86,.88),mask[i+1]/255);
     if(!isBody&&mask[i+2])mix(d,i,shadowTint(v,hc,81,.96),mask[i+2]/255);
   }return d;
 }
 // Mild, feathered local deformation of the complete eye, including eyelid and iris.
 // Source and destination use same coordinate grid. No pasted iris/duplicate outline.
 function warpEyes(d,w,h,eyes,scale){
   if(scale===1)return d;
   let out=new Uint8ClampedArray(d);
   for(const [cx,cy] of eyes){
    const rx=40,ry=37;
    for(let y=Math.max(0,Math.floor(cy-ry));y<Math.min(h,cy+ry);y++)for(let x=Math.max(0,Math.floor(cx-rx));x<Math.min(w,cx+rx);x++){
     const dx=(x-cx)/rx,dy=(y-cy)/ry,q=dx*dx+dy*dy;
     if(q>=1)continue;
     const weight=(1-q)**2;
     const fy=clamp(cy+(y-cy)*(1+(1/scale-1)*weight),0,h-2);
     let y0=Math.floor(fy),f=fy-y0,i=(y*w+x)*4,j=(y0*w+x)*4;
     for(let k=0;k<4;k++)out[i+k]=d[j+k]*(1-f)+d[j+w*4+k]*f;
    }
   }return out;
 }
 function defaultProfile(c,clan='phalantas',sex='male'){return {version:3,clan_id:clan,sex,...c.base_defaults,...(c.clan_defaults[clan]||{})}}
 function validateProfile(p,c,clans){return !!p&&p.version===3&&clans.includes(p.clan_id)&&['male','female'].includes(p.sex)&&c.hair_styles.some(v=>v.id===p.hair_style)&&c.eye_shapes.some(v=>v.id===p.eye_shape)&&['skin','eye','hair'].every(k=>c[k+'_colors'].some(v=>v.id===p[k+'_color']))}
 function headPlacement(part,body){
   const [l,r]=part.eyes,[a,b]=body.eyes;
   const scale=(b[0]-a[0])/(r[0]-l[0]);return {scale,x:a[0]-l[0]*scale,y:a[1]-l[1]*scale};
 }
 function fitViewport(w,h){return Math.min(w/1280,h/720)}
 return {hex,palette,renderMaterials,warpEyes,defaultProfile,validateProfile,headPlacement,fitViewport};
})();
if(typeof module!=='undefined')module.exports=ArkhanaRender;
