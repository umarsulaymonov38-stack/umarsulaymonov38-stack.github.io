// ===== TANGA TIZIMI (Yuksalish maktabidagidek) =====
// Sozlama: tanga_tizimi: true. Baza: yurt/sql/28-tanga-tizimi.sql (coin_*). 31/620 ballik tizim bilan parallel ishlaydi.
//  • Kunlik tanga (eng ko'pi 10) mavjud kiritishlardan AVTOMATIK hisoblanadi (keldi, kitob, odob, Matematika, Ingliz tili).
//  • Haftalik «Ota-onaga yaxshilik» so'rovnomasi: javob +2, javobsiz −1.
//  • O'qituvchi / sinf rahbari: «Tanga» tabida sabab tanlab ＋/− qo'shadi; bosh admin noto'g'ri yozuvni bekor qiladi.
//  • Admin: «Tanga reytingi» (butun maktab, sinf bo'yicha, sinflar kesimi, PDF). Ota-ona: bosh sahifada jonli tanga kartasi.
(function(){if(!M.tanga_tizimi)return;
const st=document.createElement('style');st.textContent=`
.tg-coin{display:inline-grid;place-items:center;flex:none}
.tg-home{all:unset;box-sizing:border-box;display:block;width:100%;cursor:pointer;margin:0 0 14px;padding:16px 18px;border-radius:20px;color:#3b2a05;
 background:radial-gradient(120% 140% at 0% 0%,#fff6d6 0%,#ffe8a3 45%,#ffd666 100%);border:1px solid #f5c542;box-shadow:0 6px 18px rgba(212,160,23,.25)}
.tg-home:focus-visible{outline:3px solid #d4a017;outline-offset:2px}
.tg-h1{display:flex;align-items:center;gap:14px}.tg-h1 small{display:block;font-weight:700;opacity:.75;font-size:12.5px;letter-spacing:.3px}
.tg-big{font:800 38px/1.05 system-ui,sans-serif;letter-spacing:-.5px}.tg-big span{font-size:16px;font-weight:700;opacity:.7;margin-left:4px}
.tg-td{margin-left:auto;text-align:right}.tg-td b{display:block;font:800 22px system-ui,sans-serif}
.tg-live{display:inline-flex;align-items:center;gap:5px;font-size:11.5px;font-weight:700;color:#7c5a00}.tg-live i{width:7px;height:7px;border-radius:50%;background:#2f9e44;animation:tgp 1.6s infinite}
@keyframes tgp{0%{box-shadow:0 0 0 0 rgba(47,158,68,.6)}70%{box-shadow:0 0 0 7px rgba(47,158,68,0)}100%{box-shadow:0 0 0 0 rgba(47,158,68,0)}}
.tg-bars{display:flex;align-items:flex-end;gap:6px;height:58px;margin:12px 0 4px}.tg-bars div{flex:1;display:flex;flex-direction:column;align-items:center;gap:3px}
.tg-bars i{display:block;width:100%;max-width:26px;border-radius:6px 6px 2px 2px;background:linear-gradient(180deg,#f5b301,#d4a017)}.tg-bars small{font-size:10.5px;opacity:.7}
.tg-more{font-size:13px;font-weight:700;color:#7c5a00;margin-top:6px}
.tg-sum{display:flex;align-items:center;gap:14px;flex-wrap:wrap}.tg-sum .tg-big{color:var(--ink)}
.tg-kpi{display:grid;grid-template-columns:repeat(auto-fit,minmax(150px,1fr));gap:10px;margin-top:12px}
.tg-kpi div{padding:12px 14px;border-radius:14px;background:var(--zb);border:1px solid var(--ln)}.tg-kpi b{display:block;font:800 22px system-ui,sans-serif}.tg-kpi span{color:var(--mut);font-size:13px}
.tg-pos{color:#2b8a3e;font-weight:800}.tg-neg{color:#c92a2a;font-weight:800}
.tg-ev{display:flex;align-items:center;gap:10px;padding:10px 0;border-bottom:1px dashed var(--ln)}.tg-ev>div{flex:1;min-width:0}.tg-ev small{display:block;color:var(--mut);font-size:12.5px;margin-top:2px}
.tg-ev.vd{opacity:.55}.tg-ev.vd b{text-decoration:line-through}
.tg-act{display:inline-flex;gap:6px}.tg-act button{min-width:40px;padding:7px 10px;border-radius:10px;font-weight:800;font-size:16px;cursor:pointer;border:1px solid var(--ln);background:var(--card);color:var(--ink)}
.tg-act .tg-pl{color:#2b8a3e;border-color:#8ce99a}.tg-act .tg-mn{color:#c92a2a;border-color:#ffa8a8}
.tg-lnk{all:unset;cursor:pointer;font-weight:600;color:var(--ink);text-decoration:underline dotted;text-underline-offset:3px}
.tg-ov{position:fixed;inset:0;z-index:9000;background:rgba(15,23,42,.45);display:grid;place-items:center;padding:16px;overflow:auto}
.tg-m{position:relative;width:100%;max-height:90vh;overflow:auto;background:var(--card);color:var(--ink);border-radius:20px;padding:20px 18px;box-shadow:0 20px 50px rgba(0,0,0,.25)}
.tg-m h3{margin:0 0 4px;font-size:19px;padding-right:30px}.tg-x{position:absolute;top:10px;right:12px;border:0;background:transparent;font-size:26px;line-height:1;cursor:pointer;color:var(--mut)}
.tg-opt{display:flex;align-items:center;gap:10px;padding:10px 12px;border:1px solid var(--ln);border-radius:12px;margin:6px 0;cursor:pointer}
.tg-opt span{flex:1}.tg-opt input{width:18px;height:18px;accent-color:#d4a017}.tg-opt:has(input:checked){border-color:#d4a017;background:color-mix(in srgb,#d4a017 9%,var(--card))}
.tg-m textarea{width:100%;box-sizing:border-box;margin-top:8px;padding:10px 12px;border:1px solid var(--ln);border-radius:12px;font:inherit;background:var(--zb);color:var(--ink)}
.tg-rules{margin:0;padding-left:18px}.tg-rules li{margin:4px 0}
.tg-gold .tot,.tg-gold td.tot{color:#9a6700}
@media (prefers-color-scheme:dark){.tg-home{color:#fff3bf;background:radial-gradient(120% 140% at 0% 0%,#5c4400 0%,#3d2e00 60%,#2b2100 100%);border-color:#7c5a00}.tg-live,.tg-more{color:#ffd43b}}`;
document.head.append(st);

const f1=v=>{const n=Math.round((+v||0)*100)/100;return String(n).replace('.',',')},fs1=v=>(+v>0?'+':+v<0?'−':'')+f1(Math.abs(+v||0));
const td=()=>nowT().d,mo0=()=>td().slice(0,7),dd=x=>String(x).slice(8,10)+'.'+String(x).slice(5,7),MN=m=>MON[+m.slice(5,7)-1]+' '+m.slice(0,4);
const coin=(n=40)=>`<span class="tg-coin"><svg viewBox="0 0 40 40" width="${n}" height="${n}" aria-hidden="true"><circle cx="20" cy="20" r="18" fill="#f5b301" stroke="#b7791f" stroke-width="2"/><circle cx="20" cy="20" r="12.5" fill="none" stroke="#fff3bf" stroke-width="2"/><text x="20" y="26" text-anchor="middle" font-size="17" font-weight="800" fill="#b7791f" font-family="system-ui,sans-serif">T</text></svg></span>`;
const miss=e=>/coin_|PGRST202|schema cache/.test(((e&&e.message)||'')+((e&&e.code)||''))?"Tanga tizimini yoqish uchun Supabase'da <b>28-tanga-tizimi.sql</b> ni ishga tushirish kerak.":esc(netMsg(e));
const isMain=c=>!!c&&c.kind!='rep'&&!c.grp&&!c.subject;
const canAdd=()=>!!ME&&((ME.role=='admin'&&!ME._obs)||ME.role=='teacher');   // kuzatuvchi va yordamchi admin faqat ko'radi
const canVoid=()=>!!ME&&ME.role=='admin'&&!ME._obs;                           // faqat bosh admin
const amt=v=>`<b class="${+v>0?'tg-pos':+v<0?'tg-neg':'mut'}">${+v?fs1(v):'0'}</b>`;
const RULES=`<details class="card fold"><summary><b>${ic('info')}Tanga qanday hisoblanadi</b><span class="chev"></span></summary><div class="fbd">
 <p style="margin:0 0 6px"><b>Har kuni — eng ko'pi 10 tanga</b> (hammasi kiritilgan baholardan avtomatik):</p>
 <ul class="tg-rules"><li>Maktabga keldi — <b>0,5</b></li><li>Kitob o'qish: 1–5 ball → <b>1</b>, 6–8 → <b>1,5</b>, 9–10 → <b>2</b></li><li>Odob: ball × 0,25 (eng ko'pi <b>2,5</b>)</li>
 <li>Matematika va Ingliz tili (har biri alohida, haftasiga 3 kun hisoblanadi):<br>5–9-sinf: uyga vazifa 5 → <b>+2</b>, bajarilmagan → <b>−1</b>; faollik 5 → <b>+2</b>; tartib-intizom 4–5 → <b>+1</b>, 1–2 → <b>−1</b>;<br>1–4-sinf: uyga vazifa va faollik o'rtachasi 5 → <b>5</b>, 4 → <b>4</b>, 3 → <b>2,5</b>, 2 → <b>1</b> (shu kuni odob 8 dan past bo'lsa — 0)</li></ul>
 <p style="margin:8px 0 6px"><b>Har hafta:</b> «Ota-onaga yaxshilik» so'rovnomasiga juma–yakshanba javob berilsa <b>+2</b>, berilmasa <b>−1</b>.</p>
 <p style="margin:0"><b>Qo'shimcha:</b> o'qituvchi yoki sinf rahbari alohida holatlarda sabab ko'rsatib tanga qo'shadi yoki ayiradi (olimpiada, kitobxonlik, kechikish, formasiz va h.k.). Har bir yozuv ota-onaga ko'rinadi.</p></div></details>`;

function modal(h,w){const o=document.createElement('div');o.className='tg-ov';o.innerHTML=`<div class="tg-m" role="dialog" aria-modal="true" style="max-width:${w||480}px"><button class="tg-x" aria-label="Yopish">×</button>${h}</div>`;
 document.body.append(o);o.addEventListener('click',e=>{if(e.target==o||e.target.closest('.tg-x,[data-tgno]'))o.remove()});return o}
document.addEventListener('keydown',e=>{if(e.key=='Escape'){const o=document.querySelector('.tg-ov');if(o)o.remove()}});

// ---------- Bitta o'quvchi tafsiloti (kunlik, sabablar, so'rovnoma, ＋/− jurnal) ----------
function detailHtml(D,void_){const why=D.why||[],by={};why.forEach(w=>(by[w.day]=by[w.day]||[]).push(w));
 return `${(D.days||[]).length?`<div class="wrap"><table style="min-width:0;font-size:13.5px"><tr><th>Kun</th><th>Keldi</th><th>Kitob</th><th>Odob</th><th>Matem.</th><th>Ingliz</th><th>Jami</th></tr>${D.days.map(x=>`<tr><td>${dd(x.day)}</td><td>${f1(x.kelish)}</td><td>${f1(x.kitob)}</td><td>${f1(x.odob)}</td><td>${f1(x.mat)}</td><td>${f1(x.eng)}</td><td class="tot">${f1(x.tot)}</td></tr>`).join('')}</table></div>`:'<p class="mut">Bu oy kunlik tanga hali yo\'q.</p>'}
 ${why.length?`<p style="margin:14px 0 2px"><b>Matematika va Ingliz tili — tanga sabablari</b></p>${Object.keys(by).sort().reverse().map(d=>`<div style="margin:8px 0 0"><small class="mut">${dd(d)}</small>${by[d].map(w=>`<div class="tg-ev"><div><b>${esc(w.subject)}</b><small>${esc(w.txt)}</small></div>${amt(w.amount)}</div>`).join('')}</div>`).join('')}`:''}
 ${(D.weeks||[]).length?`<p style="margin:14px 0 2px"><b>Haftalik «Ota-onaga yaxshilik» so'rovnomasi</b></p>${D.weeks.map(w=>`<div class="tg-ev"><div>${dd(w.week)} haftasi<small>${+w.coin>0?'Ota-ona javob berdi':'Ota-ona javob bermadi'}</small></div>${amt(w.coin)}</div>`).join('')}`:''}
 <p style="margin:14px 0 2px"><b>Qo'shimcha ＋/− yozuvlari</b></p>${(D.events||[]).length?D.events.map(e=>`<div class="tg-ev ${e.voided?'vd':''}"><div><b>${esc(e.label)}</b><small>${dd(e.day)} · ${esc(e.by||'')}${e.note?' · '+esc(e.note):''}${e.voided?` · <i>bekor qilindi${e.void_reason?': '+esc(e.void_reason):''}</i>`:''}</small></div>${amt(e.amount)}${void_&&!e.voided?`<button class="tab tg-vd" data-id="${e.id}">Bekor qilish</button>`:''}</div>`).join(''):'<p class="mut" style="margin:4px 0">Hozircha yo\'q.</p>'}`}
async function coinDetail(sid,name,month){const mo=month||S.tgm||mo0();let D;
 try{const{data,error}=await sb.rpc('coin_student',{p_sid:sid,p_month:mo+'-01'});if(error)throw error;D=data}catch(e){flash(miss(e).replace(/<[^>]+>/g,''));return}
 const o=modal(`<h3>${coin(26)} ${esc(name)}</h3><p class="mut" style="margin:0">${MN(mo)}</p><div class="tg-big" style="margin:10px 0">${f1(D.total)}<span>tanga</span></div>${detailHtml(D,canVoid())}
  <div class="top" style="margin-top:14px"><button class="btn" data-tgno>Yopish</button></div>`,600);
 o.addEventListener('click',async e=>{const b=e.target.closest('.tg-vd');if(!b)return;const why=prompt("Bekor qilish sababi (masalan: ota-ona e'tirozi tasdiqlandi):","E'tiroz tasdiqlandi");if(why==null)return;
  b.disabled=true;const{error}=await sb.rpc('coin_void',{p_id:+b.dataset.id,p_reason:why});if(error){b.disabled=false;flash(netMsg(error));return}
  o.remove();flash('✅ Yozuv bekor qilindi');coinDetail(sid,name,mo);if(S.as=='tanga'||document.querySelector('[data-tgv]'))render()})}

// ---------- ＋/− tanga: sabab tanlash ----------
async function defs(){if(S.tgD)return S.tgD;const{data,error}=await sb.from('coin_defs').select('*').order('sort');if(error)throw error;return S.tgD=data||[]}
async function coinPick(sid,name,sign){let L;try{L=(await defs()).filter(d=>sign>0?+d.amount>0:+d.amount<0)}catch(e){flash(miss(e).replace(/<[^>]+>/g,''));return}
 const o=modal(`<h3>${sign>0?'＋ Tanga qo\'shish':'− Tanga ayirish'}</h3><p class="mut" style="margin:0 0 8px">${esc(name)} · sababni tanlang (majburiy)</p>
  ${L.map(d=>`<label class="tg-opt"><input type="radio" name="tgd" value="${d.code}"><span>${esc(d.label)}</span>${amt(d.amount)}</label>`).join('')}
  <textarea id="tgNote" rows="2" maxlength="200" placeholder="Izoh (ixtiyoriy): masalan, qaysi olimpiada yoki kitob"></textarea>
  <div class="top" style="margin-top:10px"><button class="btn" id="tgOk">Tasdiqlash</button><button class="tab" data-tgno>Bekor</button></div>
  <p class="mut" style="margin:8px 0 0">Yozuv ota-onaga ko'rinadi. Xato bo'lsa, faqat bosh admin bekor qila oladi.</p>`);
 o.querySelector('#tgOk').onclick=async()=>{const c=o.querySelector('input[name=tgd]:checked');if(!c){flash('Sababni tanlang');return}const b=o.querySelector('#tgOk');b.disabled=true;
  const{error}=await sb.rpc('coin_add',{p_student:sid,p_code:c.value,p_note:o.querySelector('#tgNote').value});b.disabled=false;
  if(error){flash(error.code=='PGRST202'?"Avval Supabase'da 28-tanga-tizimi.sql ni ishga tushiring":netMsg(error));return}
  o.remove();flash(`✅ ${name}: ${fs1(L.find(d=>d.code==c.value).amount)} tanga yozildi`);render()}}

// ---------- O'qituvchi / sinf rahbari: «Tanga» tabi ----------
async function teacherView(){S.tgm=S.tgm||mo0();let rows;
 try{const{data,error}=await sb.rpc('coin_class',{p_class:S.cls,p_month:S.tgm+'-01'});if(error)throw error;rows=(data||[]).filter(r=>r.kid)}
 catch(e){return `<div class="card"><p class="mut">${miss(e)}</p></div>`}
 const ad=canAdd(),R=rows.slice().sort((a,b)=>b.total-a.total||String(a.full_name).localeCompare(b.full_name,'uz')),sum=R.reduce((a,r)=>a+(+r.total||0),0);
 let rk=0,pv=null;R.forEach((r,i)=>{if(+r.total!==pv){rk=i+1;pv=+r.total}r._rk=rk});
 return `<div class="card" data-tgv><div class="top" style="gap:8px;flex-wrap:wrap"><b>${coin(24)} Tanga — ${MN(S.tgm)}</b><input type="month" id="tgMo" value="${S.tgm}" max="${mo0()}" style="margin-left:auto"></div>
 <p class="mut" style="margin:6px 0 0">Kunlik tangalar baholardan <b>avtomatik</b> hisoblanadi. Alohida holatlarda ${ad?'<b>＋</b> yoki <b>−</b> tugmasi bilan sabab tanlab':"o'qituvchi sabab bilan"} tanga qo'shiladi yoki ayriladi. Ismni bossangiz — kunma-kun tafsilot.</p>
 <div class="tg-kpi"><div><b>${R.length}</b><span>o'quvchi</span></div><div><b>${f1(sum)}</b><span>sinf jami tangasi</span></div><div><b>${R.length?f1(sum/R.length):0}</b><span>o'rtacha tanga</span></div><div><b>${R[0]&&+R[0].total?esc(String(R[0].full_name).split(' ').slice(0,2).join(' ')):'—'}</b><span>eng ko'p tanga</span></div></div></div>
 <div class="card"><div class="wrap"><table style="min-width:0"><tr><th>O'rin</th><th class="l">O'quvchi</th><th>Oylik tanga</th><th>＋ / − (oy)</th>${ad?'<th>Amal</th>':''}</tr>
 ${R.map(r=>`<tr><td>${MD3[r._rk-1]&&+r.total?MD3[r._rk-1]:r._rk}</td><td class="l"><button class="tg-lnk tg-dt" data-s="${r.student_id}" data-n="${esc(r.full_name)}">${esc(r.full_name)}</button></td><td class="tot">${f1(r.total)}</td>
  <td>${+r.plus_?`<span class="tg-pos">${fs1(r.plus_)}</span> `:''}${+r.minus_?`<span class="tg-neg">${fs1(r.minus_)}</span>`:''}${!+r.plus_&&!+r.minus_?'<span class="mut">—</span>':''}</td>
  ${ad?`<td><span class="tg-act"><button class="tg-pl" data-s="${r.student_id}" data-n="${esc(r.full_name)}" title="Tanga qo'shish" aria-label="Tanga qo'shish">＋</button><button class="tg-mn" data-s="${r.student_id}" data-n="${esc(r.full_name)}" title="Tanga ayirish" aria-label="Tanga ayirish">−</button></span></td>`:''}</tr>`).join('')||`<tr><td colspan="5" class="mut">O'quvchilar topilmadi</td></tr>`}</table></div></div>${RULES}`}
window.TABX=(prev=>function(c,tabs,V,T,o){if(prev)prev.apply(this,arguments);if(!o.rp&&c&&c.kind!='rep'){tabs.push(T('award','Tanga'));V.push(teacherView)}})(window.TABX);

// ---------- Admin / kuzatuvchi: «Tanga reytingi» ----------
function ranked(L){L=L.slice().sort((a,b)=>b.total-a.total||String(a.full_name).localeCompare(b.full_name,'uz'));let rk=0,pv=null;L.forEach((r,i)=>{if(+r.total!==pv){rk=i+1;pv=+r.total}r._rk=rk});return L}
const cname=id=>{const c=CL.find(x=>x.id==id);return c?clsLbl(c):'—'};
function tblHtml(V,cls,pdf){return `<table ${pdf?'class="tgp"':'style="min-width:780px"'}><tr><th>O'rin</th><th class="l">O'quvchi</th>${cls?'':'<th>Sinf</th>'}<th>Keldi</th><th>Kitob</th><th>Odob</th><th>Matem.</th><th>Ingliz</th><th>So'rovnoma</th><th>＋/−</th><th>Jami tanga</th></tr>
 ${V.map(r=>`<tr><td class="tot">${MD3[r._rk-1]&&+r.total?MD3[r._rk-1]:r._rk}</td><td class="l">${pdf?`<b>${esc(r.full_name)}</b>`:`<button class="tg-lnk tg-dt" data-s="${r.sid}" data-n="${esc(r.full_name)}">${esc(r.full_name)}</button>`}</td>${cls?'':`<td>${esc(cname(r.class_id))}</td>`}
  <td>${f1(r.kelish)}</td><td>${f1(r.kitob)}</td><td>${f1(r.odob)}</td><td>${f1(r.mat)}</td><td>${f1(r.eng)}</td><td>${+r.yax?fs1(r.yax):'—'}</td><td>${(+r.plus_||+r.minus_)?fs1((+r.plus_)+(+r.minus_)):'—'}</td><td class="tot">${f1(r.total)}</td></tr>`).join('')}</table>`}
function clsAgg(rows){const by={};rows.forEach(r=>{const b=by[r.class_id]=by[r.class_id]||{id:r.class_id,n:0,s:0,top:null};b.n++;b.s+=+r.total||0;if(!b.top||+r.total>+b.top.total)b.top=r});
 return Object.values(by).map(b=>({...b,avg:b.n?b.s/b.n:0})).sort((a,b)=>b.avg-a.avg)}
async function coinsView(){S.tgm=S.tgm||mo0();S.tgt=S.tgt||'school';let rows;
 try{const{data,error}=await sb.rpc('coin_month',{p_month:S.tgm+'-01'});if(error)throw error;rows=data||[]}
 catch(e){return `<div class="card"><p class="mut">${miss(e)}</p></div>`}
 S.tgR=rows;const MC=CL.filter(isMain).sort(clsCmp);if(!MC.some(c=>c.id==S.tgc))S.tgc=(MC[0]||{}).id;
 const all=ranked(rows),sum=rows.reduce((a,r)=>a+(+r.total||0),0),pl=rows.reduce((a,r)=>a+(+r.plus_||0),0),mn=rows.reduce((a,r)=>a+(+r.minus_||0),0);
 const tabs=[['school','🏫 Butun maktab'],['class',"🏛 Sinf bo'yicha"],['cls','📊 Sinflar kesimi']];
 const bar=`<div class="card"><div class="top" style="gap:8px;flex-wrap:wrap">${tabs.map(([k,t])=>`<button class="tab ${S.tgt==k?'on':''}" data-tgt="${k}">${t}</button>`).join('')}
  <input type="month" id="tgMo" value="${S.tgm}" max="${mo0()}" style="margin-left:auto">${S.tgt=='class'?`<select class="fld" id="tgCl" style="width:auto">${MC.map(c=>`<option value="${c.id}" ${c.id==S.tgc?'selected':''}>${esc(clsLbl(c))}</option>`).join('')}</select>`:''}
  <button class="btn" id="tgPdf" style="background:linear-gradient(135deg,#d4a017,#e8590c)">${ic('printer')}PDF</button></div>
  <div class="tg-kpi"><div><b>${rows.length}</b><span>tanga olgan o'quvchi</span></div><div><b>${f1(sum)}</b><span>maktab jami tangasi</span></div><div><b>${rows.length?f1(sum/rows.length):0}</b><span>o'quvchiga o'rtacha</span></div><div><b><span class="tg-pos">${fs1(pl)}</span> / <span class="tg-neg">${fs1(mn)}</span></b><span>qo'lda ＋ / − (oy)</span></div></div></div>`;
 if(!rows.length)return bar+`<div class="card"><p class="mut">${MN(S.tgm)} uchun tanga ma'lumoti hali yo'q.</p></div>${RULES}`;
 if(S.tgt=='cls'){const A=clsAgg(rows);return bar+`<div class="card"><b>${ic('chart')}Sinflar kesimi — o'quvchiga o'rtacha tanga</b><div class="wrap"><table style="min-width:0"><tr><th>O'rin</th><th class="l">Sinf</th><th>O'quvchi</th><th>Jami</th><th>O'rtacha</th><th class="l">Eng ko'p tanga</th></tr>
  ${A.map((b,i)=>`<tr><td class="tot">${MD3[i]||i+1}</td><td class="l"><button class="tg-lnk" data-tgcl="${b.id}">${esc(cname(b.id))}</button></td><td>${b.n}</td><td>${f1(b.s)}</td><td class="tot">${f1(b.avg)}</td><td class="l">${b.top?esc(b.top.full_name)+' — '+f1(b.top.total):'—'}</td></tr>`).join('')}</table></div></div>${RULES}`}
 const L=S.tgt=='class'?ranked(rows.filter(r=>r.class_id==S.tgc)):all,V=S.tgt=='school'?L.slice(0,S.tga?1000:20):L;
 return bar+`<div class="card"><b>${S.tgt=='school'?`${ic('trophy')}Butun maktab — eng ko'p tanga yig'ganlar`:`${ic('school')}${esc(cname(S.tgc))} — tanga reytingi`}</b><div class="wrap" style="margin-top:8px">${V.length?tblHtml(V,S.tgt=='class'):'<p class="mut">Bu sinfda tanga ma\'lumoti hali yo\'q.</p>'}</div>
  ${S.tgt=='school'&&L.length>20?`<p style="text-align:center;margin:10px 0 0"><button class="tab" id="tgAll">${S.tga?'Faqat birinchi 20 tasi':'Hammasini ko\'rsatish ('+L.length+')'}</button></p>`:''}</div>${RULES}`}
function pdf(){const rows=S.tgR||[],m=MN(S.tgm),css=`<style>.tgp{width:100%;border-collapse:collapse;font-size:11px}.tgp th,.tgp td{border:1px solid #ccd;padding:4px 6px;text-align:center}.tgp .l{text-align:left}.tgp th{background:#fff3bf}.tgp .tot{font-weight:800}</style>`;
 if(S.tgt=='cls'){const A=clsAgg(rows);return printDoc(`Tanga — sinflar kesimi, ${m}`,css+`<h2>Sinflar kesimi — o'quvchiga o'rtacha tanga · ${m}</h2><table class="tgp"><tr><th>O'rin</th><th class="l">Sinf</th><th>O'quvchi</th><th>Jami</th><th>O'rtacha</th><th class="l">Eng ko'p tanga</th></tr>${A.map((b,i)=>`<tr><td>${i+1}</td><td class="l">${esc(cname(b.id))}</td><td>${b.n}</td><td>${f1(b.s)}</td><td class="tot">${f1(b.avg)}</td><td class="l">${b.top?esc(b.top.full_name)+' — '+f1(b.top.total):''}</td></tr>`).join('')}</table>`)}
 const cls=S.tgt=='class'?S.tgc:null,L=ranked(cls?rows.filter(r=>r.class_id==cls):rows).slice(0,cls?500:50);
 printDoc(`Tanga reytingi — ${cls?cname(cls):'butun maktab'}, ${m}`,css+`<h2>${cls?esc(cname(cls))+' — tanga reytingi':"Butun maktab — eng ko'p tanga yig'gan 50 o'quvchi"} · ${m}</h2>${tblHtml(L,!!cls,true)}<p style="font-size:10px;color:#555">Kunlik tanga (eng ko'pi 10): keldi 0,5 + kitob (1–5 ball → 1, 6–8 → 1,5, 9–10 → 2) + odob (≤2,5) + Matematika va Ingliz tili. Haftalik so'rovnoma: javob +2, javobsiz −1. ＋/− — o'qituvchi sabab bilan kiritgan yozuvlar.</p>`)}

// ---------- Ota-ona: bosh sahifadagi jonli tanga kartasi va «Tangalar» bo'limi ----------
const HOME='<button class="tg-home" id="tgHome" data-pv="tanga" aria-label="Tanga hisobi — batafsil"><div class="ld"><i class="spin"></i>Tanga yuklanmoqda…</div></button>';
let _hT=0;
async function homeFill(){const el=$('tgHome');if(!el||!ME||!ME.student_id)return;const sid=ME.student_id,mo=mo0();let D;
 try{const{data,error}=await sb.rpc('coin_student',{p_sid:sid,p_month:mo+'-01'});if(error)throw error;D=data}
 catch(e){const m=/coin_|PGRST202|schema cache/.test(((e&&e.message)||'')+((e&&e.code)||''));if(m){el.remove();return}el.innerHTML=`<div class="tg-h1">${coin(44)}<div><small>Tanga hisobi</small><b>Vaqtincha yuklanmadi — sahifani yangilang.</b></div></div>`;return}
 if(!$('tgHome')||ME.student_id!=sid)return;
 const t=(D.days||[]).find(x=>x.day==td()),last=(D.days||[]).slice(0,7).reverse(),mx=Math.max(10,...last.map(x=>+x.tot||0));
 el.innerHTML=`<div class="tg-h1">${coin(48)}<div><small>${MON[+mo.slice(5)-1]} oyidagi tangalar</small><div class="tg-big">${f1(D.total)}<span>tanga</span></div></div>
  <div class="tg-td"><small>Bugun</small><b>${t?'+'+f1(t.tot):'—'}</b><span class="tg-live"><i></i>jonli</span></div></div>
  ${last.length?`<div class="tg-bars">${last.map(x=>`<div title="${dd(x.day)}: ${f1(x.tot)} tanga"><i style="height:${Math.max(4,Math.round((+x.tot||0)/mx*40))}px"></i><small>${x.day.slice(8)}</small></div>`).join('')}</div>`:''}
  <div class="tg-more">Batafsil: kunlik hisob, sabablar, so'rovnoma va o'qituvchi yozuvlari ›</div>`;
 clearTimeout(_hT);_hT=setTimeout(()=>{if($('tgHome')&&!document.hidden)homeFill()},45000)}
async function boxFill(){const box=$('tgBox');if(!box||!ME||!ME.student_id)return;S.tgpm=S.tgpm||mo0();let D;
 try{const{data,error}=await sb.rpc('coin_student',{p_sid:ME.student_id,p_month:S.tgpm+'-01'});if(error)throw error;D=data}
 catch(e){box.innerHTML=`<div class="card"><p class="mut">${/coin_|PGRST202/.test(((e&&e.message)||'')+((e&&e.code)||''))?'Tanga hisobi tez orada yoqiladi.':esc(netMsg(e))}</p></div>`;return}
 const t=(D.days||[]).find(x=>x.day==td());
 box.innerHTML=`<div class="card"><div class="top"><b>${coin(24)} ${MN(S.tgpm)}</b><input type="month" id="tgPm" value="${S.tgpm}" max="${mo0()}" style="margin-left:auto"></div>
  <div class="tg-sum" style="margin-top:8px"><div class="tg-big">${f1(D.total)}<span>tanga</span></div>${t&&S.tgpm==mo0()?`<span class="mut">Bugun: <b>+${f1(t.tot)}</b> tanga (eng ko'pi 10)</span>`:''}</div></div>
  <div class="card">${detailHtml(D,false)}<p class="mut" style="margin:10px 0 0">Qo'shimcha yozuvlarni o'qituvchi yoki sinf rahbari sabab bilan kiritadi. Savol bo'lsa — «Fikr-mulohaza» bo'limi orqali yozing.</p></div>${RULES}`}
const _ph=pHome;pHome=function(X){let h=_ph.apply(this,arguments);try{if(X&&isMain(X.c)&&ME&&ME.student_id){
  const ix=['<div class="pals">','<div class="jwrap"','<div class="psec">Xizmatlar'].map(k=>h.indexOf(k)).filter(i=>i>=0);const at=ix.length?Math.min(...ix):-1;
  h=at>=0?h.slice(0,at)+HOME+h.slice(at):h+HOME}}catch(e){}return h};
const _ps=pSection;pSection=function(k,X){if(k=='tanga'&&X&&isMain(X.c)){const a=[...arguments];a[1]=Object.assign({},X,{tanga:'<div id="tgBox"><div class="ld"><i class="spin"></i>Yuklanmoqda…</div></div>'});return _ps.apply(this,a)}return _ps.apply(this,arguments)};
const _r=render;render=function(){const p=_r.apply(this,arguments);Promise.resolve(p).then(()=>{if($('tgHome'))homeFill();if($('tgBox'))boxFill()}).catch(()=>{});return p};

// ---------- Hodisalar ----------
document.addEventListener('click',e=>{const t=e.target.closest('.tg-pl,.tg-mn,.tg-dt,[data-tgt],[data-tgcl],#tgAll,#tgPdf');if(!t)return;
 if(t.classList.contains('tg-pl')||t.classList.contains('tg-mn')){coinPick(t.dataset.s,t.dataset.n,t.classList.contains('tg-pl')?1:-1);return}
 if(t.classList.contains('tg-dt')){coinDetail(t.dataset.s,t.dataset.n);return}
 if(t.dataset.tgt){S.tgt=t.dataset.tgt;render();return}
 if(t.dataset.tgcl){S.tgt='class';S.tgc=+t.dataset.tgcl;render();return}
 if(t.id=='tgAll'){S.tga=!S.tga;render();return}
 if(t.id=='tgPdf')pdf()});
document.addEventListener('change',e=>{const t=e.target;if(t.id=='tgMo'&&t.value){S.tgm=t.value;render()}else if(t.id=='tgCl'&&t.value){S.tgc=+t.value;render()}else if(t.id=='tgPm'&&t.value){S.tgpm=t.value;boxFill()}});

// Admin bo'limlari ro'yxatiga
const _ax=window.ADMX;window.ADMX=()=>(_ax?_ax():[]).concat(ME&&ME.role=='admin'?[[2,'tanga','Tanga reytingi',"Kunlik tangalar, haftalik so'rovnoma va ＋/− yozuvlar — butun maktab va sinflar",'award','#d4a017',coinsView]]:[]);
})();
