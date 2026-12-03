// Modul: bitta qurilmada bir nechta akkaunt (sozlama: modullar.akkauntlar).
// Farzandi shu maktabda o'qiydigan ustoz o'qituvchi profili va ota-ona profilini BITTA QURILMADAN boshqaradi:
// ota-ona akkaunti bir marta ulanadi (telefon + parol yoki yangi akkaunt), keyin bir bosishda almashtiriladi.
// Har bir profil o'z huquqlari bilan ishlaydi (ota-ona kabineti to'liq: reyting, jonli dars, baholar, to'lov, so'rovnoma).
// Sessiyalar faqat shu qurilmada saqlanadi; «Chiqish» bosilganda hammasi o'chiriladi.
(function(){if(!ON('akkauntlar'))return;
const KEY_A=P+'accs',RN={teacher:"O'qituvchi",parent:'Ota-ona',admin:'Administrator'};
const rd=()=>{try{return JSON.parse(localStorage.getItem(KEY_A)||'{}')||{}}catch(e){return{}}},wr=o=>{try{localStorage.setItem(KEY_A,JSON.stringify(o))}catch(e){}};
const others=()=>{const A=rd();return Object.values(A).filter(a=>ME&&a.uid!=ME.id&&a.sess&&a.sess.refresh_token)};
const ini=n=>String(n||'?').trim().split(/\s+/).slice(0,2).map(w=>w[0]||'').join('').toUpperCase();
const kindOf=()=>!ME?'':ME._bux||ME._obs||ME.role=='admin'?'':ME.role;   // faqat o'qituvchi va ota-ona almashadi
// Joriy akkaunt ma'lumotini yangilab boradi (sessiya tokenlari faqat almashtirishda saqlanadi)
function remember(){if(!ME||!kindOf())return;const A=rd(),a=A[ME.id]||{};A[ME.id]={...a,uid:ME.id,role:ME.role,name:ME.full_name||a.name||'',phone:ME.phone||a.phone||'',at:Date.now()};wr(A)}
const _lm=loadMe;loadMe=async function(uid){const r=await _lm.apply(this,arguments);try{remember()}catch(e){}return r};
const _so=signOut;signOut=async function(){wr({});return _so.apply(this,arguments)};

// ===== Almashtirish =====
async function switchTo(uid){const A=rd(),t=A[uid];if(!t||!t.sess){flash('Akkaunt topilmadi — qayta ulang');return}
 $('view').innerHTML='<div class="ld"><i class="spin"></i>Profil almashtirilmoqda…</div>';
 try{const{data:{session:cur}}=await sb.auth.getSession();if(cur&&ME&&A[ME.id])A[ME.id].sess={access_token:cur.access_token,refresh_token:cur.refresh_token};wr(A);
  const{data,error}=await sb.auth.setSession({access_token:t.sess.access_token,refresh_token:t.sess.refresh_token});
  if(error||!data||!data.session){const B=rd();if(B[uid])delete B[uid].sess;wr(B);flash(`${t.name||'Akkaunt'}: sessiya eskirgan — qayta ulang`);
   if(cur)await sb.auth.setSession({access_token:cur.access_token,refresh_token:cur.refresh_token});await loadMe(ME.id);return}
  const B=rd();if(B[uid])B[uid].sess={access_token:data.session.access_token,refresh_token:data.session.refresh_token};wr(B);
  Object.assign(S,{pv:null,ps:null,pp:null,as:null,ah:false,tab:0,yt:null,kidv:null});document.querySelectorAll('.hy-ov,.bz-ov,.pw-ov,.ac-ov').forEach(x=>x.remove());
  const ch=$('chips');if(ch){ch.innerHTML='';ch.className='chips'}const sd=$('side');if(sd)sd.innerHTML='';document.body.classList.remove('hs-side');
  scrollTo(0,0);await loadMe(uid);flash(`✅ ${RN[(rd()[uid]||{}).role]||''} profili: ${(rd()[uid]||{}).name||''}`)}catch(e){flash(netMsg(e));if(ME)await loadMe(ME.id)}}

// ===== Ota-ona profilini ulash (ustoz uchun) =====
function modal(h){const o=document.createElement('div');o.className='ac-ov';o.innerHTML=`<div class="ac-m" role="dialog" aria-modal="true"><button class="ac-x" data-acx aria-label="Yopish">×</button>${h}</div>`;
 document.body.append(o);o.addEventListener('click',e=>{if(e.target==o||e.target.closest('[data-acx]'))o.remove()});return o}
async function linkParent(){const ph=PE(ME.phone||'');let st='none';if(ph){const r=await sb.rpc('phone_status',{p_phone:ph}).then(x=>x,()=>({}));st=r.data||'none'}
 const m=modal(`<h3>${ic('users')}Ota-ona profilini ulash</h3>
  <p>Farzandingiz ham shu maktabda o'qisa, uning ota-ona profilini shu qurilmaga ulang. Keyin o'qituvchi va ota-ona profillari orasida bir bosishda o'tasiz — chiqib-kirish shart emas.</p>
  ${st=='free'?`<div class="ac-n ok">${ic('check')}<span>Sizning raqamingiz (${fph(ph)}) farzandingiz ma'lumotida ota-ona telefoni sifatida yozilgan, lekin ota-ona akkaunti hali ochilmagan. Pastda yangi parol o'ylab toping — akkaunt ochiladi.</span></div>`
   :st=='taken'?`<div class="ac-n">${ic('info')}<span>Raqamingiz (${fph(ph)}) bilan ota-ona akkaunti allaqachon bor. Ota-ona parolini kiriting.</span></div>`
   :`<div class="ac-n">${ic('info')}<span>Farzandingiz ma'lumotida qaysi telefon raqami ota-ona telefoni sifatida yozilgan bo'lsa, o'sha raqam va uning ota-ona parolini kiriting (masalan, turmush o'rtog'ingiz raqami).</span></div>`}
  <label for="acp">Ota-ona telefoni</label><input class="fld" id="acp" type="tel" inputmode="tel" value="${esc(st!='none'?fph(ph):'')}" placeholder="+998 90 123 45 67">
  <label for="acw">${st=='free'?"Ota-ona profili uchun yangi parol (kamida 6 belgi)":'Ota-ona paroli'}</label><input class="fld" id="acw" type="password" autocomplete="${st=='free'?'new-password':'current-password'}">
  <label class="ac-sh"><input type="checkbox" id="acs"> Parolni ko'rsatish</label>
  <button class="btn" data-acgo="${st=='free'?'new':'in'}">${ic('link')}${st=='free'?"Ota-ona akkauntini ochish va ulash":'Ulash'}</button><div id="acm"></div>
  <p class="ac-f">Parol unutilgan bo'lsa — kirish oynasidagi «Parolni unutdingizmi?» orqali tiklanadi.</p>`);
 m.addEventListener('change',e=>{if(e.target.id=='acs')$('acw').type=e.target.checked?'text':'password'});
 m.addEventListener('click',async e=>{const g=e.target.closest('[data-acgo]');if(!g)return;const say=(t,c)=>$('acm').innerHTML=`<div class="ac-n ${c||'er'}">${t}</div>`;
  const p=PE($('acp').value),pw=$('acw').value;if(!p){say("Telefon raqamni to'liq yozing (9 ta raqam)");return}if(pw.length<6){say("Parol kamida 6 belgidan iborat bo'lsin");return}
  g.disabled=true;try{const tmp=supabase.createClient(API,KEY,{auth:{persistSession:false,autoRefreshToken:false,storageKey:'tmp-acc'}});let r;
   if(g.dataset.acgo=='new'){const s=await tmp.rpc('phone_status',{p_phone:p});if(s.data=='none'){say("Bu raqam maktab ro'yxatida ota-ona telefoni sifatida yozilmagan. Sinf rahbaridan farzandingiz ma'lumotiga raqamingizni yozishni so'rang.");return}
    r=await tmp.auth.signUp({email:EM('p',p),password:pw});if(r.error&&/registered|exists/i.test(r.error.message))r=await tmp.auth.signInWithPassword({email:EM('p',p),password:pw});
    if(r.error){say(authBad(r.error)||esc(r.error.message));return}if(!r.data.session){say("Admin Supabase'da «Confirm email» ni o'chirishi kerak");return}
    const{error:e2}=await tmp.rpc('register_parent',{p_name:ME.full_name||'',p_phone:p});if(e2){say(esc(netMsg(e2)));return}}
   else{r=await tmp.auth.signInWithPassword({email:EM('p',p),password:pw});if(r.error){say(authBad(r.error)||"Telefon yoki parol noto'g'ri. Ota-ona akkaunti bo'lmasa, avval «Ro'yxatdan o'tish» kerak.");return}}
   const ses=r.data.session,pr=await tmp.from('profiles').select('role,full_name,student_id').eq('id',ses.user.id).single();
   if(pr.error||!pr.data||pr.data.role!='parent'){say("Bu akkaunt ota-ona akkaunti emas (yoki farzand hali bog'lanmagan).");return}
   const A=rd();A[ses.user.id]={uid:ses.user.id,role:'parent',name:pr.data.full_name||'Ota-ona',phone:p,at:Date.now(),sess:{access_token:ses.access_token,refresh_token:ses.refresh_token}};wr(A);
   say(`✅ Ota-ona profili ulandi. Endi «${ic('users')} Ota-ona profili» tugmasi bilan o'tasiz.`,'ok');S.acN=0;
   setTimeout(()=>{m.remove();render()},900)}catch(x){say(esc(netMsg(x)))}finally{g.disabled=false}})}
const fph=p=>{const d=String(p||'').replace(/\D/g,'').slice(-9);return d.length==9?`+998 ${d.slice(0,2)} ${d.slice(2,5)} ${d.slice(5,7)} ${d.slice(7)}`:esc(p||'')};

// ===== Yuqori paneldagi tugma (yurt/panel.js chaqiradi) =====
window.accBtn=function(){if(!ME||!kindOf())return '';const L=others();if(!L.length)return ME.role=='teacher'?`<button class="ac-btn add" data-acadd title="Farzandingiz ham shu maktabda o'qisa — ota-ona profilini ulang">${ic('users')}<span>Ota-ona profilini ulash</span></button>`:'';
 const t=L.sort((a,b)=>(b.at||0)-(a.at||0))[0];return `<button class="ac-btn" data-acsw="${t.uid}" title="${esc(t.name)} — ${RN[t.role]||''} profiliga o'tish">${ic(t.role=='parent'?'users':'cap')}<span>${t.role=='parent'?'Ota-ona profili':"O'qituvchi profili"}</span>${L.length>1?`<em>+${L.length-1}</em>`:''}</button>`};
document.addEventListener('click',e=>{const s=e.target.closest('[data-acsw]');if(s){e.preventDefault();const L=others();if(L.length>1&&!e.target.closest('.ac-menu'))return menu();switchTo(s.dataset.acsw);return}
 if(e.target.closest('[data-acadd]')){e.preventDefault();linkParent();return}
 const u=e.target.closest('[data-acdel]');if(u){const A=rd();const n=(A[u.dataset.acdel]||{}).name;if(!confirm(`${n||'Akkaunt'} shu qurilmadan uzilsinmi?`))return;delete A[u.dataset.acdel];wr(A);document.querySelectorAll('.ac-ov').forEach(x=>x.remove());render()}});
function menu(){const L=others();modal(`<h3>${ic('users')}Profilni tanlang</h3><div class="ac-menu"><div class="ac-it on"><span class="ac-av">${esc(ini(ME.full_name))}</span><span><b>${esc(ME.full_name||'')}</b><small>${RN[ME.role]||''} · hozir shu profil</small></span></div>
 ${L.map(a=>`<div class="ac-it"><button class="ac-go" data-acsw="${a.uid}"><span class="ac-av">${esc(ini(a.name))}</span><span><b>${esc(a.name||'')}</b><small>${RN[a.role]||''} profili</small></span>${ic('arr')}</button><button class="ac-del" data-acdel="${a.uid}" title="Shu qurilmadan uzish">${ic('xc')}</button></div>`).join('')}</div>
 ${ME.role=='teacher'?`<button class="tab" data-acadd style="margin-top:12px">${ic('users')}Yana ota-ona profilini ulash</button>`:''}`)}

// ===== O'qituvchi profili: salomlashish kartasi (qishda qor, kuzda barglar) va ota-ona profiliga o'tish =====
async function teacherHero(){if(!ME||ME.role!='teacher'||ME._bux||ME._obs||S.as)return;const v=$('view');if(!v||v.querySelector('.ac-hero'))return;
 const t=nowT(),c=CL.find(x=>x.id==S.cls),rb=Object.entries(ME.roles||{}).filter(([,r])=>r=='rahbar').map(([id])=>CL.find(x=>x.id==+id)).filter(Boolean),L=others(),first=String(ME.full_name||'').trim().split(/\s+/)[1]||ME.full_name||'';
 let hint='';if(!L.length){if(S.acN==null&&ME.phone){const r=await sb.rpc('phone_status',{p_phone:PE(ME.phone)}).then(x=>x,()=>({}));S.acN=r.data&&r.data!='none'?1:0}if(S.acN)hint=`<button class="ac-hb" data-acadd>${ic('users')}Farzandingiz ham shu maktabda o'qiydi — ota-ona profilini ulash</button>`}
 if(!v.isConnected||v.querySelector('.ac-hero'))return;
 v.insertAdjacentHTML('afterbegin',`<section class="phero ac-hero">${typeof leaves=='function'?leaves():''}<div class="pav">${esc(ini(ME.full_name))}</div><div class="phi"><div class="pnm">Assalomu alaykum, ${esc(first)}!</div><div class="pkl">${t.wd}, ${t.lbl}${rb.length?' · Sinf rahbari: '+rb.map(x=>esc(clsLbl(x))).join(', '):''}</div>
  <div class="pst">${L.length?L.map(a=>`<button class="ac-hb" data-acsw="${a.uid}">${ic(a.role=='parent'?'users':'cap')}${a.role=='parent'?'Ota-ona profili':"O'qituvchi profili"}: ${esc(a.name)}</button>`).join(''):hint||`<span class="pch">${c?esc(clsLbl(c)):'Sinfni tanlang'}</span>`}</div></div></section>`)}
const _r=render;render=function(){const p=_r.apply(this,arguments);Promise.resolve(p).then(()=>teacherHero().catch(()=>{}));return p};

const st=document.createElement('style');st.textContent=`
.ac-btn{flex:none;display:inline-flex;align-items:center;gap:8px;height:44px;padding:0 14px;border:0;border-radius:14px;font:inherit;font-size:13.5px;font-weight:700;cursor:pointer;color:#fff;background:linear-gradient(135deg,#f08c00,#e8590c);box-shadow:0 8px 18px -10px rgba(232,89,12,.8)}
.ac-btn.add{background:var(--card);color:#c2410c;border:1px solid color-mix(in srgb,#e8590c 35%,var(--ln));box-shadow:var(--sh)}
.ac-btn em{font-style:normal;font-size:11px;padding:1px 6px;border-radius:999px;background:rgba(255,255,255,.3)}
.ac-hero{margin-bottom:14px}.ac-hero .pnm{font-size:20px}
.ac-hb{display:inline-flex;align-items:center;gap:8px;border:0;border-radius:999px;padding:8px 14px;font:inherit;font-size:13px;font-weight:700;cursor:pointer;background:#fff;color:#c2410c;box-shadow:0 6px 16px -8px rgba(0,0,0,.35)}
.ac-ov{position:fixed;inset:0;z-index:120;display:grid;place-items:center;padding:16px;background:rgba(15,23,42,.55)}
.ac-m{position:relative;width:min(460px,100%);max-height:calc(100vh - 32px);overflow:auto;padding:24px;border-radius:20px;background:var(--card);color:var(--ink);box-shadow:0 30px 60px -20px rgba(0,0,0,.5)}
.ac-m h3{margin:0 0 8px;font-size:20px;display:flex;align-items:center;gap:10px}.ac-m h3 .i{color:#e8590c}.ac-m>p{margin:0 0 12px;color:var(--mut);font-size:14px}
.ac-m label{display:block;margin:10px 0 4px;font-size:13px;font-weight:700}.ac-m .fld{width:100%;box-sizing:border-box}.ac-m .ac-sh{display:flex;gap:8px;align-items:center;font-weight:500}
.ac-m .btn{width:100%;justify-content:center;margin-top:14px}.ac-x{position:absolute;top:12px;right:12px;border:0;background:transparent;color:var(--mut);font-size:22px;cursor:pointer}
.ac-n{display:flex;gap:10px;align-items:flex-start;margin:6px 0;padding:10px 12px;border-radius:12px;background:var(--zb);font-size:13.5px}.ac-n .i{flex:none;margin-top:2px}
.ac-n.ok{background:color-mix(in srgb,#12a150 12%,var(--card))}.ac-n.er{background:color-mix(in srgb,#e5484d 12%,var(--card))}.ac-f{margin:12px 0 0;color:var(--mut);font-size:12.5px}
.ac-menu{display:grid;gap:8px}.ac-it{display:flex;align-items:center;gap:8px}.ac-it.on{padding:10px 12px;border-radius:14px;background:var(--zb)}.ac-it>span:last-child{display:grid}
.ac-go{flex:1;display:flex;align-items:center;gap:12px;padding:10px 12px;border:1px solid var(--ln);border-radius:14px;background:var(--card);color:var(--ink);font:inherit;text-align:left;cursor:pointer}
.ac-go span:nth-child(2){flex:1;display:grid}.ac-go small,.ac-it small{color:var(--mut);font-size:12px}
.ac-av{width:40px;height:40px;flex:none;border-radius:50%;display:grid;place-items:center;color:#fff;font-weight:800;background:linear-gradient(135deg,#3d7bff,#0b47d9)}
.ac-del{flex:none;width:40px;height:40px;border:1px solid var(--ln);border-radius:12px;background:var(--card);color:var(--mut);cursor:pointer;display:grid;place-items:center}
@media (max-width:760px){.ac-btn{height:40px;padding:0 12px;font-size:12.5px;gap:6px}}`;document.head.append(st);
})();
