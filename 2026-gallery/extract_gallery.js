/* Run in browser DevTools console on a PUBLISHED Squarespace gallery page.
   Scroll through all photos first; inspect output before updating manifest. */
(() => {
  const selectors=['.sqs-block-gallery','.gallery-grid-wrapper','.gallery-masonry-wrapper','.sqs-gallery','.gallery-block','[data-block-type="8"]'];
  const roots=[...new Set(selectors.flatMap(s=>[...document.querySelectorAll(s)]))];
  if(!roots.length){console.warn('No gallery container found. Inspect page markup and adjust selectors.');return;}
  const seen=new Set(), urls=[];
  for(const root of roots)for(const img of root.querySelectorAll('img')){
    const raw=img.getAttribute('data-image')||img.getAttribute('data-src')||img.getAttribute('src')||img.currentSrc;
    if(!raw||raw.startsWith('data:'))continue;
    try{
      const u=new URL(raw,location.href);
      if(u.hostname!=='images.squarespace-cdn.com')continue;
      u.search='';
      const url=u.toString();
      if(!seen.has(url)){seen.add(url);urls.push(url);}
    }catch{}
  }
  if(!urls.length){console.warn('No Squarespace CDN photos found; nothing downloaded.');return;}
  const records=urls.map((url,i)=>({id:i+1,filename:'CNO_2026_'+String(i+1).padStart(4,'0')+'.'+((new URL(url).pathname.match(/\.(jpe?g|png|webp|heic)$/i)||[])[1]||'jpg').toLowerCase(),url}));
  console.log('Extracted',records.length,'photos. Verify count, order, URLs and image quality before publishing.');console.table(records.slice(0,20));
  const href=URL.createObjectURL(new Blob([JSON.stringify(records,null,2)+'\n'],{type:'application/json'}));
  const a=document.createElement('a');a.href=href;a.download='cno_2026_gallery_extracted.json';document.body.appendChild(a);a.click();a.remove();setTimeout(()=>URL.revokeObjectURL(href),5000);
})();
