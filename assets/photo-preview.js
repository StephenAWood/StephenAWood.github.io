(() => {
 if (!window.HTMLDialogElement || !HTMLDialogElement.prototype.showModal) return;
 const dialog = document.createElement('dialog');
 dialog.className = 'photo-dialog'; dialog.setAttribute('aria-label','Photograph preview');
 dialog.innerHTML = '<button type="button" autofocus>Close ×</button><img alt=""><p></p><a target="_blank" rel="noopener">Open original</a>';
 document.body.append(dialog);
 const img = dialog.querySelector('img'), caption = dialog.querySelector('p'), original = dialog.querySelector('a');
 let trigger;
 function show(url, label, el) { trigger=el; img.src=url; img.alt=label; caption.textContent=label; original.href=url; dialog.showModal(); }
 dialog.querySelector('button').addEventListener('click',()=>dialog.close());
 dialog.addEventListener('click',e=>{if(e.target===dialog){const r=dialog.getBoundingClientRect();if(e.clientX<r.left||e.clientX>r.right||e.clientY<r.top||e.clientY>r.bottom)dialog.close();}});
 dialog.addEventListener('close',()=>{img.removeAttribute('src');trigger?.focus();});
 document.querySelectorAll('.article-body img').forEach(el=>{
 if(el.closest('a'))return;
 const a=document.createElement('a');a.href=el.src;a.className='photo-preview';el.before(a);a.append(el);el.dataset.preview='';
 });
 document.querySelectorAll('.photo-preview, .article-body a[href]').forEach(a=>{
 if(!/\.(jpe?g|png|webp|gif|avif)(?:[?#].*)?$/i.test(a.href))return;
 a.addEventListener('click',e=>{if(e.button!==0||e.metaKey||e.ctrlKey||e.shiftKey||e.altKey)return;e.preventDefault();show(a.href,a.querySelector('img')?.alt||a.textContent.trim(),a);});
 });
})();
