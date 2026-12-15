// ===== Matematika va Ingliz tili — kunlik baholash hisoboti (Yuksalish maktabidagidek) =====
// Bosh admin istalgan kun uchun ko'radi: qaysi ustoz, qaysi sinf/guruhda baholagan, qisman baholagan yoki baholamagan.
// Faqat shu kuni dars bo'lgan sinflar (O'qituvchilar bo'limidagi «Dars kunlari» bo'yicha). PDF yuklab olish mumkin.
// Har kuni soat 20:00 da (dushanba–shanba) bosh admin telefoniga qisqa hisobot bildirishnomasi keladi.
// Baza: yurt/sql/29-fan-hisobot.sql (fan_hisobot, yk_fan_push). U ishga tushmagan bo'lsa — bo'lim yo'l-yo'riq ko'rsatadi.
(()=>{
const st=document.createElement('style');st.textContent=`
.fh-kpi{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:10px;margin:12px 0 4px}
.fh-kpi div{padding:12px 14px;border-radius:14px;background:var(--zb);border:1px solid var(--ln)}.fh-kpi b{display:block;font:800 24px system-ui,sans-serif}.fh-kpi span{color:var(--mut);font-size:13px}
.fh-st{display:inline-block;padding:4px 10px;border-radius:999px;font-size:12.5px;font-weight:800;white-space:nowrap}
.fh-ok{background:#d9f2e3;color:#14803f}.fh-no{background:#fde8e6;color:#c4301f}.fh-part{background:#fff0c9;color:#9a6700}
.fh-push{display:flex;align-items:center;gap:10px;flex-wrap:wrap;margin-top:12px;padding:10px 14px;border-radius:14px;background:var(--zb);border:1px solid var(--ln)}
.fh-push span{flex:1;min-width:200px;color:var(--mut);font-size:13.5px}
@media (prefers-color-scheme:dark){.fh-ok{background:#12391f;color:#8ce99a}.fh-no{background:#4a1a16;color:#ffa8a8}.fh-part{background:#3d2e00;color:#ffd43b}}`;
document.head.append(st);

const MAINA=()=>!!ME&&ME.role=='admin'&&!ME._obs&&!ME._bux&&!ME._a2;
const FHC={'Baholagan':'fh-ok','Baholamagan':'fh-no','Qisman baholagan':'fh-part'};
const day0=()=>nowT().d,fdd=d=>{const[y,m,x]=String(d).split('-');return `${+x}-${MON[+m-1]} ${y}`};
const rer=()=>{if(S.as)adminPage(++S.rt,true);else render()};

async function pushLine(){if(typeof pushOK!='function'||!pushOK())return '';
 const sub=await pushSub().catch(()=>null),on=!!sub&&Notification.permission=='granted';
 if(on)return `<div class="fh-push">🔔<span>Har kuni soat <b>20:00</b> da shu hisobot telefoningizga bildirishnoma bo'lib keladi (dushanba–shanba).</span></div>`;
 if(Notification.permission=='denied')return `<div class="fh-push">🔕<span>Bildirishnomalar brauzerda taqiqlangan. 20:00 hisobotini olish uchun brauzer sozlamalarida ushbu sayt uchun ruxsat bering.</span></div>`;
 return `<div class="fh-push">🔔<span>Har kuni soat <b>20:00</b> da shu hisobot telefoningizga kelishi uchun bildirishnomani yoqing.</span><button class="btn" id="pushOn">Bildirishnomani yoqish</button></div>`}

async function fhrView(){S.fhd=S.fhd||day0();let D=null,err='';
 try{const r=await sb.rpc('fan_hisobot',{p_day:S.fhd});if(r.error)throw r.error;D=r.data||[]}
 catch(e){err=/fan_hisobot|PGRST202|schema cache/.test((e.message||'')+(e.code||''))?"Bu bo'limni yoqish uchun Supabase'da <b>29-fan-hisobot.sql</b> ni ishga tushiring (yurt/sql sahifasi).":esc(netMsg(e))}
 const hd=`<div class="card"><div class="top" style="flex-wrap:wrap;gap:8px"><b>${ic('edit')}Matematika va Ingliz tili — baholash hisoboti</b><input type="date" id="fhd" value="${S.fhd}" max="${day0()}" style="margin-left:auto"></div>`;
 if(!D)return hd+`<p class="mut">${err}</p></div>`;
 const ok=D.filter(x=>x.status=='Baholagan').length,bad=D.filter(x=>x.status=='Baholamagan').length,part=D.length-ok-bad;S.fhD=D;
 return hd+`<p class="mut" style="margin:6px 0">${fdd(S.fhd)} · faqat shu kuni dars bo'lgan sinf va guruhlar. Har kuni soat 20:00 da bosh adminga telefon bildirishnomasi ham yuboriladi.</p>
 <div class="fh-kpi"><div><b style="color:#14803f">${ok}</b><span>baholagan</span></div><div><b style="color:#c4301f">${bad}</b><span>baholamagan</span></div><div><b style="color:#9a6700">${part}</b><span>qisman</span></div></div>
 ${D.length?`<div class="wrap" style="margin-top:8px"><table style="min-width:0"><tr><th class="l">O'qituvchi</th><th class="l">Sinf</th><th>Fan</th><th>Baholangan</th><th>Holati</th></tr>${D.map(x=>`<tr><td class="l"><b>${esc(x.teacher||'—')}</b></td><td class="l">${esc(x.class_name)}</td><td>${esc(x.subject||'')}</td><td>${x.done} / ${x.n}</td><td><span class="fh-st ${FHC[x.status]||'fh-no'}">${x.status}</span></td></tr>`).join('')}</table></div>
 <div class="top" style="margin-top:10px"><button class="tab" id="fhpdf">${ic('printer')}PDF yuklash</button></div>`:`<p class="mut">Bu kun Matematika va Ingliz tili darsi bo'lgan sinf topilmadi (yakshanba, dam olish kuni yoki dars kunlari kiritilmagan).</p>`}
 ${await pushLine()}</div>`}

function fhrPdf(){const D=S.fhD||[];if(!D.length)return;
 printDoc('Matematika va Ingliz tili — baholash hisoboti, '+fdd(S.fhd),`<h2>${fdd(S.fhd)} — baholash hisoboti</h2><table><tr><th style="width:32px">№</th><th>O'qituvchi</th><th>Sinf</th><th>Fan</th><th>Baholangan</th><th>Holati</th></tr>${D.map((x,n)=>`<tr><td class="n">${n+1}</td><td>${esc(x.teacher||'—')}</td><td>${esc(x.class_name)}</td><td>${esc(x.subject||'')}</td><td>${x.done} / ${x.n}</td><td><b>${x.status}</b></td></tr>`).join('')}</table>
 <p><b>Baholagan: ${D.filter(x=>x.status=='Baholagan').length} · Qisman: ${D.filter(x=>x.status=='Qisman baholagan').length} · Baholamagan: ${D.filter(x=>x.status=='Baholamagan').length}</b></p>`)}

document.addEventListener('click',e=>{const t=e.target.closest('#fhpdf');if(t)fhrPdf()});
document.addEventListener('change',e=>{const t=e.target;if(t.id=='fhd'&&t.value){S.fhd=t.value;rer()}});

const _ax=window.ADMX;window.ADMX=()=>(_ax?_ax():[]).concat(MAINA()?[[1,'fhr',"Matematika va Ingliz tili hisoboti","Kim baholagan, kim baholamagan (har kuni 20:00 da adminga keladi)",'edit','#0ca678',fhrView]]:[]);
})();
