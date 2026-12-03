// Modul: ustoz — ota-ona (sozlama: modullar.akkauntlar). Baza: yurt/sql/21-ustoz-farzandlari.sql
// Farzandi shu maktabda o'qiydigan ustoz O'Z AKKAUNTI bilan (ota-ona paroli kerak emas) bir bosishda farzandining
// ota-ona kabinetiga o'tadi va qaytadi. Farzand ustoz telefon raqami bo'yicha avtomatik topiladi yoki bosh admin
// «O'qituvchilar» bo'limida qo'lda bog'laydi. Oxirgi tanlangan profil shu qurilmada eslab qolinadi.
(function(){if(!ON('akkauntlar'))return;
const PM=()=>P+'pm_'+(ME&&ME.id),pmOn=()=>{try{return localStorage.getItem(PM())=='1'}catch(e){return false}},pmSet=v=>{try{v?localStorage.setItem(PM(),'1'):localStorage.removeItem(PM())}catch(e){}};
const ini=n=>String(n||'?').trim().split(/\s+/).slice(0,2).map(w=>w[0]||'').join('').toUpperCase();
const isTP=()=>!!ME&&!!ME._tp;                                   // ustoz hozir ota-ona kabinetida
const canTP=()=>!!ME&&ME.role=='teacher'&&!ME._bux&&!ME._obs&&(ME.kids||[]).length>0;
const NOSQL="Bu imkoniyat uchun Supabase'da yurt/sql/21-ustoz-farzandlari.sql ni ishga tushiring";
try{Object.keys(localStorage).filter(k=>k==P+'accs').forEach(k=>localStorage.removeItem(k))}catch(e){}   // eski (parolli) usuldan qolgan ma'lumot

// O'qituvchi yuklanganda: farzandlari ro'yxati; oxirgi marta ota-ona kabinetida bo'lgan bo'lsa — o'sha yerga qaytadi
const _lm=loadMe;loadMe=async function(uid){const r=await _lm.apply(this,arguments);
 try{if(ME&&ME.role=='teacher'&&!ME._bux&&!ME._obs){const{data,error}=await sb.rpc('my_kids');ME.kids=error?[]:(data||[]);if(canTP()&&pmOn())await toParent(true);else render()}}catch(e){}return r};
// Ota-ona kabinetiga o'tish (huquqlar bazada: o'z farzandlari bo'yicha ota-ona ko'radigan narsalar)
async function toParent(quiet){if(!canTP()){flash("Farzandingiz topilmadi. Farzandingiz ma'lumotida ota-ona telefoni sifatida sizning raqamingiz yozilishi kerak yoki bosh admin bog'laydi.");return}
 let sid=ME.student_id;if(!ME.kids.some(k=>k.id==sid)){sid=ME.kids[0].id;const{error}=await sb.rpc('switch_kid',{p_id:sid});if(error){flash(error.code=='PGRST202'?NOSQL:netMsg(error));return}}
 ME._t={roles:ME.roles,subj:ME.subj,cls:ME.cls};Object.assign(ME,{role:'parent',student_id:sid,_tp:1});pmSet(1);
 Object.assign(S,{pv:null,ps:null,pp:null,as:null,ah:false,tab:0,yt:null});const ch=$('chips');if(ch){ch.innerHTML='';ch.className='chips'}const sd=$('side');if(sd)sd.innerHTML='';document.body.classList.remove('hs-side');
 scrollTo(0,0);render();if(!quiet)flash('👨‍👧 Ota-ona kabineti: '+((ME.kids.find(k=>k.id==sid)||{}).full_name||''))}
async function toTeacher(){pmSet(0);Object.assign(S,{pv:null,ps:null,pp:null,tab:0});scrollTo(0,0);await loadMe(ME.id);flash("🎓 O'qituvchi profili")}
document.addEventListener('click',e=>{const b=e.target.closest('[data-tpgo]');if(!b||!ME)return;e.preventDefault();b.dataset.tpgo=='p'?toParent():toTeacher()});

// Yuqori paneldagi tugma (yurt/panel.js chaqiradi)
window.accBtn=function(){if(isTP())return `<button class="ac-btn" data-tpgo="t" title="O'qituvchi profiliga qaytish">${ic('cap')}<span>O'qituvchi profili</span></button>`;
 if(canTP())return `<button class="ac-btn" data-tpgo="p" title="Farzandingizning ota-ona kabineti">${ic('users')}<span>Ota-ona profili</span></button>`;return ''};

// O'qituvchi profili: salomlashish kartasi (qishda qor, kuzda barglar) va farzandlari
function teacherHero(){if(!ME||ME.role!='teacher'||ME._bux||ME._obs||S.as)return;const v=$('view');if(!v||v.querySelector('.ac-hero'))return;
 const t=nowT(),c=CL.find(x=>x.id==S.cls),rb=Object.entries(ME.roles||{}).filter(([,r])=>r=='rahbar').map(([id])=>CL.find(x=>x.id==+id)).filter(Boolean),first=String(ME.full_name||'').trim().split(/\s+/)[1]||ME.full_name||'';
 v.insertAdjacentHTML('afterbegin',`<section class="phero ac-hero">${typeof leaves=='function'?leaves():''}<div class="pav">${esc(ini(ME.full_name))}</div><div class="phi"><div class="pnm">Assalomu alaykum, ${esc(first)}!</div><div class="pkl">${t.wd}, ${t.lbl}${rb.length?' · Sinf rahbari: '+rb.map(x=>esc(clsLbl(x))).join(', '):''}</div>
  <div class="pst">${canTP()?`<button class="ac-hb" data-tpgo="p">${ic('users')}Ota-ona profili: ${ME.kids.map(k=>esc(k.full_name)).join(', ')}</button>`:`<span class="pch">${c?esc(clsLbl(c)):'Sinfni tanlang'}</span>`}</div></div></section>`)}
// Ota-ona kabinetida: qaytish tugmasi kartada ham
function tpBadge(){if(!isTP()||S.pv)return;const h=document.querySelector('#view .phero');if(!h||h.querySelector('.ac-hb'))return;const st=h.querySelector('.phi');
 if(st)st.insertAdjacentHTML('beforeend',`<button class="ac-hb" data-tpgo="t">${ic('cap')}O'qituvchi profiliga qaytish</button>`)}
const _r=render;render=function(){const p=_r.apply(this,arguments);Promise.resolve(p).then(()=>{try{teacherHero();tpBadge()}catch(e){}});return p};

// ===== Bosh admin: «O'qituvchilar» bo'limida ustozga farzandini bog'lash =====
function tkInject(){if(!ME||ME.role!='admin'||ME._obs||S.as!='oqit')return;document.querySelectorAll('#view .tch[id^="tch"]').forEach(el=>{if(el.querySelector('.tk-b'))return;const t=el.querySelector('.top');
 const nm=(el.querySelector('.tnm')||{}).value||'';if(t)t.insertAdjacentHTML('beforeend',`<button class="tab tk-b" data-tku="${el.id.slice(3)}" data-tkn="${esc(nm)}" title="Farzandi shu maktabda o'qisa — bog'lang">${ic('users')}Farzandlari</button>`)})}
new MutationObserver(()=>tkInject()).observe(document.getElementById('view')||document.body,{childList:true});
function modal(h){const o=document.createElement('div');o.className='ac-ov';o.innerHTML=`<div class="ac-m" role="dialog" aria-modal="true"><button class="ac-x" data-acx aria-label="Yopish">×</button>${h}</div>`;
 document.body.append(o);o.addEventListener('click',e=>{if(e.target==o||e.target.closest('[data-acx]'))o.remove()});return o}
async function tkList(u){const{data,error}=await sb.rpc('teacher_kids_of',{p_teacher:u});if(error)return `<div class="ac-n er">${esc(error.code=='PGRST202'?NOSQL:netMsg(error))}</div>`;
 return (data||[]).length?(data||[]).map(k=>`<div class="ac-it"><span class="ac-av">${esc(ini(k.full_name))}</span><span><b>${esc(k.full_name)}</b><small>${esc(k.class_name)} · ${k.via=='telefon'?"telefon raqami bo'yicha":"qo'lda bog'langan"}</small></span>${k.via!='telefon'?`<button class="ac-del" data-tkoff="${k.student_id}" title="Uzish">${ic('xc')}</button>`:''}</div>`).join(''):`<p class="mut">Hali farzand bog'lanmagan.</p>`}
async function tkModal(u,name){const m=modal(`<h3>${ic('users')}${esc(name)} — farzandlari</h3><p>Farzandining ota-ona telefoni sifatida ustoz raqami yozilgan bo'lsa, farzand o'zi topiladi. Aks holda shu yerda ism bo'yicha qidirib bog'lang. Ustoz o'z akkaunti bilan farzandining ota-ona kabinetini ochadi (parol kerak emas).</p>
 <div id="tkl" class="ac-menu"><div class="ld"><i class="spin"></i></div></div><label for="tkq">O'quvchini qidirish</label><input class="fld" id="tkq" placeholder="Ism yoki familiya (kamida 3 harf)" autocomplete="off"><div id="tkr" class="ac-menu" style="margin-top:8px"></div>`);
 m.dataset.u=u;$('tkl').innerHTML=await tkList(u);let tm;const q0=String(name||'').trim().split(/\s+/)[0].replace(/(ova|eva|va)$/i,'');
 const run=async v=>{const r=$('tkr');if(!r)return;if(v.length<3){r.innerHTML='';return}const{data}=await sb.from('students').select('id,full_name,class_id').ilike('full_name','%'+v.replace(/[%_,()]/g,' ')+'%').limit(12);
  r.innerHTML=(data||[]).filter(x=>{const c=CL.find(k=>k.id==x.class_id);return c&&mainCls(c)}).map(x=>`<div class="ac-it"><span class="ac-av">${esc(ini(x.full_name))}</span><span><b>${esc(x.full_name)}</b><small>${esc(clsLbl(CL.find(k=>k.id==x.class_id)))}</small></span><button class="tab" data-tkon="${x.id}">${ic('link')}Bog'lash</button></div>`).join('')||'<p class="mut">Topilmadi</p>'};
 m.querySelector('#tkq').addEventListener('input',e=>{clearTimeout(tm);const v=e.target.value.trim();tm=setTimeout(()=>run(v),300)});if(q0.length>=3){m.querySelector('#tkq').value=q0;run(q0)}}
document.addEventListener('click',async e=>{const b=e.target.closest('[data-tku]');if(b){tkModal(b.dataset.tku,b.dataset.tkn);return}
 const on=e.target.closest('[data-tkon],[data-tkoff]');if(!on)return;const m=on.closest('.ac-ov'),u=m&&m.dataset.u;if(!u)return;const add=!!on.dataset.tkon;
 if(!add&&!confirm("Farzand ustozdan uzilsinmi?"))return;on.disabled=true;const{error}=await sb.rpc('link_teacher_kid',{p_teacher:u,p_student:add?on.dataset.tkon:on.dataset.tkoff,p_on:add});on.disabled=false;
 if(error){flash(error.code=='PGRST202'?NOSQL:netMsg(error));return}flash(add?"✅ Bog'landi — ustoz qayta kirganda «Ota-ona profili» tugmasi chiqadi":"Uzildi");$('tkl').innerHTML=await tkList(u)});

const st=document.createElement('style');st.textContent=`
.ac-btn{flex:none;display:inline-flex;align-items:center;gap:8px;height:44px;padding:0 14px;border:0;border-radius:14px;font:inherit;font-size:13.5px;font-weight:700;cursor:pointer;color:#fff;background:linear-gradient(135deg,#f08c00,#e8590c);box-shadow:0 8px 18px -10px rgba(232,89,12,.8)}
.ac-hero{margin-bottom:14px}.ac-hero .pnm{font-size:20px}
.ac-hb{display:inline-flex;align-items:center;gap:8px;border:0;border-radius:999px;padding:8px 14px;margin-top:6px;font:inherit;font-size:13px;font-weight:700;cursor:pointer;background:#fff;color:#c2410c;box-shadow:0 6px 16px -8px rgba(0,0,0,.35)}
.ac-ov{position:fixed;inset:0;z-index:120;display:grid;place-items:center;padding:16px;background:rgba(15,23,42,.55)}
.ac-m{position:relative;width:min(480px,100%);max-height:calc(100vh - 32px);overflow:auto;padding:24px;border-radius:20px;background:var(--card);color:var(--ink);box-shadow:0 30px 60px -20px rgba(0,0,0,.5)}
.ac-m h3{margin:0 0 8px;font-size:19px;display:flex;align-items:center;gap:10px}.ac-m h3 .i{color:#e8590c}.ac-m>p{margin:0 0 12px;color:var(--mut);font-size:13.5px}
.ac-m label{display:block;margin:14px 0 4px;font-size:13px;font-weight:700}.ac-m .fld{width:100%;box-sizing:border-box}.ac-x{position:absolute;top:12px;right:12px;border:0;background:transparent;color:var(--mut);font-size:22px;cursor:pointer}
.ac-n{padding:10px 12px;border-radius:12px;background:var(--zb);font-size:13.5px}.ac-n.er{background:color-mix(in srgb,#e5484d 12%,var(--card))}
.ac-menu{display:grid;gap:8px}.ac-it{display:flex;align-items:center;gap:10px;padding:8px 10px;border:1px solid var(--ln);border-radius:14px}.ac-it>span:nth-child(2){flex:1;display:grid;min-width:0}.ac-it small{color:var(--mut);font-size:12px}
.ac-av{width:38px;height:38px;flex:none;border-radius:50%;display:grid;place-items:center;color:#fff;font-weight:800;font-size:13px;background:linear-gradient(135deg,#3d7bff,#0b47d9)}
.ac-del{flex:none;width:36px;height:36px;border:1px solid var(--ln);border-radius:10px;background:var(--card);color:var(--mut);cursor:pointer;display:grid;place-items:center}
@media (max-width:760px){.ac-btn{height:40px;padding:0 12px;font-size:12.5px;gap:6px}}`;document.head.append(st);
})();
