// ===== Uzoq kelmaganlar: ketma-ket 3 kun va undan ko'p kelmagan o'quvchilar =====
// Jadval: sinf, o'quvchi F.I.Sh, ota-ona telefoni, nechanchi kundan beri kelmayapti, oxirgi qo'ng'iroq natijasi.
// «Qo'ng'iroq qilish» tugmasi telefonni ochadi; qaytgach mas'ul xodim natijani (gaplashildi / javob bermadi /
// raqam noto'g'ri) va izohni yozadi — tarix saqlanadi, admin hammasini ko'rib turadi.
//  • Admin: «Davomat» bo'limida yangi tab «Uzoq kelmaganlar».
//  • «Davomat mas'uli» xodimi (Xodimlar va ruxsatlar → turi): kirganda faqat shu sahifa ochiladi.
// Baza: yurt/sql/31-uzoq-kelmaganlar.sql (long_absent, abs_call, abs_calls, profiles.dav).
(()=>{
const st=document.createElement('style');st.textContent=`
.lk-bar{display:flex;flex-wrap:wrap;gap:8px;align-items:center}.lk-bar .fld{width:auto}.lk-bar input[type=search]{flex:1;min-width:180px}
.lk-tabs{display:flex;gap:8px;flex-wrap:wrap;margin:0 0 12px}.lk-tabs .tab em{font-style:normal;margin-left:6px;padding:1px 8px;border-radius:999px;background:#e5484d;color:#fff;font-size:12px;font-weight:800}
.lk-kpi{display:grid;grid-template-columns:repeat(4,minmax(0,1fr));gap:10px;margin:12px 0}
.lk-kpi button{all:unset;cursor:pointer;box-sizing:border-box;padding:12px 14px;border-radius:14px;background:var(--zb);border:1.5px solid var(--ln)}
.lk-kpi button.on{border-color:var(--k);background:color-mix(in srgb,var(--k) 8%,var(--card))}
.lk-kpi b{display:block;font:800 24px system-ui,sans-serif;color:var(--k)}.lk-kpi span{color:var(--mut);font-size:13px}
.lk-t{width:100%;border-collapse:separate;border-spacing:0}.lk-t th{font-size:12.5px;color:var(--mut);text-align:left;padding:8px 10px;border-bottom:1px solid var(--ln);white-space:nowrap}
.lk-t td{padding:10px;border-bottom:1px solid var(--ln);vertical-align:middle;text-align:left}.lk-t small{display:block;color:var(--mut);font-size:12px;margin-top:2px}
.lk-nm{all:unset;cursor:pointer;font-weight:700;text-decoration:underline dotted;text-underline-offset:3px}
.lk-t td.lk-c b,.lk-nm{white-space:nowrap}.lk-t tbody tr:nth-child(even) td{background:transparent}
.lk-d{display:inline-block;min-width:58px;text-align:center;padding:4px 10px;border-radius:10px;font-weight:800;background:#fde8e6;color:#c4301f}
.lk-d.w{background:#fff0c9;color:#9a6700}
.lk-ph{white-space:nowrap;font-variant-numeric:tabular-nums}
.lk-st{display:inline-block;padding:3px 10px;border-radius:999px;font-size:12px;font-weight:800;white-space:nowrap}
.lk-st.no{background:#fde8e6;color:#c4301f}.lk-st.ok{background:#d9f2e3;color:#14803f}.lk-st.na{background:#fff0c9;color:#9a6700}.lk-st.bad{background:#e9ecef;color:#495057}
.lk-call{display:inline-flex;align-items:center;justify-content:center;gap:6px;padding:9px 14px;border-radius:12px;background:#12a150;color:#fff!important;font-weight:800;text-decoration:none;white-space:nowrap;border:0;cursor:pointer;font:inherit;font-weight:800}
.lk-call:hover{filter:brightness(1.07)}.lk-call.off{background:var(--zb);color:var(--mut)!important;cursor:not-allowed}
.lk-call .i{width:17px;height:17px}
.lk-ov{position:fixed;inset:0;z-index:9000;background:rgba(15,23,42,.5);display:grid;place-items:center;padding:16px;overflow:auto}
.lk-m{position:relative;width:min(460px,100%);max-height:90vh;overflow:auto;background:var(--card);color:var(--ink);border-radius:20px;padding:22px 20px;box-shadow:0 24px 60px rgba(0,0,0,.3)}
.lk-m h3{margin:0 0 4px;font-size:19px;padding-right:30px}.lk-x{position:absolute;top:10px;right:12px;border:0;background:transparent;font-size:26px;cursor:pointer;color:var(--mut)}
.lk-opt{display:flex;align-items:center;gap:10px;padding:11px 12px;border:1.5px solid var(--ln);border-radius:12px;margin:7px 0;cursor:pointer;font-weight:600}
.lk-opt input{width:18px;height:18px;accent-color:#12a150}.lk-opt:has(input:checked){border-color:#12a150;background:color-mix(in srgb,#12a150 8%,var(--card))}
.lk-m textarea{width:100%;box-sizing:border-box;margin-top:8px;padding:10px 12px;border:1px solid var(--ln);border-radius:12px;font:inherit;background:var(--zb);color:var(--ink)}
.lk-h{padding:10px 0;border-bottom:1px dashed var(--ln)}.lk-h small{color:var(--mut)}
.lk-sf{display:flex;align-items:center;gap:10px;flex-wrap:wrap;padding:10px 0;border-top:1px solid var(--ln)}.lk-sf>div{flex:1;min-width:200px;display:grid;gap:2px}
.lk-sf label{display:inline-flex;align-items:center;gap:6px;font-weight:700;cursor:pointer}.lk-sf input[type=checkbox]{width:18px;height:18px;accent-color:#12a150}
.lk-sf.off b{text-decoration:line-through;opacity:.6}
.lk-add{display:grid;grid-template-columns:repeat(auto-fill,minmax(180px,1fr));gap:8px;margin-top:10px}
.lk-push{display:flex;align-items:center;gap:10px;flex-wrap:wrap;margin:0 0 12px;padding:12px 16px;border-radius:16px;background:var(--card);border:1px solid var(--ln);border-left:4px solid #f59f00}
.lk-push.ok{border-left-color:#14803f}.lk-push span{flex:1;min-width:200px}
.lk-rk{display:flex;gap:8px;flex-wrap:wrap;align-items:center}
.lk-rc{padding:12px 0;border-bottom:1px dashed var(--ln)}.lk-rc .top{display:flex;gap:8px;flex-wrap:wrap;align-items:center}
.lk-hero{display:flex;align-items:center;gap:14px;flex-wrap:wrap}.lk-hero .i{width:26px;height:26px}
.lk-hi{width:52px;height:52px;border-radius:16px;display:grid;place-items:center;background:#fde8e6;color:#c4301f;flex:none}
@media (max-width:720px){
 .lk-kpi{grid-template-columns:repeat(2,minmax(0,1fr))}
 .lk-t thead{display:none}.lk-t,.lk-t tbody,.lk-t tr,.lk-t td{display:block;width:100%;box-sizing:border-box}
 .lk-t tr{border:1px solid var(--ln);border-radius:16px;padding:12px 14px;margin:0 0 10px;background:var(--card)}
 .lk-t td{border:0;padding:4px 0;display:flex;justify-content:space-between;gap:10px;align-items:center}
 .lk-t td::before{content:attr(data-l);color:var(--mut);font-size:12.5px;flex:none}
 .lk-t td.lk-n{display:none}.lk-t td.lk-a{padding-top:10px}.lk-t td.lk-a::before{display:none}.lk-t td.lk-a .lk-call{width:100%;padding:12px}
 .lk-t td small{text-align:right}}
@media (prefers-color-scheme:dark){.lk-d{background:#4a1a16;color:#ffa8a8}.lk-d.w{background:#3d2e00;color:#ffd43b}.lk-st.no{background:#4a1a16;color:#ffa8a8}.lk-st.ok{background:#12391f;color:#8ce99a}.lk-st.na{background:#3d2e00;color:#ffd43b}.lk-st.bad{background:#2b2f36;color:#ced4da}.lk-hi{background:#4a1a16;color:#ffa8a8}}`;
document.head.append(st);
Object.assign(IC,{phone:IC.phone||'<path d="M22 16.9v3a2 2 0 0 1-2.2 2 19.8 19.8 0 0 1-8.6-3.1 19.5 19.5 0 0 1-6-6 19.8 19.8 0 0 1-3.1-8.7A2 2 0 0 1 4.1 2h3a2 2 0 0 1 2 1.7c.1 1 .4 1.9.7 2.8a2 2 0 0 1-.5 2.1L8 9.9a16 16 0 0 0 6 6l1.3-1.3a2 2 0 0 1 2.1-.4c.9.3 1.8.6 2.8.7a2 2 0 0 1 1.7 2Z"/>',
 userx:IC.userx||'<path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="m17 8 5 5M22 8l-5 5"/>'});

const RES={gaplashildi:['ok','Gaplashildi'],javobsiz:['na','Javob bermadi'],notogri:['bad',"Raqam noto'g'ri"]};
const DAV=()=>!!ME&&!!ME._dav,canW=()=>!!ME&&(DAV()||(ME.role=='admin'&&(!ME._obs||ME._a2)));
const d9=p=>{const d=String(p||'').replace(/\D/g,'').slice(-9);return d.length==9?d:''};
const fph=p=>{const d=d9(p);return d?`+998 ${d.slice(0,2)} ${d.slice(2,5)} ${d.slice(5,7)} ${d.slice(7)}`:esc(p||'')};
const fdm=d=>{if(!d)return '';const[y,m,x]=String(d).slice(0,10).split('-');return `${x}.${m}`};
const fdt=v=>v?new Date(v).toLocaleString('ru-RU',{timeZone:TZ,day:'2-digit',month:'2-digit',hour:'2-digit',minute:'2-digit'}).replace(',',''):'';
const rer=()=>{if(DAV())render();else if(S.as)adminPage(++S.rt,true);else render()};
const NOSQL="Bu bo'lim uchun Supabase'da <b>31-uzoq-kelmaganlar.sql</b> ni ishga tushiring (yurt/sql sahifasi).";
const miss=e=>/long_absent|abs_call|PGRST202|schema cache/.test(((e&&e.message)||'')+((e&&e.code)||''))?NOSQL:esc(netMsg(e));

async function load(){S.lkMin=S.lkMin||3;const{data,error}=await sb.rpc('long_absent',{p_min:S.lkMin});if(error)throw error;S.lkD=data||[];S.lkN=S.lkMin==3?S.lkD.length:S.lkN;return S.lkD}

function rows(){const D=S.lkD||[],qq=(S.lkQ||'').trim().toLowerCase(),f=S.lkF||'all';
 return D.filter(r=>(!S.lkC||r.class_id==S.lkC)&&(!qq||(r.full_name+' '+r.class_name+' '+(r.phone||'')).toLowerCase().includes(qq))
  &&(f=='all'||(f=='none'&&!r.calls)||(f=='ok'&&r.last_call_result=='gaplashildi')||(f=='na'&&r.calls&&r.last_call_result!='gaplashildi')))}
const stat=r=>{if(!r.calls)return `<span class="lk-st no">Qo'ng'iroq qilinmagan</span>`;const[c,t]=RES[r.last_call_result]||['bad',r.last_call_result];
 return `<span class="lk-st ${c}">${t}</span><small>${fdt(r.last_call_at)}${r.last_call_by?' · '+esc(r.last_call_by):''}${r.calls>1?` · ${r.calls} marta`:''}</small>${r.last_call_note?`<small>«${esc(r.last_call_note)}»</small>`:''}`};
const callBtn=r=>{const d=d9(r.phone);return d?`<a class="lk-call" href="tel:+998${d}" data-lkc="${r.student_id}">${ic('phone')}Qo'ng'iroq qilish</a>`:`<span class="lk-call off" title="Ota-ona telefoni kiritilmagan">${ic('phone')}Raqam yo'q</span>`};
function listHtml(){const L=rows();
 if(!(S.lkD||[]).length)return `<p class="mut" style="margin:12px 0 0">✅ Hozir ketma-ket ${S.lkMin||3} kun va undan ko'p kelmagan o'quvchi yo'q.</p>`;
 if(!L.length)return `<p class="mut" style="margin:12px 0 0">Tanlangan filtr bo'yicha o'quvchi topilmadi.</p>`;
 return `<div class="wrap" style="margin-top:4px"><table class="lk-t" style="min-width:0"><thead><tr><th>№</th><th>Sinf</th><th>O'quvchi</th><th>Kelmagan</th><th>Ota-ona telefoni</th><th>Holat</th><th></th></tr></thead><tbody>
 ${L.map((r,i)=>`<tr><td class="lk-n" data-l="№">${i+1}</td><td class="lk-c" data-l="Sinf"><b>${esc(r.class_name)}</b></td>
  <td data-l="O'quvchi"><span><button class="lk-nm" data-lkh="${r.student_id}">${esc(r.full_name)}</button>${r.excused_days?`<small>${r.excused_days} kuni sababli</small>`:''}</span></td>
  <td data-l="Kelmagan"><span><span class="lk-d${r.days>=5?'':' w'}">${r.days} kun</span><small>${fdm(r.since)} dan beri${r.last_present?` · oxirgi kelgan: ${fdm(r.last_present)}`:''}</small></span></td>
  <td data-l="Ota-ona telefoni" class="lk-ph">${r.phone?fph(r.phone):'—'}</td>
  <td data-l="Holat"><span>${stat(r)}</span></td><td class="lk-a">${callBtn(r)}</td></tr>`).join('')}</tbody></table></div>`}

const MAINA=()=>!!ME&&ME.role=='admin'&&!ME._obs&&!ME._bux&&!ME._a2;
// Bosh admin: mas'ul xodimlar (ism, telefon, parol) — «Davomat mas'uli» profili
async function staffCard(){let R=[],err=null;try{const r=await sb.rpc('dav_staff_list');if(r.error)throw r.error;R=r.data||[]}catch(e){err=e}
 if(err)return `<div class="card"><b>${ic('users')}Mas'ul xodimlar (qo'ng'iroq qiluvchi)</b><p class="mut">${/dav_staff|PGRST202|schema cache/.test((err.message||'')+(err.code||''))?"Xodim biriktirish uchun Supabase'da <b>32-mas-ul-xodim.sql</b> ni ishga tushiring (yurt/sql sahifasi).":esc(netMsg(err))}</p></div>`;
 return `<div class="card"><b>${ic('users')}Mas'ul xodimlar (qo'ng'iroq qiluvchi)</b>
 <p class="mut" style="margin:4px 0 6px">Xodim faqat shu jadvalni ko'radi — o'quvchilarning boshqa ma'lumotlari va baholari unga ko'rinmaydi. Kirish: telefon raqam va parol. Har kuni 10:30 da yangi uzoq kelmaganlar haqida telefoniga xabar boradi.</p>
 ${R.map(r=>`<div class="lk-sf${r.active?'':' off'}"><div><b>${esc(r.name||'')}</b><span class="mut">${r.phone?fph(r.phone)+' · ':''}${r.last_sign_in?'oxirgi kirish: '+fdt(r.last_sign_in):'hali kirmagan'} · ${r.calls} ta qo'ng'iroq</span></div>
  <label><input type="checkbox" class="lk-act" data-u="${r.user_id}"${r.active?' checked':''}> faol</label><button class="tab lk-pw" data-u="${r.user_id}">${ic('key')}Parol</button></div>`).join('')||'<p class="mut">Hozircha xodim biriktirilmagan.</p>'}
 <div class="lk-add"><input class="fld" id="lkn" placeholder="Ism familiya" autocomplete="off"><input class="fld" id="lkp" type="tel" inputmode="tel" placeholder="Telefon: +998 90 123 45 67" autocomplete="off"><input class="fld" id="lkw" type="text" placeholder="Parol (kamida 6 belgi)" autocomplete="off"><button class="btn" id="lkadd">${ic('users')}Xodim biriktirish</button></div></div>`}
// Xodim sahifasi: bildirishnoma holati
async function pushBar(){if(typeof pushOK!='function'||!pushOK())return '';
 if(typeof isIOS=='function'&&isIOS()&&!standalone())return `<div class="lk-push"><span>🔔 Telefoningizga xabar kelishi uchun ilovani bosh ekranga o'rnating: Safari'da «Ulashish» → «Bosh ekranga qo'shish», so'ng ilovani shu yerdan oching.</span></div>`;
 const sub=await pushSub().catch(()=>null),on=!!sub&&Notification.permission=='granted';
 if(on)return `<div class="lk-push ok"><span>✅ <b>Bildirishnoma yoqilgan</b> — yangi uzoq kelmagan o'quvchi paydo bo'lganda har kuni 10:30 da xabar keladi.</span><button class="tab" id="pushTest">Sinov</button></div>`;
 if(Notification.permission=='denied')return `<div class="lk-push"><span>🔕 Bildirishnomalar telefon sozlamalarida taqiqlangan. Sozlamalar → ilovalar → brauzer → Bildirishnomalar → ruxsat bering, so'ng sahifani yangilang.</span></div>`;
 return `<div class="lk-push"><span>🔔 Yangi 3 kun va undan ko'p kelmagan o'quvchi paydo bo'lganda telefoningizga xabar kelsinmi?</span><button class="btn" id="pushOn">Bildirishnomani yoqish</button></div>`}
// ---- Hisobot: kunlik / haftalik qo'ng'iroqlar (sabablar bilan) ----
const lkTabs=()=>`<div class="lk-tabs" style="margin:0 0 10px"><button class="tab ${S.lkT!='rep'?'on':''}" data-lkt="list">${ic('phone')}Ro'yxat</button><button class="tab ${S.lkT=='rep'?'on':''}" data-lkt="rep">${ic('doc')}Hisobot (kunlik / haftalik)</button></div>`;
const weekOf=d=>{const t=new Date(d+'T00:00:00Z'),wd=(t.getUTCDay()+6)%7,m=new Date(t.getTime()-wd*864e5),e=new Date(m.getTime()+6*864e5),f=x=>x.toISOString().slice(0,10);return[f(m),f(e)]};
const fdl=d=>{const[y,m,x]=String(d).split('-');return `${+x}-${MON[+m-1]} ${y}`};
async function repHtml(){S.lkK=S.lkK||'day';S.lkRd=S.lkRd||nowT().d;const[a,b]=S.lkK=='week'?weekOf(S.lkRd):[S.lkRd,S.lkRd];let R;
 try{const r=await sb.rpc('abs_report',{p_from:a,p_to:b});if(r.error)throw r.error;R=r.data||[]}
 catch(e){return lkTabs()+`<div class="card"><p class="mut">${/abs_report|PGRST202|schema cache/.test((e.message||'')+(e.code||''))?"Hisobot uchun Supabase'da <b>33-qongiroq-hisobot.sql</b> ni ishga tushiring (yurt/sql sahifasi).":esc(netMsg(e))}</p></div>`}
 S.lkR=R;S.lkRp=[a,b];const cnt=k=>R.filter(x=>x.result==k).length,per=S.lkK=='week'?fdl(a)+' — '+fdl(b):fdl(a);
 return lkTabs()+`<div class="card"><div class="lk-rk"><button class="tab ${S.lkK!='week'?'on':''}" data-lkk="day">Kunlik</button><button class="tab ${S.lkK=='week'?'on':''}" data-lkk="week">Haftalik</button><input type="date" class="fld" id="lkrd" value="${S.lkRd}" max="${nowT().d}" style="margin-left:auto;width:auto"></div>
 <p class="mut" style="margin:8px 0 0">${per}</p>
 <div class="lk-kpi"><button style="--k:#1a5cff;cursor:default"><b>${R.length}</b><span>qo'ng'iroq</span></button><button style="--k:#12a150;cursor:default"><b>${cnt('gaplashildi')}</b><span>gaplashildi</span></button><button style="--k:#e8590c;cursor:default"><b>${cnt('javobsiz')+cnt('notogri')}</b><span>javob yo'q / raqam xato</span></button><button style="--k:#7048e8;cursor:default"><b>${R.filter(x=>x.note).length}</b><span>sabab yozilgan</span></button></div>
 ${R.length?R.map(x=>{const[c,t]=RES[x.result]||['bad',x.result];return `<div class="lk-rc"><div class="top"><b>${esc(x.full_name)}</b><span class="mut">${esc(x.class_name)}</span><span class="mut" style="margin-left:auto">${fdt(x.called_at)}</span></div>
  <div class="top"><span class="lk-st ${c}">${t}</span><span class="mut">${x.by_name?esc(x.by_name):''}${x.days_absent?` · ${x.days_absent} kun kelmagan`:''}${x.phone?' · '+fph(x.phone):''}</span></div>${x.note?`<div style="margin-top:4px"><b>Sabab:</b> ${esc(x.note)}</div>`:''}</div>`}).join('')
  :`<p class="mut" style="margin:12px 0 0">Bu davrda qo'ng'iroq yozilmagan.</p>`}
 ${R.length?`<div class="top" style="margin-top:12px"><button class="tab" id="lkrpdf">${ic('printer')}PDF yuklash (sabablar bilan)</button></div>`:''}</div>`}
function repPdf(){const R=S.lkR||[],[a,b]=S.lkRp||[nowT().d,nowT().d];if(!R.length)return;const per=a==b?fdl(a):fdl(a)+' — '+fdl(b),cnt=k=>R.filter(x=>x.result==k).length;
 printDoc("Qo'ng'iroq hisoboti — "+per,`<h2>O'quvchilar bilan bog'lanish hisoboti — ${per}</h2><p class="m">Jami qo'ng'iroq: ${R.length} · gaplashildi: ${cnt('gaplashildi')} · javob bermadi: ${cnt('javobsiz')} · raqam noto'g'ri: ${cnt('notogri')} · sabab yozilgan: ${R.filter(x=>x.note).length}</p>
 <table><tr><th style="width:26px">№</th><th>Vaqt</th><th>Sinf</th><th>O'quvchi</th><th>Telefon</th><th>Xodim</th><th>Natija</th><th>Kelmagan</th><th>Sabab</th></tr>
 ${R.map((x,i)=>`<tr><td class="n">${i+1}</td><td>${fdt(x.called_at)}</td><td>${esc(x.class_name)}</td><td>${esc(x.full_name)}</td><td>${x.phone?fph(x.phone):'—'}</td><td>${esc(x.by_name||'')}</td><td>${(RES[x.result]||['',x.result])[1]}</td><td>${x.days_absent?x.days_absent+' kun':'—'}</td><td>${esc(x.note||'')||'—'}</td></tr>`).join('')}</table>`)}
async function longHtml(){if(S.lkT=='rep')return await repHtml();let D;try{D=await load()}catch(e){return `<div class="card"><p class="mut">${miss(e)}</p></div>`}
 const n0=D.filter(r=>!r.calls).length,ok=D.filter(r=>r.last_call_result=='gaplashildi').length,na=D.filter(r=>r.calls&&r.last_call_result!='gaplashildi').length,f=S.lkF||'all';
 const cls=[...new Map(D.map(r=>[r.class_id,r.class_name])).entries()].sort((a,b)=>String(a[1]).localeCompare(String(b[1]),'uz',{numeric:true}));
 if(S.lkC&&!cls.some(c=>c[0]==S.lkC))S.lkC='';
 const kp=(k,n,t,c)=>`<button class="${f==k?'on':''}" data-lkf="${k}" style="--k:${c}"><b>${n}</b><span>${t}</span></button>`;
 return lkTabs()+`<div class="card"><div class="lk-bar"><b style="margin-right:auto">${ic('userx')}Uzoq kelmagan o'quvchilar</b>
  <select class="fld" id="lkMin" aria-label="Necha kun">${[3,4,5,7,10].map(n=>`<option value="${n}"${n==S.lkMin?' selected':''}>ketma-ket ${n} kun va undan ko'p</option>`).join('')}</select>
  <button class="tab" id="lkPdf">${ic('printer')}PDF</button></div>
  <p class="mut" style="margin:8px 0 0">Oxirgi marta kelgan kunidan keyin ketma-ket kelmagan kunlar (davomat belgilangan maktab kunlari; sababli kunlar ham kiradi). «Qo'ng'iroq qilish» ni bosing — gaplashgach natijani yozing.</p>
  <div class="lk-kpi">${kp('all',D.length,"jami o'quvchi",'#1a5cff')}${kp('none',n0,"qo'ng'iroq qilinmagan",'#e03131')}${kp('ok',ok,'gaplashildi','#12a150')}${kp('na',na,"javob yo'q / raqam xato",'#e8590c')}</div>
  <div class="lk-bar"><input type="search" class="fld" id="lkQ" placeholder="Ism, sinf yoki telefon bo'yicha qidirish" value="${esc(S.lkQ||'')}">
  <select class="fld" id="lkC"><option value="">Barcha sinflar</option>${cls.map(([id,n])=>`<option value="${id}"${id==S.lkC?' selected':''}>${esc(n)}</option>`).join('')}</select></div>
  <div id="lkBox">${listHtml()}</div></div>${MAINA()&&!DAV()?await staffCard():''}`}
const repaint=()=>{const b=$('lkBox');if(b)b.innerHTML=listHtml()};

// ---- Oynalar: natija yozish va tarix ----
function modal(h){const o=document.createElement('div');o.className='lk-ov';o.innerHTML=`<div class="lk-m" role="dialog" aria-modal="true"><button class="lk-x" aria-label="Yopish">×</button>${h}</div>`;
 document.body.append(o);o.addEventListener('click',e=>{if(e.target==o||e.target.closest('.lk-x'))o.remove()});return o}
function resultModal(sid){if(!canW())return;const r=(S.lkD||[]).find(x=>x.student_id==sid);if(!r||document.querySelector('.lk-ov'))return;
 const m=modal(`<h3>${ic('phone')}Qo'ng'iroq natijasi</h3><p class="mut" style="margin:0 0 8px">${esc(r.full_name)} · ${esc(r.class_name)} · ${r.phone?fph(r.phone):''}<br>${r.days} kundan beri kelmayapti</p>
  ${Object.entries(RES).map(([k,[,t]],i)=>`<label class="lk-opt"><input type="radio" name="lkr" value="${k}"${i==0?' checked':''}>${t}</label>`).join('')}
  <textarea id="lkNote" rows="3" maxlength="500" placeholder="Izoh: kelmaslik sababi, qachon keladi (masalan: «Kasal, dushanba keladi»)"></textarea>
  <div style="display:flex;gap:8px;margin-top:12px"><button class="btn" id="lkSave" style="flex:1">${ic('check')}Saqlash</button><button class="tab lk-x2">Keyinroq</button></div>`);
 m.querySelector('.lk-x2').onclick=()=>m.remove();
 m.querySelector('#lkSave').onclick=async e=>{const b=e.currentTarget,res=(m.querySelector('input[name=lkr]:checked')||{}).value,note=m.querySelector('#lkNote').value;b.disabled=true;
  const{error}=await sb.rpc('abs_call',{p_sid:sid,p_result:res,p_note:note});b.disabled=false;if(error){flash(miss(error).replace(/<[^>]+>/g,''));return}
  m.remove();flash("✅ Qo'ng'iroq natijasi saqlandi");rer()}}
async function histModal(sid){const r=(S.lkD||[]).find(x=>x.student_id==sid)||{};const m=modal(`<h3>${esc(r.full_name||'')}</h3><p class="mut" style="margin:0 0 8px">${esc(r.class_name||'')} · ${r.days||0} kundan beri kelmayapti (${fdm(r.since)} dan)</p><div id="lkHist"><div class="ld"><i class="spin"></i>Yuklanmoqda…</div></div>
  <div style="display:flex;gap:8px;margin-top:12px;flex-wrap:wrap">${r.student_id?callBtn(r):''}${canW()?`<button class="tab" data-lkw="${sid}">${ic('edit')}Natija yozish</button>`:''}</div>`);
 const{data,error}=await sb.rpc('abs_calls',{p_sid:sid});const H=error?null:data||[],box=m.querySelector('#lkHist');if(!box)return;
 box.innerHTML=!H?`<p class="mut">${miss(error)}</p>`:H.length?`<b>Qo'ng'iroqlar tarixi</b>${H.map(h=>{const[c,t]=RES[h.result]||['bad',h.result];return `<div class="lk-h"><span class="lk-st ${c}">${t}</span> <small>${fdt(h.called_at)}${h.by_name?' · '+esc(h.by_name):''}</small>${h.note?`<div style="margin-top:4px">${esc(h.note)}</div>`:''}</div>`}).join('')}`:`<p class="mut">Hali qo'ng'iroq qilinmagan.</p>`}

function pdf(){const L=rows();if(!L.length){flash("Ro'yxat bo'sh");return}
 printDoc(`Uzoq kelmagan o'quvchilar — ${nowT().lbl}`,`<p class="m">Ketma-ket ${S.lkMin||3} kun va undan ko'p kelmaganlar${S.lkC?' · '+esc((L[0]||{}).class_name||''):''}</p><table><tr><th style="width:28px">№</th><th>Sinf</th><th>O'quvchi</th><th>Kelmagan</th><th>Ota-ona telefoni</th><th>Qo'ng'iroq natijasi</th></tr>
 ${L.map((r,i)=>`<tr><td class="n">${i+1}</td><td>${esc(r.class_name)}</td><td>${esc(r.full_name)}</td><td>${r.days} kun (${fdm(r.since)} dan)${r.excused_days?`, ${r.excused_days} kuni sababli`:''}</td><td>${r.phone?fph(r.phone):'—'}</td><td>${r.calls?`${(RES[r.last_call_result]||['',r.last_call_result])[1]} · ${fdt(r.last_call_at)}${r.last_call_by?' · '+esc(r.last_call_by):''}${r.last_call_note?' — '+esc(r.last_call_note):''}`:"Qo'ng'iroq qilinmagan"}</td></tr>`).join('')}</table><p><b>Jami: ${L.length} nafar</b></p>`)}

// ---- Hodisalar ----
document.addEventListener('click',e=>{const t=e.target;
 if(t.closest('#lkOut')){signOut();return}
 const c=t.closest('[data-lkc]');if(c){const sid=c.dataset.lkc,o=document.querySelector('.lk-ov');if(o)o.remove();if(canW())setTimeout(()=>resultModal(sid),700);return}
 const w=t.closest('[data-lkw]');if(w){const o=document.querySelector('.lk-ov');if(o)o.remove();resultModal(w.dataset.lkw);return}
 const h=t.closest('[data-lkh]');if(h){histModal(h.dataset.lkh);return}
 const f=t.closest('[data-lkf]');if(f){S.lkF=f.dataset.lkf;document.querySelectorAll('[data-lkf]').forEach(x=>x.classList.toggle('on',x==f));repaint();return}
 const m=t.closest('[data-abm]');if(m){S.abM=m.dataset.abm;rer();return}
 if(t.closest('#lkPdf'))pdf()});
document.addEventListener('click',e=>{const t=e.target;
 const k=t.closest('[data-lkt]');if(k){S.lkT=k.dataset.lkt;rer();return}
 const w=t.closest('[data-lkk]');if(w){S.lkK=w.dataset.lkk;rer();return}
 if(t.closest('#lkrpdf'))repPdf()});
document.addEventListener('change',e=>{if(e.target.id=='lkrd'&&e.target.value){S.lkRd=e.target.value;rer()}});
document.addEventListener('change',e=>{const t=e.target;if(t.id=='lkMin'){S.lkMin=+t.value;rer()}else if(t.id=='lkC'){S.lkC=t.value?+t.value:'';repaint()}});
document.addEventListener('input',e=>{if(e.target.id=='lkQ'){S.lkQ=e.target.value;repaint()}});

// ---- Mas'ul xodimni biriktirish (bosh admin) ----
document.addEventListener('click',async e=>{const t=e.target.closest('.lk-pw,#lkadd');if(!t||!MAINA())return;
 if(t.classList.contains('lk-pw')){const pw=prompt('Yangi parol (kamida 6 belgi):');if(!pw)return;if(pw.trim().length<6){flash("Parol kamida 6 belgidan iborat bo'lsin");return}
  const{error}=await sb.rpc('admin_set_password',{p_id:t.dataset.u,p_pw:pw.trim()});flash(error?netMsg(error):"✅ Parol yangilandi");return}
 const n=$('lkn').value.trim(),pn=PE($('lkp').value),pw=$('lkw').value.trim();
 if(!n||!pn||pw.length<6){flash("Ism, telefon (9 raqam) va kamida 6 belgili parolni kiriting");return}
 t.disabled=true;try{const tmp=supabase.createClient(API,KEY,{auth:{persistSession:false,autoRefreshToken:false,storageKey:'tmp-davomat'}});
  const{data,error}=await tmp.auth.signUp({email:EM('o',pn),password:pw});
  if(error){flash(/registered|exists/i.test(error.message)?"Bu telefon bilan akkaunt allaqachon bor — «Xodimlar va ruxsatlar» bo'limida uni «Davomat mas'uli» qiling":error.message);return}
  const{error:e2}=await sb.rpc('dav_staff_add',{p_user:data.user.id,p_name:n,p_phone:pn});if(e2){flash(/dav_staff|PGRST202/.test(e2.message||'')?"Avval Supabase'da 32-mas-ul-xodim.sql ni ishga tushiring":netMsg(e2));return}
  flash(`✅ Xodim biriktirildi: ${n}. Kirish: ${fph(pn)} va parol ${pw}`);rer()}finally{t.disabled=false}});
document.addEventListener('change',async e=>{const t=e.target;if(!t.classList.contains('lk-act')||!MAINA())return;
 const{error}=await sb.rpc('dav_staff_set',{p_user:t.dataset.u,p_active:t.checked});if(error){flash(netMsg(error));t.checked=!t.checked;return}
 t.closest('.lk-sf').classList.toggle('off',!t.checked);flash(t.checked?'✅ Profil yoqildi':"Profil o'chirildi — xodim kira olmaydi")});

// ---- Admin: «Davomat» bo'limiga tab ----
const _av=absView;
absView=async function(){const m=S.abM||'bugun';
 const tabs=n=>`<div class="lk-tabs"><button class="tab ${m=='bugun'?'on':''}" data-abm="bugun">${ic('calcheck')}Bugun kelmaganlar</button><button class="tab ${m=='uzoq'?'on':''}" data-abm="uzoq">${ic('userx')}Uzoq kelmaganlar (3+ kun)${n?`<em>${n}</em>`:''}</button></div>`;
 if(m=='uzoq'){const h=await longHtml();return tabs(S.lkN)+h}
 const[h,n]=await Promise.all([_av.apply(this,arguments),sb.rpc('long_absent',{p_min:3}).then(r=>r.error?null:(r.data||[]).length,()=>null)]);
 if(n!=null)S.lkN=n;return tabs(S.lkN)+h};

// ---- «Davomat mas'uli» xodimi: alohida sahifa ----
const _lm=loadMe;
loadMe=async function(uid){let p=null;try{let r=await sb.from('profiles').select('role,dav,dav_active').eq('id',uid).maybeSingle();if(r.error)r=await sb.from('profiles').select('role,dav').eq('id',uid).maybeSingle();p=r.error?null:r.data}catch(e){}
 if(!p||p.role!='teacher'||!p.dav)return _lm.apply(this,arguments);
 if(p.dav_active===false){$('out').style.display='';document.body.classList.add('in');flash('');const ch=$('chips');if(ch)ch.innerHTML='';
  $('view').innerHTML=`<div class="card" style="text-align:center;padding:28px 18px"><div class="lk-hi" style="margin:0 auto 10px">${ic('phone')}</div><b style="font-size:19px">Profilingiz vaqtincha o'chirilgan</b><p class="mut" style="margin:8px 0 14px">Davomat mas'uli profili hozir faol emas. Maktab ma'muriyatiga murojaat qiling.</p><button class="btn" id="lkOut">Chiqish</button></div>`;return}
 try{ME=await q(sb.from('profiles').select('*').eq('id',uid).single());CL=await q(sb.from('classes').select('id,name,kind,grp,grade,subject,teacher_name').order('id'))}catch(e){retryView(e);return}
 $('out').style.display='';document.body.classList.add('in');flash('');
 ME._dav=1;ME.perms=[];ME.roles={};ME.subj={};ME.cls=[];S.lkMin=S.lkMin||3;render()};
const _r=render;
render=async function(){
 if(DAV()){flush();const tk=++S.rt;const ch=$('chips');if(ch)ch.innerHTML='';document.body.classList.remove('hs-side');
  $('view').innerHTML='<div class="ld"><i class="spin"></i>Yuklanmoqda…</div>';let h='';const t=nowT();
  try{h=(await pushBar().catch(()=>''))+await longHtml()}catch(e){h=`<div class="card"><p class="mut">${esc(netMsg(e))}</p></div>`}
  if(tk==S.rt)$('view').innerHTML=`<div class="card"><div class="lk-hero"><span class="lk-hi">${ic('phone')}</span><div><b style="font-size:20px">Assalomu alaykum, ${esc(String(ME.full_name||'').split(/\s+/)[1]||ME.full_name||'')}!</b><br><span class="mut">Davomat mas'uli · ${t.wd}, ${t.lbl}</span></div></div>
   <p class="mut" style="margin:10px 0 0">Quyidagi o'quvchilar maktabga ketma-ket ${S.lkMin||3} kun va undan ko'p kelmagan. Har biriga «Qo'ng'iroq qilish» tugmasi orqali ota-onasiga qo'ng'iroq qiling va natijani yozing — ma'muriyat hammasini ko'rib turadi.</p></div>`+h;
  return}
 return _r.apply(this,arguments)};
})();
