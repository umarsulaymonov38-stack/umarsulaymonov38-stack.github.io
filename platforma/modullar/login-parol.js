// ===== Login va parollar — koordinator (sinf rahbari) o'quvchi oilasining parolini tiklab beradi =====
// Koordinator o'z sinfidagi har bir oilani ko'radi: telefon (login), akkaunt holati, oxirgi kirish, kod holati.
// «Parolni tiklash» → 6 xonali bir martalik kod (24 soat). Ota-ona kod bilan O'ZI yangi parol qo'yadi — parolni hech kim bilmaydi.
// Bosh admin va «parol» ruxsati bor xodim — barcha sinflar. Har bir berilgan kod jurnalga yoziladi.
// Baza: yurt/sql/34-login-parol-koordinator.sql (19-SQL ustiga). Ishga tushmagan bo'lsa — bo'lim yo'l-yo'riq ko'rsatadi.
(()=>{if(typeof ON=='function'&&!ON('xodimlar'))return;
const st=document.createElement('style');st.textContent=`
.lp-sum{display:grid;grid-template-columns:repeat(4,minmax(0,1fr));gap:10px;margin:12px 0}
.lp-sum button{all:unset;box-sizing:border-box;cursor:pointer;padding:12px 14px;border-radius:14px;background:var(--zb);border:1.5px solid var(--ln);display:grid;gap:2px}
.lp-sum button.on{border-color:var(--lc,#e8590c);background:color-mix(in srgb,var(--lc,#e8590c) 9%,var(--card))}
.lp-sum b{font:800 24px system-ui,sans-serif;color:var(--lc,var(--ink))}.lp-sum span{color:var(--mut);font-size:13px}
.lp-bar{display:flex;flex-wrap:wrap;gap:8px;align-items:center;margin:4px 0 6px}.lp-bar .fld{width:auto}.lp-bar input[type=search]{flex:1;min-width:190px}
.lp-tabs{display:flex;gap:8px;flex-wrap:wrap;margin:0 0 12px}
.lp-hint{display:flex;gap:10px;align-items:flex-start;padding:10px 14px;border-radius:12px;background:color-mix(in srgb,#1a5cff 7%,var(--card));border:1px solid color-mix(in srgb,#1a5cff 22%,var(--ln));font-size:13.5px;color:var(--ink)}
.lp-row{display:grid;grid-template-columns:minmax(0,1.4fr) 170px minmax(0,1.2fr) 262px;gap:10px 14px;align-items:center;padding:12px 0;border-top:1px solid var(--ln)}
.lp-row:first-child{border-top:0}.lp-nm{display:grid;gap:2px;min-width:0}.lp-nm b{font-size:15px;display:block}.lp-nm small,.lp-ph small,.lp-sx small{color:var(--mut);font-size:12.5px}
.lp-ph{display:grid;gap:2px;font-variant-numeric:tabular-nums}.lp-ph b{font-size:14.5px;white-space:nowrap}
.lp-sx{display:grid;gap:3px;justify-items:start}
.lp-b{display:inline-block;padding:4px 10px;border-radius:999px;font-size:12.5px;font-weight:800;white-space:nowrap}
.lp-ok{background:#d9f2e3;color:#14803f}.lp-kod{background:#ffe8cc;color:#c2410c}.lp-so{background:#fde8e6;color:#c4301f}.lp-no{background:#e9ecf3;color:#4b5671}.lp-ph0{background:#f1f3f9;color:#7a859f}
.lp-ac{display:flex;gap:6px;flex-wrap:wrap;justify-content:flex-end}.lp-ac .tab{white-space:nowrap}
.lp-cls{display:inline-block;margin:0 6px 0 0;padding:1px 8px;border-radius:8px;background:var(--zb);border:1px solid var(--ln);font-size:12px;color:var(--mut)}
.lp-log{display:grid;grid-template-columns:150px 150px minmax(0,1.5fr) minmax(0,1fr);gap:8px 14px;padding:10px 0;border-top:1px solid var(--ln);align-items:center;font-size:14px}.lp-log:first-child{border-top:0}
.lp-card{border:1.5px solid color-mix(in srgb,#e8590c 35%,var(--ln));background:color-mix(in srgb,#e8590c 5%,var(--card))}
.lp-card .top{align-items:center;gap:12px;flex-wrap:wrap}.lp-card .top .btn{margin-left:auto}
.lp-ov{position:fixed;inset:0;z-index:130;display:grid;place-items:center;padding:12px;background:rgba(15,23,42,.58);overflow:auto}
.lp-m{position:relative;width:min(460px,100%);max-height:calc(100vh - 24px);overflow:auto;padding:24px;border-radius:20px;background:var(--card);color:var(--ink);box-shadow:0 30px 60px -20px rgba(0,0,0,.5)}
.lp-m.w{width:min(1040px,100%);min-height:min(560px,calc(100vh - 24px));align-self:start;margin:12px 0;padding:20px}
.lp-m h3{margin:0 0 6px;font-size:20px;display:flex;align-items:center;gap:10px}.lp-m h3 .i{color:#e8590c}.lp-m p{margin:0 0 12px;color:var(--mut);font-size:14px}
.lp-x{position:absolute;top:10px;right:12px;border:0;background:transparent;color:var(--mut);font-size:26px;cursor:pointer;line-height:1}
.lp-fam{padding:10px 12px;border-radius:12px;background:var(--zb);border:1px solid var(--ln);font-size:14px;margin:0 0 12px}
.lp-ck{display:flex;gap:10px;align-items:flex-start;padding:12px;border:1.5px solid var(--ln);border-radius:12px;cursor:pointer;font-size:14px;margin:10px 0}
.lp-ck input{width:20px;height:20px;margin-top:1px;flex:none;accent-color:#e8590c}
.lp-code{font-size:42px;font-weight:800;letter-spacing:9px;text-align:center;padding:14px 8px 14px 17px;margin:10px 0;border-radius:16px;background:color-mix(in srgb,#e8590c 10%,var(--card));color:#c2410c;font-variant-numeric:tabular-nums}
.lp-msg{white-space:pre-wrap;font-size:13px;padding:12px;border-radius:12px;background:var(--zb);border:1px solid var(--ln)}
.lp-go{display:flex;gap:8px;flex-wrap:wrap;margin-top:12px}.lp-go>*{flex:1 1 0;display:flex;align-items:center;justify-content:center;gap:6px;height:44px;padding:0 10px;margin:0!important;text-decoration:none;white-space:nowrap}
.lp-m .btn.full{width:100%;justify-content:center;margin-top:8px}
.lp-m .btn.grey{background:var(--zb);color:var(--ink);border:1.5px solid var(--ln)}
.lp-empty{padding:26px 8px;text-align:center;color:var(--mut)}
@media(max-width:760px){.lp-sum{grid-template-columns:repeat(2,minmax(0,1fr))}.lp-row{grid-template-columns:1fr auto}.lp-row .lp-ph,.lp-row .lp-sx{grid-column:1}.lp-row .lp-ac{grid-column:2;grid-row:1/span 3;align-self:center;flex-direction:column}
 .lp-log{grid-template-columns:1fr 1fr}.lp-m.w{padding:16px 14px}}
@media(prefers-color-scheme:dark){.lp-ok{background:#12391f;color:#8ce99a}.lp-kod{background:#4a2a10;color:#ffc078}.lp-so{background:#4a1a16;color:#ffa8a8}.lp-no{background:#232d47;color:#b6c0d9}.lp-ph0{background:#1d2742;color:#8b97b4}.lp-code{color:#ffc078}}`;
document.head.append(st);

const fph=p=>{const d=String(p||'').replace(/\D/g,'').slice(-9);return d.length==9?`+998 ${d.slice(0,2)} ${d.slice(2,5)} ${d.slice(5,7)} ${d.slice(7)}`:''};
const dtf=v=>v?new Date(v).toLocaleString('ru-RU',{timeZone:TZ,day:'2-digit',month:'2-digit',year:'numeric',hour:'2-digit',minute:'2-digit'}):'';
const hm=v=>v?new Date(v).toLocaleTimeString('ru-RU',{timeZone:TZ,hour:'2-digit',minute:'2-digit'}):'';
const ago=v=>{if(!v)return 'hali kirmagan';const m=Math.floor((Date.now()-new Date(v))/6e4);if(m<2)return 'hozirgina';if(m<60)return m+' daqiqa oldin';const h=Math.floor(m/60);if(h<24)return h+' soat oldin';const d=Math.floor(h/24);return d<31?d+' kun oldin':dtf(v).slice(0,10)};
const NOSQL="Bu bo'limni yoqish uchun Supabase'da <b>34-login-parol-koordinator.sql</b> ni ishga tushiring (yurt/sql sahifasi).";
const em=e=>{const t=(e&&(e.message||''))+(e&&e.code||'');return /PGRST202|pw_roster|pw_log_list|pw_revoke|schema cache/.test(t)?NOSQL:esc(netMsg(e))};
const MAINA=()=>!!ME&&ME.role=='admin'&&!ME._obs&&!ME._bux&&!ME._a2;
const YP=()=>typeof YPERM=='function'&&YPERM('parol');
const COORD=()=>!!ME&&ME.role=='teacher'&&!ME._obs&&!ME._bux&&!ME._a2&&!ME._dav&&Object.values(ME.roles||{}).includes('rahbar');
const FS=['sorov','kod','noacc','ok','nophone'],LBL={sorov:"So'rov yuborgan",kod:'Kod berilgan',noacc:"Ro'yxatdan o'tmagan",ok:'Faol',nophone:"Telefon yo'q"},CLS={sorov:'lp-so',kod:'lp-kod',noacc:'lp-no',ok:'lp-ok',nophone:'lp-ph0'};
const REG=`${(typeof M!='undefined'&&M.nomi)||'Maktab'}`;
let R=[],err='',loaded=0;const L=window.__lp={cls:'',q:'',f:'',tab:'list'};

async function load(force){if(!force&&loaded&&Date.now()-loaded<20000)return;const{data,error}=await sb.rpc('pw_roster');
 if(error){err=em(error);R=[]}else{err='';R=data||[]}loaded=Date.now()}
// Oilalar: bir telefon = bir login (bir nechta farzand bo'lishi mumkin)
function fams(){const m=new Map();R.forEach(r=>{const k=r.phone||'s'+r.student_id;let f=m.get(k);
  if(!f){f={key:k,phone:r.phone,state:r.state,last:r.last_sign_in,issued_at:r.issued_at,issued_name:r.issued_name,expires_at:r.expires_at,req:r.requested_at,req_n:r.req_n,reset:r.last_reset,kids:[],cls:new Map()};m.set(k,f)}
  f.kids.push({id:r.student_id,name:r.full_name,cid:r.class_id,cn:r.class_name});f.cls.set(r.class_id,r.class_name)});return[...m.values()]}
const inCls=f=>!L.cls||f.cls.has(+L.cls);
const list=()=>{const q=L.q.trim().toLowerCase(),qd=q.replace(/\D/g,'');
 return fams().filter(f=>inCls(f)&&(!L.f||f.state==L.f)&&(!q||f.kids.some(k=>k.name.toLowerCase().includes(q))||(qd.length>=3&&(f.phone||'').includes(qd))))
  .sort((a,b)=>FS.indexOf(a.state)-FS.indexOf(b.state)||(a.kids[0].cid-b.kids[0].cid))};
const cnt=s=>fams().filter(f=>inCls(f)&&(!s||f.state==s)).length;

function rowHtml(f){const ks=f.kids.map(k=>`<b>${esc(k.name)}</b>`).join(''),cl=[...f.cls.values()].map(n=>`<span class="lp-cls">${esc(n)}</span>`).join('');
 let sub='',acts='';
 if(f.state=='kod')sub=`<small>${esc(f.issued_name||'')} berdi · ${hm(f.issued_at)} · ${hm(f.expires_at)} gacha</small>`;
 else if(f.state=='sorov')sub=`<small>So'rov: ${ago(f.req)}${f.req_n>1?` · ${f.req_n} marta`:''}</small>`;
 else if(f.state=='ok')sub=`<small>Oxirgi kirish: ${ago(f.last)}${f.reset?` · parol tiklangan: ${dtf(f.reset).slice(0,10)}`:''}</small>`;
 else if(f.state=='noacc')sub=`<small>Telefon yozilgan, akkaunt ochilmagan</small>`;
 else sub=`<small>Sinf rahbari/admin telefonni sinf sahifasida kiritadi</small>`;
 if(f.state=='ok'||f.state=='sorov')acts=`<button class="tab on" data-lp="iss" data-k="${esc(f.key)}">${ic('key')}Parolni tiklash</button>`;
 else if(f.state=='kod')acts=`<button class="tab on" data-lp="iss" data-k="${esc(f.key)}">${ic('key')}Yangi kod</button><button class="tab" data-lp="rev" data-k="${esc(f.key)}">${ic('xc')}Bekor qilish</button>`;
 else if(f.state=='noacc')acts=`<button class="tab" data-lp="inv" data-k="${esc(f.key)}">${ic('msg')}Yo'riqnoma</button>`;
 return `<div class="lp-row"><div class="lp-nm">${ks}<span>${cl}</span></div><div class="lp-ph"><b>${f.phone?fph(f.phone):'—'}</b><small>login: telefon raqam</small></div><div class="lp-sx"><span class="lp-b ${CLS[f.state]}">${LBL[f.state]}</span>${sub}</div><div class="lp-ac">${acts}</div></div>`}
const listHtml=()=>{const a=list();return a.length?a.map(rowHtml).join(''):`<div class="lp-empty">${R.length?"Bu filtr bo'yicha oila topilmadi.":"Sinfda o'quvchi yoki telefon ma'lumoti hali yo'q."}</div>`};

function head(){const cl=[...new Map(R.map(r=>[r.class_id,r.class_name])).entries()].sort((a,b)=>a[0]-b[0]);
 const sm=(s,t,c)=>`<button data-lp="f" data-f="${s}" class="${L.f==s?'on':''}" style="--lc:${c}"><b>${cnt(s)}</b><span>${t}</span></button>`;
 return `<div class="lp-hint">${ic('key')}<span>Parolni siz bilmaysiz va ko'rmaysiz: <b>«Parolni tiklash»</b> 6 xonali bir martalik kod beradi (24 soat). Kodni ota-onaga ayting — u <b>«Parolni unutdingizmi?»</b> orqali o'zi yangi parol qo'yadi. Har bir kod jurnalga yoziladi.</span></div>
 <div class="lp-sum">${sm('','Jami oilalar','#1a5cff')}${sm('ok','Faol akkaunt','#14803f')}${sm('noacc',"Ro'yxatdan o'tmagan",'#4b5671')}${sm('kod','Kod kutilmoqda','#c2410c')}</div>
 <div class="lp-bar"><input class="fld" type="search" id="lpq" placeholder="Ism yoki telefon bo'yicha qidirish" value="${esc(L.q)}" autocomplete="off">
 ${cl.length>1?`<select class="fld" id="lpc"><option value="">Barcha sinflar</option>${cl.map(([i,n])=>`<option value="${i}"${L.cls==i?' selected':''}>${esc(n)}</option>`).join('')}</select>`:''}
 <select class="fld" id="lpf"><option value="">Barcha holatlar</option>${FS.map(s=>`<option value="${s}"${L.f==s?' selected':''}>${LBL[s]}</option>`).join('')}</select>
 <button class="tab" data-lp="ref" title="Yangilash">↻ Yangilash</button></div>`}
async function logHtml(){const{data,error}=await sb.rpc('pw_log_list',{p_days:30});if(error)return `<p class="mut">${em(error)}</p>`;const a=data||[];
 const T={kod:['lp-kod','Kod berildi'],bekor:['lp-no','Kod bekor qilindi'],tiklandi:['lp-ok','Parol tiklandi']};
 return `<p class="mut" style="margin:0 0 8px">So'nggi 30 kun${MAINA()||YP()?'':' — faqat sizning amallaringiz'}. Jami: <b>${a.length}</b> ta.</p>`+(a.length?a.map(x=>`<div class="lp-log"><span>${dtf(x.at)}</span><span><span class="lp-b ${T[x.action][0]}">${T[x.action][1]}</span></span><span><b>${fph(x.phone)}</b><br><small class="mut">${esc(x.kids||'')}</small></span><span class="mut">${esc(x.by_name||'')}</span></div>`).join(''):`<div class="lp-empty">Hali amal bajarilmagan.</div>`)}
async function bodyHtml(){await load();if(err)return `<p class="mut">${err}</p>`;
 const tabs=`<div class="lp-tabs"><button class="tab ${L.tab=='list'?'on':''}" data-lp="tab" data-t="list">${ic('users')}Oilalar</button><button class="tab ${L.tab=='log'?'on':''}" data-lp="tab" data-t="log">${ic('clip')}Jurnal</button></div>`;
 if(L.tab=='log')return tabs+await logHtml();
 return tabs+head()+`<div id="lpList">${listHtml()}</div>`}
async function paint(){const r=$('lpRoot');if(!r)return;const h=await bodyHtml();const r2=$('lpRoot');if(r2)r2.innerHTML=h}

// ===== Oyna va kod =====
function modal(h,w){const o=document.createElement('div');o.className='lp-ov';o.innerHTML=`<div class="lp-m${w?' w':''}" role="dialog" aria-modal="true"><button class="lp-x" data-lp="x" aria-label="Yopish">×</button>${h}</div>`;document.body.append(o);
 o.addEventListener('click',e=>{if(e.target==o)o.remove()});return o}
const closeTop=()=>{const a=document.querySelectorAll('.lp-ov');if(a.length)a[a.length-1].remove()};
const famOf=k=>fams().find(f=>f.key==k);
const famLine=f=>`<div class="lp-fam"><b>${f.phone?fph(f.phone):''}</b><br>${f.kids.map(k=>`${esc(k.name)} <span class="mut">(${esc(k.cn)})</span>`).join('<br>')}</div>`;
const APP=()=>location.origin+location.pathname;
function shareRow(msg,ph){return `<div class="lp-go"><button class="btn" data-lp="cp">${ic('doc')}Nusxalash</button>${ph?`<a class="tab" href="sms:+998${ph}?&body=${encodeURIComponent(msg)}">${ic('msg')}SMS</a>`:''}<a class="tab" href="https://t.me/share/url?url=${encodeURIComponent(APP())}&text=${encodeURIComponent(msg)}" target="_blank" rel="noopener">${ic('msg')}Telegram</a></div>`}
function wireCopy(o,msg){o.addEventListener('click',async e=>{if(!e.target.closest('[data-lp=cp]'))return;try{await navigator.clipboard.writeText(msg);flash('✅ Xabar nusxalandi')}catch(x){flash("Nusxalab bo'lmadi — matnni belgilab nusxalang")}})}

function confirmIssue(f){const o=modal(`<h3>${ic('key')}Parolni tiklash</h3><p>Kod ota-onaga beriladi. Eski parol kod ishlatilmaguncha ishlayveradi.</p>${famLine(f)}
 <label class="lp-ck"><input type="checkbox" id="lpok"><span><b>Ota-ona shaxsini tasdiqladim.</b><br><span class="mut">U bilan telefon orqali o'zim bog'landim yoki maktabda yuzma-yuz gaplashdim. Begona odamga kod bermayman.</span></span></label>
 <button class="btn full" data-lp="go" disabled>${ic('key')}Kod yaratish</button><button class="btn full grey" data-lp="x">Bekor qilish</button><div class="mut" id="lpe" style="margin-top:10px"></div>`);
 const go=o.querySelector('[data-lp=go]');o.querySelector('#lpok').addEventListener('change',e=>{go.disabled=!e.target.checked});
 go.addEventListener('click',async()=>{go.disabled=true;go.textContent='Yaratilmoqda…';const{data,error}=await sb.rpc('pw_issue_code',{p_phone:f.phone});
  if(error){go.textContent='Kod yaratish';go.disabled=false;o.querySelector('#lpe').textContent=/PGRST202/.test(error.code||'')?"Avval 34-login-parol-koordinator.sql ni ishga tushiring":netMsg(error);return}
  const r=(data||[])[0];if(!r){go.disabled=false;o.querySelector('#lpe').textContent='Kod berilmadi';return}o.remove();codeBox(f,r);loaded=0;paintSoft()})}
function codeBox(f,r){const msg=`Assalomu alaykum! ${REG} platformasi — parolni tiklash kodi: ${r.code}\nKod 24 soat amal qiladi va faqat bir marta ishlaydi.\nIlovani oching → «Parolni unutdingizmi?» → «2. Menda kod bor» → telefon raqamingiz, shu kod va o'zingiz o'ylab topgan yangi parolni kiriting.\nKodni hech kimga bermang.`;
 const o=modal(`<h3>${ic('check')}Tiklash kodi tayyor</h3>${famLine(f)}<div class="lp-code" id="lpcode">${esc(r.code)}</div>
  <p>Kodni ota-onaga ayting yoki xabarni yuboring. <b>Kod faqat hozir ko'rinadi</b> — yopilgach qayta ko'rib bo'lmaydi (kerak bo'lsa «Yangi kod» bering). Kod ${hm(r.expires_at)} gacha amal qiladi.</p><div class="lp-msg">${esc(msg)}</div>${shareRow(msg,f.phone)}<button class="btn full grey" data-lp="x">Tayyor</button>`);wireCopy(o,msg)}
function invite(f){const msg=`Assalomu alaykum! ${REG} platformasiga kirish uchun:\n1) Ilovani oching: ${APP()}\n2) «Ota-ona: ro'yxatdan o'tish» ni bosing.\n3) Ism-familiya, telefon (${fph(f.phone)}) va o'zingiz o'ylab topgan parol (kamida 6 belgi) kiriting.\nTelefon raqam maktabga yozilgan raqam bilan bir xil bo'lishi kerak.`;
 const o=modal(`<h3>${ic('msg')}Ro'yxatdan o'tish yo'riqnomasi</h3><p>Bu oila hali akkaunt ochmagan. Parolni siz bermaysiz — ota-ona o'zi o'ylab topadi. Quyidagi xabarni yuboring.</p>${famLine(f)}<div class="lp-msg">${esc(msg)}</div>${shareRow(msg,f.phone)}<button class="btn full grey" data-lp="x">Yopish</button>`);wireCopy(o,msg)}
async function revoke(f){if(!confirm(`${fph(f.phone)} uchun berilgan kod bekor qilinsinmi?`))return;
 const{data,error}=await sb.rpc('pw_revoke',{p_phone:f.phone});if(error){flash(em(error).replace(/<[^>]+>/g,''));return}flash(data=='ok'?'✅ Kod bekor qilindi':'Faol kod yo\'q edi');loaded=0;paintSoft()}
async function paintSoft(){loaded=0;await load(true);const r=$('lpRoot');cardN=null;if(r)paint()}

// ===== Hodisalar =====
document.addEventListener('click',e=>{const b=e.target.closest('[data-lp]');if(!b||!ME)return;const a=b.dataset.lp;
 if(a=='x'){closeTop();return}
 if(a=='open'){openSheet();return}
 if(a=='tab'){L.tab=b.dataset.t;paint();return}
 if(a=='f'){L.f=L.f==b.dataset.f?'':b.dataset.f;paint();return}
 if(a=='ref'){loaded=0;paint();return}
 const f=b.dataset.k?famOf(b.dataset.k):null;if(!f)return;
 if(a=='iss')confirmIssue(f);else if(a=='inv')invite(f);else if(a=='rev')revoke(f)});
document.addEventListener('input',e=>{if(e.target.id=='lpq'){L.q=e.target.value;const l=$('lpList');if(l)l.innerHTML=listHtml()}});
document.addEventListener('change',e=>{if(e.target.id=='lpc'){L.cls=e.target.value;paint()}else if(e.target.id=='lpf'){L.f=e.target.value;paint()}});
document.addEventListener('keydown',e=>{if(e.key=='Escape')closeTop()});

// ===== Koordinator: to'liq ekranli oyna =====
async function openSheet(){const o=modal(`<h3>${ic('key')}Login va parollar</h3><div id="lpRoot"><p class="mut">Yuklanmoqda…</p></div>`,true);o.querySelector('.lp-m').insertAdjacentHTML('afterbegin','');loaded=0;L.tab='list';await paint()}

// ===== Bosh admin / «parol» ruxsati: boshqaruv paneli bo'limi =====
async function adminView(){loaded=0;L.tab='list';const h=await bodyHtml();return `<div class="card"><b>${ic('key')}Login va parollar</b><p class="mut" style="margin:4px 0 0">Har bir sinf oilasining login holati. Parolni unutgan ota-onaga bir martalik kod bering — koordinatorlar ham o'z sinfi uchun shuni qila oladi.</p><div id="lpRoot" style="margin-top:6px">${h}</div></div>`}
const _ax=window.ADMX;window.ADMX=()=>(_ax?_ax():[]).concat(MAINA()||YP()?[[2,'login','Login va parollar',"Sinflar bo'yicha oilalar login holati, parolni tiklash kodi, jurnal",'key','#e8590c',adminView]]:[]);

// ===== Koordinator sahifasida kartochka =====
let cardAt=0,cardN=null;
async function after(){if(!ME||!COORD()||S.pv)return;const v=$('view');if(!v||v.querySelector('.lp-card')||S.as)return;
 if(cardN==null||Date.now()-cardAt>90000){await load(true);cardAt=Date.now();cardN=err?null:{n:fams().length,no:cnt('noacc'),kod:cnt('kod'),so:cnt('sorov')}}
 if(!cardN||!$('view')||$('view').querySelector('.lp-card'))return;
 const h=`<div class="card lp-card"><div class="top"><span style="display:grid;place-items:center;width:44px;height:44px;border-radius:14px;background:#e8590c;color:#fff">${ic('key')}</span><div style="flex:1;min-width:200px"><b>Login va parollar</b><p class="mut" style="margin:2px 0 0">${cardN.n} ta oila${cardN.so?` · <b style="color:#c4301f">${cardN.so} ta so'rov kutmoqda</b>`:''}${cardN.kod?` · ${cardN.kod} ta kod berilgan`:''}${cardN.no?` · ${cardN.no} ta ro'yxatdan o'tmagan`:''}</p></div><button class="btn" data-lp="open">${ic('key')}Parolni tiklash</button></div></div>`;
 const c=$('view').querySelector('.card');if(c)c.insertAdjacentHTML('afterend',h);else $('view').insertAdjacentHTML('afterbegin',h)}
const _r=render;render=function(){const p=_r.apply(this,arguments);Promise.resolve(p).then(()=>after().catch(()=>{}));return p};
})();
