// Modul: Jonli darslar (sozlama: modullar.jonli_dars, jadval fayli: MAKTAB.jadval — masalan 'jadval.json').
// Dars jadvali Excel'dan yasaladi (yurt/jadval/jadval-yasash.py) va statik JSON sifatida o'qiladi.
//  * Admin, yordamchi admin, kuzatuvchi: «Jonli darslar» bo'limi — har bir sinfda hozir qaysi dars ketyapti
//    (jonli), istalgan kun jadvali, bosh sahifada «Hozir darsda» bloki.
//  * Ota-ona: bosh sahifada farzandi hozir qaysi darsda (qolgan vaqt bilan) va bugungi jadval; haftalik jadval.
//  * O'qituvchi: sinf oynasida shu sinfning hozirgi darsi.
// Aniqlik: vaqt Toshkent bo'yicha; telefon soati noto'g'ri bo'lsa, server vaqti (HTTP «Date») bilan tuzatiladi;
// daqiqa almashishi bilan va ilova qayta ochilganda yangilanadi.
(function(){if(!ON('jonli_dars'))return;
const SRC=M.jadval||'jadval.json';let JAD=null,JP=null,OFF=0;
function loadJ(){if(JAD)return Promise.resolve(JAD);if(JP)return JP;const t0=Date.now();
 JP=fetch(SRC+'?t='+Math.floor(t0/6e5),{cache:'no-cache'}).then(r=>{const t1=Date.now(),hd=Date.parse(r.headers.get('date')||'');
   if(hd){const o=hd-(t0+t1)/2;OFF=Math.abs(o)>90e3?o:0}if(!r.ok)throw new Error(r.status);return r.json()})
  .then(j=>{JAD=j&&j.classes?j:{classes:{}};return JAD}).catch(()=>{JP=null;return{classes:{}}});return JP}
loadJ();
// Toshkent vaqti (tuzatilgan): sana, daqiqa, hafta kuni (1 — dushanba … 7 — yakshanba)
function nowJ(){const p={};new Intl.DateTimeFormat('en-GB',{timeZone:TZ,year:'numeric',month:'2-digit',day:'2-digit',hour:'2-digit',minute:'2-digit',second:'2-digit',hourCycle:'h23'})
  .formatToParts(new Date(Date.now()+OFF)).forEach(x=>p[x.type]=x.value);const d=`${p.year}-${p.month}-${p.day}`;
 return{d,min:+p.hour*60+ +p.minute,sec:+p.second,hm:p.hour+':'+p.minute,dw:new Date(d+'T12:00:00Z').getUTCDay()||7}}
const toMin=t=>{const x=String(t||'').split(':');return(+x[0])*60+(+x[1]||0)},dwOf=d=>new Date(d+'T12:00:00Z').getUTCDay()||7;
const DOWN=['','Dushanba','Seshanba','Chorshanba','Payshanba','Juma','Shanba','Yakshanba'];
const schedOf=c=>c&&JAD&&JAD.classes?JAD.classes[String(c.id)]:null;
const dayList=(C,dw)=>C?(C.days[String(dw)]||[]).slice().sort((a,b)=>toMin(a.start)-toMin(b.start)):null;
const left=m=>m>=60?`${m/60|0} soat ${m%60} daq`:`${m} daq`;
function subIcon(n){n=(n||'').toLowerCase();
 if(/matem|математ|logic|mantiq/.test(n))return '📐';if(/mental|ментал/.test(n))return '🧮';if(/ingliz|english|ielts|cefr|англ/.test(n))return '🇬🇧';
 if(/arab|араб/.test(n))return '🕌';if(/rus tili|русск|рус\./.test(n))return '🇷🇺';if(/ona til|узбек|o'qish|чтение|читат|kitobxon|savod|букварь|adabiyot|литерат/.test(n))return '📖';
 if(/yozuv|письмо|чистопис/.test(n))return '✍️';if(/fizika/.test(n))return '🔬';if(/kimyo/.test(n))return '🧪';if(/biolog|science|tabiiy/.test(n))return '🧬';
 if(/informat|информат|\bit\b/.test(n))return '💻';if(/tarix|истор|huquq/.test(n))return '🏛️';if(/geograf/.test(n))return '🗺️';if(/shaxmat|шахмат/.test(n))return '♟️';
 if(/jismoniy|физкульт|sport|taekvondo|тхэквондо|gimnast/.test(n))return '🏃';if(/musiqa|музык/.test(n))return '🎵';if(/tasviriy|изо/.test(n))return '🎨';
 if(/texnolog|технолог|mohir/.test(n))return '🛠️';if(/notiq|ритор/.test(n))return '🎤';if(/tarbiya|воспит|kelajak|будущ/.test(n))return '🌱';
 if(/uyga vazifa|домашн/.test(n))return '📝';if(/zakovat|moliya|savodxon/.test(n))return '💡';return '📘'}
// Ro'yxat va vaqt bo'yicha holat: now | lunch | break | before | done | none | off (dam olish)
function stateOf(list,now,dw){if(dw>5&&!(list&&list.length))return{k:'off'};if(!list||!list.length)return{k:'none'};
 const L=list.filter(l=>!l.lunch),lu=list.filter(l=>l.lunch),first=L[0],last=L[L.length-1];
 const cur=L.find(l=>now>=toMin(l.start)&&now<toMin(l.end));if(cur){const a=toMin(cur.start),b=toMin(cur.end);return{k:'now',l:cur,left:b-now,pct:Math.round((now-a)/(b-a)*100),next:L.find(l=>toMin(l.start)>=b)}}
 const lun=lu.find(l=>now>=toMin(l.start)&&now<toMin(l.end));if(lun)return{k:'lunch',l:lun,left:toMin(lun.end)-now,next:L.find(l=>toMin(l.start)>=toMin(lun.end))};
 if(first&&now<toMin(first.start))return{k:'before',l:first,left:toMin(first.start)-now};
 if(last&&now>=toMin(last.end))return{k:'done',l:last};
 const nx=L.find(l=>toMin(l.start)>now);return{k:'break',l:nx,left:nx?toMin(nx.start)-now:0}}
const LBL={now:'Darsda',lunch:'Tanaffus',break:'Tanaffus',before:'Boshlanmagan',done:'Tugagan',none:"Dars yo'q",off:'Dam olish'};
const mealIc=l=>/nonushta/i.test(l.name||'')?'🥐':'🍽';

const st=document.createElement('style');st.textContent=`
.jwrap{display:flex;flex-direction:column;gap:12px;margin:0 0 14px}
.jlive{background:var(--card);border:2px solid #16a34a;border-radius:18px;padding:14px 16px;box-shadow:var(--sh)}
.jlive.soon{border-color:var(--ln)}.jlive.meal{border-color:#f59f00}
.jlh{display:flex;align-items:center;gap:8px;font-size:11.5px;font-weight:800;color:#16a34a;text-transform:uppercase;letter-spacing:.05em}
.jlive.soon .jlh{color:var(--mut)}.jlive.meal .jlh{color:#d97706}
.jpz{width:9px;height:9px;border-radius:50%;background:#16a34a;box-shadow:0 0 0 0 rgba(22,163,74,.5);animation:jpz 1.6s infinite;flex:none}
.jpz.g{background:var(--mut);animation:none}.jlive.meal .jpz{background:#f59f00;animation:none}
@keyframes jpz{70%{box-shadow:0 0 0 8px transparent}100%{box-shadow:0 0 0 0 transparent}}
.jlb{display:flex;align-items:center;gap:12px;margin-top:10px}
.jli{width:46px;height:46px;border-radius:14px;background:color-mix(in srgb,#16a34a 12%,var(--card));display:grid;place-items:center;font-size:22px;flex:none}
.jlm{min-width:0;flex:1}.jls{font-size:17px;font-weight:800;line-height:1.15}.jlt2{font-size:12.5px;color:var(--mut);font-weight:600;margin-top:2px}
.jlr{text-align:right;flex:none}.jlc{font-size:14px;font-weight:800;font-variant-numeric:tabular-nums}.jln{font-size:11.5px;color:#16a34a;font-weight:700}
.jlive.soon .jln{color:var(--mut)}.jlive.meal .jln{color:#d97706}
.jbar{height:6px;border-radius:3px;background:var(--ln);margin-top:12px;overflow:hidden}.jbar i{display:block;height:100%;background:#16a34a;border-radius:3px;transition:width .6s}
.jnx{margin-top:8px;font-size:12.5px;color:var(--mut)}.jnx b{color:var(--ink)}
.jsh{display:flex;align-items:center;justify-content:space-between;gap:8px;margin:2px 2px -2px}
.jsh b{font-size:15px;font-weight:800;display:inline-flex;align-items:center;gap:6px}.jsh span{font-size:12px;color:var(--mut);font-weight:700}
.jweek{font:inherit;font-size:13px;font-weight:700;color:var(--b1,#1a5cff);background:none;border:0;cursor:pointer;padding:2px 4px}
.jsched{background:var(--card);border:1px solid var(--ln);border-radius:16px;padding:4px 14px;box-shadow:var(--sh)}
.jles{display:flex;align-items:center;gap:12px;padding:10px 0;border-bottom:1px solid var(--ln)}.jles:last-child{border-bottom:0}
.jnum{width:28px;height:28px;border-radius:9px;background:color-mix(in srgb,var(--mut) 12%,transparent);color:var(--mut);display:grid;place-items:center;font-size:12.5px;font-weight:800;flex:none}
.jles.done{opacity:.55}.jles.done .jnum{background:color-mix(in srgb,#16a34a 16%,transparent);color:#16a34a}
.jles.now{background:color-mix(in srgb,#16a34a 8%,var(--card));margin:0 -14px;padding:10px 14px;border-radius:12px}.jles.now .jnum{background:#16a34a;color:#fff}.jles.now .jsub{color:#15803d}
.jinfo{min-width:0;flex:1}.jsub{font-size:14.5px;font-weight:700;line-height:1.2}.jtch{font-size:12px;color:var(--mut);font-weight:600;margin-top:1px}
.jnowb{display:inline-flex;align-items:center;gap:5px;font-size:11px;font-weight:800;color:#fff;background:#16a34a;padding:2px 8px 2px 7px;border-radius:999px;margin-left:7px;vertical-align:middle}
.jnowb i{width:7px;height:7px;border-radius:50%;background:#fff;animation:jnbz 1.3s infinite}@keyframes jnbz{50%{opacity:.35}}
.jclk{text-align:right;flex:none;font-size:13px;font-weight:700;font-variant-numeric:tabular-nums}.jclk small{display:block;font-size:11px;color:var(--mut);font-weight:600}
.jles.lunch{justify-content:center;color:#d97706;font-weight:700;font-size:12.5px;border-bottom:1px dashed var(--ln)}.jles.lunch.now{background:color-mix(in srgb,#f59f00 12%,var(--card))}
.jweekwrap{display:flex;flex-direction:column;gap:12px}
.jdtabs{display:flex;gap:6px;overflow-x:auto;scrollbar-width:none;padding-bottom:2px}.jdtabs::-webkit-scrollbar{display:none}
.jdtabs button{flex:none;border:1px solid var(--ln);background:var(--card);color:var(--ink);font:inherit;font-weight:700;font-size:13.5px;padding:9px 14px;border-radius:12px;cursor:pointer}
.jdtabs button.on{background:var(--b1,#1a5cff);border-color:var(--b1,#1a5cff);color:#fff}.jdtabs button em{font-style:normal;font-size:10.5px;margin-left:5px;opacity:.85}
.jrb{font-size:13px;color:var(--mut)}
.lsum{display:flex;flex-wrap:wrap;gap:8px;align-items:center;margin-bottom:14px}.lsum span{padding:7px 12px;border-radius:999px;background:var(--card);border:1px solid var(--ln);font-size:13.5px}
.lsum .g{background:color-mix(in srgb,#16a34a 12%,var(--card));border-color:#16a34a}.lsum .y{background:color-mix(in srgb,#f59e0b 12%,var(--card));border-color:#f59e0b}
.lsum .t{margin-left:auto;color:var(--mut);border:0;background:none;padding:0;font-size:12.5px}
.lg{margin:16px 0 8px;font-size:13px;text-transform:uppercase;letter-spacing:.06em;color:var(--mut)}
.lgrid{display:grid;grid-template-columns:repeat(auto-fill,minmax(250px,1fr));gap:12px}
.lcard{background:var(--card);border:1px solid var(--ln);border-radius:16px;padding:14px;box-shadow:var(--sh);border-left:5px solid var(--ln);min-width:0}
.lcard .lh{display:flex;align-items:center;justify-content:space-between;gap:8px;margin-bottom:8px}.lcard .lh b{font-size:16.5px}
.lcard .lh span{font-size:11.5px;font-weight:800;padding:3px 9px;border-radius:999px;background:var(--zb);color:var(--mut);white-space:nowrap}
.lcard .lsub{display:flex;align-items:center;gap:8px;font-size:15px}.lcard .lmt{color:var(--mut);font-size:12.5px;margin-top:4px}.lcard .jbar{margin-top:8px}
.lcard.now{border-left-color:#16a34a;background:linear-gradient(160deg,color-mix(in srgb,#16a34a 9%,var(--card)),var(--card))}.lcard.now .lh span{background:#16a34a;color:#fff}
.lcard.break{border-left-color:#f59e0b}.lcard.break .lh span{background:#f59e0b;color:#fff}.lcard.lunch{border-left-color:#fb923c}.lcard.lunch .lh span{background:#fb923c;color:#fff}
.lcard.done,.lcard.none,.lcard.off{opacity:.7}
.lvbar{display:flex;flex-wrap:wrap;align-items:center;gap:8px;margin-bottom:14px}
.lvbar input[type=date]{font:inherit;font-weight:700;padding:9px 12px;border-radius:12px;border:1px solid var(--ln);background:var(--card);color:var(--ink)}
.lvbar .lvt{margin-left:6px;font-size:16px}.lvm{margin-left:auto;display:inline-flex;gap:6px}
.lvt2{min-width:1180px}.lvt2 td{vertical-align:top;font-size:12.5px;min-width:112px;text-align:left}.lvt2 td b{display:block;font-size:12.5px}.lvt2 td small{display:block;color:var(--mut);font-size:11px}
.lvt2 td i{display:block;font-style:normal;color:var(--mut);font-size:11px}.lvt2 .lvc{white-space:nowrap;position:sticky;left:0;background:var(--card);z-index:1}.lvt2 .lvc small{display:block;font-weight:500;color:var(--mut);font-size:11px}
.lvt2 td.lvnow{background:color-mix(in srgb,#16a34a 16%,var(--card));outline:2px solid #16a34a;outline-offset:-2px}.lvt2 th small{display:block;font-weight:500;color:var(--mut);font-size:10.5px}
.jdm{display:grid;grid-template-columns:repeat(auto-fill,minmax(150px,1fr));gap:10px}
.jdm>div{border:1px solid var(--ln);border-radius:14px;padding:10px 11px;background:var(--zb);min-width:0}
.jdm b{display:block;font-size:13.5px}.jdm small{display:block;color:var(--mut);font-size:11.5px;margin:1px 0 6px}
.jdm .s{display:flex;align-items:center;gap:6px;font-weight:700;font-size:13px;line-height:1.25}.jdm .s span{font-size:17px;flex:none}
.jdm i{display:block;font-style:normal;color:var(--mut);font-size:11.5px;margin-top:5px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.jdm .now{border-color:#16a34a;background:color-mix(in srgb,#16a34a 10%,var(--card))}.jdm .lunch{border-color:#f59f00;background:color-mix(in srgb,#f59f00 10%,var(--card))}
.jdm .done,.jdm .off,.jdm .none{opacity:.6}
@media (max-width:560px){.lgrid{grid-template-columns:1fr}.lvm{margin-left:0}.jdm{grid-template-columns:1fr 1fr}}`;document.head.append(st);

// ===== Ota-ona va o'qituvchi: jonli karta, bugungi va haftalik jadval =====
function liveCard(list,n){const s=stateOf(list,n.min,n.dw);if(!list)return '';
 const nxt=x=>x?`<div class="jnx">Keyingi: <b>${esc(x.subject)}</b> · ${x.start}</div>`:'';
 if(s.k=='now'){const l=s.l;return `<div class="jlive"><div class="jlh"><span class="jpz"></span>Hozir · ${l.p}-dars ketyapti</div>
  <div class="jlb"><div class="jli">${subIcon(l.subject)}</div><div class="jlm"><div class="jls">${esc(l.subject)}</div><div class="jlt2">${l.teacher?esc(l.teacher)+' · ':''}${l.start}–${l.end}</div></div>
  <div class="jlr"><div class="jlc">${l.end}</div><div class="jln">${left(s.left)} qoldi</div></div></div><div class="jbar"><i style="width:${Math.max(3,s.pct)}%"></i></div>${nxt(s.next)}</div>`}
 if(s.k=='lunch')return `<div class="jlive meal"><div class="jlh"><span class="jpz"></span>Hozir · ${esc(s.l.name||'Tanaffus')}</div><div class="jlb"><div class="jli">${mealIc(s.l)}</div><div class="jlm"><div class="jls">${esc(s.l.name||'Tanaffus')}</div><div class="jlt2">${s.l.start}–${s.l.end}</div></div><div class="jlr"><div class="jlc">${s.l.end}</div><div class="jln">${left(s.left)} qoldi</div></div></div>${nxt(s.next)}</div>`;
 if(s.k=='break'||s.k=='before'){const l=s.l;if(!l)return '';return `<div class="jlive soon"><div class="jlh"><span class="jpz g"></span>${s.k=='before'?'Darslar hali boshlanmagan':'Tanaffus'} · keyingi dars</div>
  <div class="jlb"><div class="jli">${subIcon(l.subject)}</div><div class="jlm"><div class="jls">${esc(l.subject)}</div><div class="jlt2">${l.p}-dars · ${l.teacher?esc(l.teacher)+' · ':''}${l.start}–${l.end}</div></div><div class="jlr"><div class="jlc">${l.start}</div><div class="jln">${left(s.left)} qoldi</div></div></div></div>`}
 if(s.k=='done')return `<div class="jlive soon"><div class="jlh"><span class="jpz g"></span>Bugungi darslar tugadi</div><div class="jlt2" style="margin-top:6px">Oxirgi dars ${s.l.end} da tugadi.</div></div>`;
 return ''}
function dayHtml(list,live,n){if(!list||!list.length)return '<div class="jsched"><p class="mut" style="margin:12px 0">Bu kuni dars yo\'q.</p></div>';
 return `<div class="jsched">${list.map(l=>{const a=toMin(l.start),b=toMin(l.end),stt=!live?'':n.min>=b?'done':n.min>=a?'now':'';
  if(l.lunch)return `<div class="jles lunch ${stt}">${mealIc(l)} ${esc(l.name||'Tanaffus')} · ${l.start}–${l.end}</div>`;
  return `<div class="jles ${stt}"><div class="jnum">${l.p}</div><div class="jinfo"><div class="jsub">${subIcon(l.subject)} ${esc(l.subject)}${stt=='now'?' <span class="jnowb"><i></i>hozir</span>':''}</div>${l.teacher?`<div class="jtch">${esc(l.teacher)}</div>`:''}</div><div class="jclk">${l.start}<small>${l.end}</small></div></div>`}).join('')}</div>`}
function jadCards(c){const C=schedOf(c);if(!C)return '';const n=nowJ(),list=dayList(C,n.dw);
 if(!list||!list.length)return `<div class="jwrap" data-jc="${c.id}"><div class="jsh"><b>${ic('cal')}Dars jadvali</b><button class="jweek" data-pv="jadval">Hafta ›</button></div><div class="jsched"><p class="mut" style="margin:12px 0">Bugun (${DOWN[n.dw]}) dars yo'q — dam olish kuni.</p></div></div>`;
 return `<div class="jwrap" data-jc="${c.id}">${liveCard(list,n)}<div class="jsh"><b>${ic('cal')}Bugungi jadval · ${DOWN[n.dw]}</b><button class="jweek" data-pv="jadval">Hafta ›</button></div>${dayHtml(list,true,n)}</div>`}
function jadWeek(c){const C=schedOf(c);if(!C)return '<div class="card"><p class="mut">Bu sinf uchun dars jadvali kiritilmagan.</p></div>';
 const n=nowJ(),sel=S.jwd||(n.dw<=5?n.dw:1),list=dayList(C,sel);
 return `<div class="jweekwrap" data-jw="${c.id}"><div class="card"><b>${esc(clsLbl(c))}</b> · haftalik dars jadvali${C.rahbar?`<div class="jrb">Sinf rahbari: ${esc(C.rahbar)}</div>`:''}</div>
  <div class="jdtabs">${[1,2,3,4,5].filter(d=>(C.days[String(d)]||[]).length).map(d=>`<button data-jwd="${d}" class="${d==sel?'on':''}">${DOWN[d]}${d==n.dw?'<em>bugun</em>':''}</button>`).join('')}</div>
  ${sel==n.dw?liveCard(list,n):''}${dayHtml(list,sel==n.dw,n)}</div>`}
document.addEventListener('click',e=>{const b=e.target.closest('[data-jwd]');if(!b)return;S.jwd=+b.dataset.jwd;const w=document.querySelector('[data-jw]');if(w){const c=CL.find(x=>x.id==+w.dataset.jw);if(c)w.outerHTML=jadWeek(c)}});

// Ota-ona bosh sahifasi va «Dars jadvali» bo'limi
if(typeof PSEC=='object')PSEC.jadval=['cal','#0c8599','Dars jadvali'];
const _ph=pHome;pHome=function(X,P,hp,ck){let h=_ph.apply(this,arguments);try{const c=X&&X.c;if(!c||!schedOf(c))return h;
  const j=jadCards(c),at=ck&&h.indexOf(ck)>=0?h.indexOf(ck):h.indexOf('<div class="psec">Xizmatlar');h=at>=0?h.slice(0,at)+j+h.slice(at):h+j;
  const n=nowJ(),s=stateOf(dayList(schedOf(c),n.dw),n.min,n.dw);
  h=h.replace('<div class="ptiles">',`<div class="ptiles"><button class="ptile" data-pv="jadval" style="--c:#0c8599"><span class="pti">${ic('cal')}</span><b>Dars jadvali</b><small>${s.k=='now'?'🟢 Hozir: '+esc(s.l.subject):'Haftalik jadval'}</small></button>`)}catch(e){}return h};
const _ps=pSection;pSection=function(k,X){if(k=='jadval'){const[i,c,t]=PSEC.jadval;return `<div class="psh" style="--c:${c}"><button class="tab pback">← Orqaga</button><span class="pti">${ic(i)}</span><b>${t}</b></div>${X&&X.c?jadWeek(X.c):'<div class="card"><p class="mut">Hozircha ma\'lumot yo\'q.</p></div>'}`}return _ps.apply(this,arguments)};

// ===== Admin: «Jonli darslar» bo'limi =====
const mainCl=()=>CL.filter(c=>mainCls(c)&&schedOf(c)).sort(clsCmp);
const lvDate=()=>S.lvd||nowJ().d,lvLive=()=>lvDate()==nowJ().d&&S.lvm!='tbl';
function lvShift(d,k){const x=new Date(d+'T12:00:00Z');x.setUTCDate(x.getUTCDate()+k);return x.toISOString().slice(0,10)}
function liveBar(){const d=lvDate(),dt=new Date(d+'T12:00:00Z'),isT=d==nowJ().d;
 return `<div class="lvbar"><button class="tab" data-lvn="-1" aria-label="Oldingi kun">‹</button><input type="date" id="lvd" value="${d}"><button class="tab" data-lvn="1" aria-label="Keyingi kun">›</button><button class="tab ${isT?'on':''}" data-lvn="0">Bugun</button><b class="lvt">${dt.getUTCDate()}-${MON[dt.getUTCMonth()]}, ${DOWN[dwOf(d)]}</b>${isT?`<span class="lvm"><button class="tab ${lvLive()?'on':''}" data-lvm="live">🟢 Jonli</button><button class="tab ${lvLive()?'':'on'}" data-lvm="tbl">📅 Kun jadvali</button></span>`:''}</div>`}
function liveGrid(){const n=nowJ(),R=mainCl().map(c=>({c,s:stateOf(dayList(schedOf(c),n.dw),n.min,n.dw)}));if(!R.length)return '<div class="card"><p class="mut">Dars jadvali topilmadi.</p></div>';
 const cnt=k=>R.filter(r=>r.s.k==k).length;
 const card=r=>{const s=r.s,l=s.l||{};let b='';
  if(s.k=='now')b=`<div class="lsub">${subIcon(l.subject)}<b>${esc(l.subject)}</b></div><div class="lmt">${l.p}-dars · ${l.start}–${l.end}${l.teacher?' · '+esc(l.teacher):''}</div><div class="jbar"><i style="width:${Math.max(3,s.pct)}%"></i></div><div class="lmt">${left(s.left)} qoldi${s.next?` · keyingi: ${esc(s.next.subject)}`:''}</div>`;
  else if(s.k=='lunch')b=`<div class="lsub">${mealIc(l)} <b>${esc(l.name||'Tanaffus')}</b></div><div class="lmt">${l.start}–${l.end} · ${left(s.left)} qoldi</div>`;
  else if(s.k=='break')b=`<div class="lsub">☕ <b>Tanaffus</b></div><div class="lmt">Keyingi: ${l.subject?esc(l.subject)+' ('+l.start+', '+left(s.left)+'dan keyin)':'—'}</div>`;
  else if(s.k=='before')b=`<div class="lsub">⏳ <b>Darslar boshlanmagan</b></div><div class="lmt">1-dars ${l.start} da: ${esc(l.subject)}</div>`;
  else if(s.k=='done')b=`<div class="lsub">✅ <b>Darslar tugagan</b></div><div class="lmt">Oxirgi dars ${l.end} da tugadi</div>`;
  else b=`<div class="lsub">🏖 <b>${s.k=='off'?'Dam olish kuni':"Bugun dars yo'q"}</b></div>`;
  return `<div class="lcard ${s.k}"><div class="lh"><b>${esc(clsLbl(r.c))}</b><span>${LBL[s.k]}</span></div>${b}</div>`};
 const pr=R.filter(r=>gradeOf(r.c)<=4),hi=R.filter(r=>gradeOf(r.c)>4);
 return `<div class="lsum"><span class="g">🟢 Darsda: <b>${cnt('now')}</b></span><span class="y">☕ Tanaffus: <b>${cnt('break')+cnt('lunch')}</b></span><span>⏳ Boshlanmagan: <b>${cnt('before')}</b></span>${cnt('off')==R.length?`<span>🏖 Bugun dam olish kuni — dars yo'q</span>`:`<span>✅ Tugagan: <b>${cnt('done')+cnt('none')}</b></span>`}<span class="t">${n.hm} · jonli yangilanadi</span></div>
 ${pr.length?`<h4 class="lg">Boshlang'ich sinflar (1–4)</h4><div class="lgrid">${pr.map(card).join('')}</div>`:''}${hi.length?`<h4 class="lg">Yuqori sinflar (5–9)</h4><div class="lgrid">${hi.map(card).join('')}</div>`:''}`}
function liveTbl(){const d=lvDate(),dw=dwOf(d);if(dw>5)return `<div class="card"><p class="mut">${DOWN[dw]} — dam olish kuni, dars yo'q.</p></div>`;
 const Ms=mainCl();if(!Ms.length)return '<div class="card"><p class="mut">Dars jadvali topilmadi.</p></div>';
 const n=nowJ(),now=d==n.d?n.min:-1,P=[...new Set(Ms.flatMap(c=>dayList(schedOf(c),dw).filter(l=>!l.lunch).map(l=>l.p)))].sort((a,b)=>a-b);
 const tm={};Ms.forEach(c=>dayList(schedOf(c),dw).forEach(l=>{if(!l.lunch&&!tm[l.p])tm[l.p]=l.start+'–'+l.end}));
 const rows=Ms.map(c=>{const L=dayList(schedOf(c),dw),lu=L.find(l=>l.lunch&&/tushlik/i.test(l.name||'')),les=L.filter(l=>!l.lunch);
  return `<tr><th class="l lvc">${esc(clsLbl(c))}${lu?`<small>🍽 ${lu.start}–${lu.end}</small>`:''}</th>${P.map(p=>{const l=les.find(x=>x.p==p);return l?`<td class="${now>=toMin(l.start)&&now<toMin(l.end)?'lvnow':''}"><b>${esc(l.subject)}</b>${l.teacher?`<i>${esc(l.teacher)}</i>`:''}</td>`:'<td class="mut">—</td>'}).join('')}</tr>`}).join('');
 return `<div class="card"><div class="wrap"><table class="lvt2"><tr><th class="l lvc">Sinf</th>${P.map(p=>`<th>${p}-dars<small>${tm[p]||''}</small></th>`).join('')}</tr>${rows}</table></div></div>`}
const liveBody=()=>lvLive()?liveGrid():liveTbl();
async function liveView(){await loadJ();return `<div id="jdBox">${liveBar()}<div id="jdBody">${liveBody()}</div>${JAD&&JAD.updated?`<p class="mut" style="font-size:12px;margin-top:10px">Jadval: ${esc(JAD.manba||'')} · yangilangan ${esc(JAD.updated)}</p>`:''}</div>`}
function livePaint(){const b=$('jdBox');if(!b)return;b.querySelector('.lvbar').outerHTML=liveBar();$('jdBody').innerHTML=liveBody()}
document.addEventListener('click',e=>{const nb=e.target.closest('[data-lvn]'),mb=e.target.closest('[data-lvm]');if(!nb&&!mb)return;
 if(nb){const v=+nb.dataset.lvn;S.lvd=v?lvShift(lvDate(),v):nowJ().d;if(S.lvd!=nowJ().d)S.lvm='tbl';else if(!v)S.lvm='live'}else S.lvm=mb.dataset.lvm;livePaint()});
document.addEventListener('change',e=>{if(e.target.id!='lvd'||!e.target.value)return;S.lvd=e.target.value;if(S.lvd!=nowJ().d)S.lvm='tbl';livePaint()});
const _ax=window.ADMX;window.ADMX=()=>[[1,'live','Jonli darslar',"Har bir sinfda hozir qaysi dars ketyapti — dars jadvali bo'yicha",'run','#16a34a',liveView]].concat(_ax?_ax():[]);
// Bosh sahifa uchun ixcham blok (yurt/panel.js chaqiradi)
window.jonliMini=function(){const Ms=mainCl();if(!Ms.length)return '';const n=nowJ(),R=Ms.map(c=>({c,s:stateOf(dayList(schedOf(c),n.dw),n.min,n.dw)})),now=R.filter(r=>r.s.k=='now').length;
 const t=r=>{const s=r.s,l=s.l||{};const body=s.k=='now'?`<div class="s"><span>${subIcon(l.subject)}</span>${esc(l.subject)}</div><i>${l.p}-dars · ${left(s.left)} qoldi${l.teacher?' · '+esc(l.teacher):''}</i>`
  :s.k=='lunch'?`<div class="s"><span>${mealIc(l)}</span>${esc(l.name||'Tanaffus')}</div><i>${l.start}–${l.end}</i>`:s.k=='break'?`<div class="s"><span>☕</span>Tanaffus</div><i>Keyingi: ${esc(l.subject||'—')} ${l.start||''}</i>`
  :s.k=='before'?`<div class="s"><span>⏳</span>${l.start} da boshlanadi</div><i>${esc(l.subject||'')}</i>`:`<div class="s"><span>${s.k=='done'?'✅':'🏖'}</span>${s.k=='done'?'Tugagan':s.k=='off'?'Dam olish':"Dars yo'q"}</div>`;
  return `<div class="${s.k}"><b>${esc(clsLbl(r.c))}</b><small>${LBL[s.k]}</small>${body}</div>`};
 return `<section class="yp-c" id="jdMini" style="margin-bottom:18px"><div class="yp-h">${ic('run')}<b>Jonli darslar</b><span class="mut">${n.hm} · ${DOWN[n.dw]} · hozir darsda: ${now} ta sinf</span><button class="yp-lk" data-as="live">Batafsil ${ic('arr')}</button></div><div class="jdm">${R.map(t).join('')}</div></section>`};

// ===== O'qituvchi: sinf oynasida shu sinfning hozirgi darsi =====
function teacherCard(){if(!ME||ME.role!='teacher'||ME._bux||S.as)return;const v=$('view'),c=CL.find(x=>x.id==S.cls);if(!v||!c||!mainCls(c)||!schedOf(c)||v.querySelector('.jt-live'))return;
 const n=nowJ(),h=liveCard(dayList(schedOf(c),n.dw),n);if(!h)return;const card=v.querySelector('.card');if(card)card.insertAdjacentHTML('afterend',`<div class="jt-live" style="margin-bottom:14px">${h}</div>`)}
const _r=render;render=async function(){await loadJ();const p=_r.apply(this,arguments);Promise.resolve(p).then(()=>{try{teacherCard()}catch(e){}});return p};

// ===== Jonli yangilash =====
function tick(){if(!ME||!JAD)return;try{
 if(S.as=='live'&&$('jdBody')&&lvLive())$('jdBody').innerHTML=liveGrid();
 const mi=$('jdMini');if(mi){const h=window.jonliMini();if(h)mi.outerHTML=h}
 const w=document.querySelector('.jwrap[data-jc]');if(w){const c=CL.find(x=>x.id==+w.dataset.jc);if(c)w.outerHTML=jadCards(c)}
 const ww=document.querySelector('[data-jw]');if(ww){const c=CL.find(x=>x.id==+ww.dataset.jw);if(c)ww.outerHTML=jadWeek(c)}
 const tl=document.querySelector('.jt-live');if(tl){const c=CL.find(x=>x.id==S.cls),n=nowJ();if(c&&schedOf(c))tl.innerHTML=liveCard(dayList(schedOf(c),n.dw),n)}}catch(e){}}
// daqiqa almashishi bilan (5 soniya ichida) yangilanadi; ilova qayta ochilganda — darhol
let lastHm='';setInterval(()=>{const hm=nowJ().hm;if(hm!=lastHm){lastHm=hm;tick()}},5000);
document.addEventListener('visibilitychange',()=>{if(!document.hidden){lastHm=nowJ().hm;tick()}});
})();
