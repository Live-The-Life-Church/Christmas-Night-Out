/* Run on a published 2026 Squarespace source gallery. Scroll through all photos.
   Strictly extracts numbered CNO JPEGs; location and ID come from filename,
   never the gallery position. Can be run on a page containing both locations. */
(() => {
  const selector='.sqs-block-gallery img,.gallery-grid-wrapper img,.gallery-masonry-wrapper img,.sqs-gallery img,.gallery-block img,[data-block-type="8"] img,.gallery-grid-item img,.gallery-masonry-item img,.gallery-section img';
  const images=[...document.querySelectorAll(selector)];
  if(!images.length){console.warn('No gallery images found. Check live gallery markup.');return;}
  const pattern=/^CNO_2026_(IN|OUT)_([0-9]+)\.(jpe?g)$/i;
  const records=new Map(),bad=[],conflicts=[];
  for(const img of images){
    let candidate=null;
    for(const value of [img.getAttribute('data-image'),img.getAttribute('data-original'),img.getAttribute('data-src'),img.currentSrc,img.getAttribute('src')]){
      if(!value)continue;
      try {
        const u=new URL(value,location.href);
        if(u.protocol!=='https:'||u.hostname!=='images.squarespace-cdn.com')continue;
        const filename=decodeURIComponent(u.pathname.split('/').pop());
        const m=filename.match(pattern);
        if(!m)continue;
        const id=Number(m[2]);if(!Number.isSafeInteger(id)||id<1)continue;
        u.searchParams.delete('format');u.hash='';
        candidate={id,location:m[1].toUpperCase()==='IN'?'inside':'outside',filename,url:u.href};break;
      }catch{}
    }
    if(!candidate){bad.push(img);continue;}
    const key=candidate.location+':'+candidate.id,old=records.get(key);
    if(old&&old.url!==candidate.url){conflicts.push({old,candidate});continue;}
    records.set(key,candidate);
  }
  if(bad.length||conflicts.length||!records.size){
    console.error('Extraction stopped. Unrecognized gallery images:',bad.length,'Conflicting IDs:',conflicts.length);
    console.log(bad.slice(0,10),conflicts.slice(0,10));
    console.warn('Verify renamed filenames appear in CDN URLs, gallery selectors, and lazy loading. Do not guess IDs from page order.');return;
  }
  const out=[...records.values()].sort((a,b)=>a.location.localeCompare(b.location)||a.id-b.id);
  console.table(out.slice(0,20));console.log('Inside:',out.filter(x=>x.location==='inside').length,'Outside:',out.filter(x=>x.location==='outside').length);
  const href=URL.createObjectURL(new Blob([JSON.stringify(out,null,2)+'\n'],{type:'application/json'}));
  const a=document.createElement('a');a.href=href;a.download='cno_2026_gallery_extracted_'+Date.now()+'.json';document.body.appendChild(a);a.click();a.remove();setTimeout(()=>URL.revokeObjectURL(href),5000);
  console.log('Compare total with upload count; merge batches using merge_manifest.ps1.');
})();
