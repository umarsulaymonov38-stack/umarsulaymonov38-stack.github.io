// ===== Platformani vaqtincha to'xtatish =====
// Bosh admin BITTA TUGMA bilan o'qituvchilar va/yoki ota-onalar profilini to'xtatadi va BITTA TUGMA bilan qayta
// ishga tushiradi. To'xtatilgan foydalanuvchida «Platforma vaqtincha to'xtatilgan» oynasi chiqadi; admin qayta
// yoqqach, oyna daqiqa ichida o'zi yopiladi. Server ham ularning so'rovlarini rad etadi.
// Bazada: yurt/sql/27-platformani-toxtatish.sql (pause_status, pause_set). U ishga tushmagan bo'lsa — modul jim turadi.
(()=>{
Object.assign(IC,{pause:IC.pause||'<rect x="6" y="4" width="4" height="16" rx="1"/><rect x="14" y="4" width="4" height="16" rx="1"/>',
 play:IC.play||'<path d="M7 4v16l13-8Z"/>'});
const st=document.createElement('style');st.textContent=`
#ykpz{position:fixed;inset:0;z-index:9999;display:grid;place-items:center;padding:20px;background:var(--bg,#f4f6fb);overflow:auto}
#ykpz .pz{max-width:440px;width:100%;text-align:center;background:var(--card,#fff);border:1px solid var(--ln,#e3e7f0);border-radius:22px;padding:28px 22px;box-shadow:var(--sh)}
#ykpz .pz img{width:72px;height:72px;object-fit:contain;border-radius:16px}
#ykpz .pzi{width:64px;height:64px;margin:14px auto 6px;border-radius:50%;display:grid;place-items:center;background:#fff4e6;color:#e8590c}
#ykpz .pzi .i{width:30px;height:30px}
#ykpz h2{margin:8px 0 6px;font-size:21px;color:var(--ink,#16213d)}
#ykpz .pzm{margin:12px 0 4px;padding:12px 14px;border-radius:14px;background:var(--zb,#f8f9fc);border:1px solid var(--ln,#e3e7f0);white-space:pre-wrap;text-align:left;color:var(--ink,#16213d)}
#ykpz .pzb{display:flex;gap:8px;justify-content:center;flex-wrap:wrap;margin-top:18px}
.pzban{display:flex;align-items:center;gap:12px;flex-wrap:wrap;margin:0 0 12px;padding:12px 16px;border-radius:16px;background:#fff4e6;border:1px solid #ffc078;color:#7c2d12}
.pzban b{flex:1;min-width:200px}.pzban .i{width:18px;height:18px;vertical-align:-3px;margin-right:6px}
.pzgo{border:0;border-radius:12px;padding:12px 20px;font:inherit;font-weight:800;cursor:pointer;color:#fff;display:inline-flex;align-items:center;gap:8px}
.pzgo .i{width:18px;height:18px}.pzgo.stop{background:linear-gradient(180deg,#f03e3e,#c92a2a)}.pzgo.run{background:linear-gradient(180deg,#40c057,#2b8a3e)}
.pzgo.big{width:100%;justify-content:center;padding:16px;font-size:17px}.pzgo:disabled{opacity:.6;cursor:wait}
.pzst{display:flex;align-items:center;gap:14px;padding:16px;border-radius:16px;margin-bottom:14px}
.pzst.on{background:#ebfbee;border:1px solid #8ce99a}.pzst.off{background:#fff4e6;border:1px solid #ffc078}
.pzst .d{width:14px;height:14px;border-radius:50%;flex:none}.pzst.on .d{background:#2f9e44;box-shadow:0 0 0 5px #d3f9d8}.pzst.off .d{background:#e8590c;box-shadow:0 0 0 5px #ffe8cc}
.pzst b{font-size:17px}.pzch{display:flex;gap:10px;flex-wrap:wrap;margin:6px 0 12px}
.pzch label{flex:1;min-width:150px;display:flex;align-items:center;gap:10px;padding:12px 14px;border:1px solid var(--ln);border-radius:14px;cursor:pointer;font-weight:600}
.pzch input{width:20px;height:20px;accent-color:#e8590c}
.pzf{display:block;margin:10px 0}.pzf>span{display:block;font-weight:600;margin-bottom:6px}
.pzf textarea,.pzf select{width:100%;box-sizing:border-box;font:inherit;padding:10px 12px;border:1px solid var(--ln);border-radius:12px;background:var(--card);color:var(--ink)}
@media (prefers-color-scheme:dark){#ykpz .pzi,.pzban,.pzst.off{background:#3b2410;color:#ffd8a8;border-color:#7c4a1e}.pzst.on{background:#12321c;border-color:#2b8a3e}}`;
document.head.append(st);

let PS=null,LOCK=null,BUSY=false;
const act=s=>!!s&&(s.teachers||s.parents);
async function get(){try{const{data,error}=await sb.rpc('pause_status');if(error)return null;PS=data||null;return PS}catch(e){return null}}
const OY=['yanvar','fevral','mart','aprel','may','iyun','iyul','avgust','sentabr','oktabr','noyabr','dekabr'];
const when=t=>{if(!t)return'';const d=new Date(t),n=new Date(),hm=d.toLocaleTimeString('uz-UZ',{hour:'2-digit',minute:'2-digit',hour12:false});
 const same=(a,b)=>a.toDateString()==b.toDateString(),tm=new Date(n.getTime()+864e5);
 return same(d,n)?`bugun ${hm}`:same(d,tm)?`ertaga ${hm}`:`${d.getDate()}-${OY[d.getMonth()]}, ${hm}`};
const who=s=>s.teachers&&s.parents?"O'qituvchilar va ota-onalar":s.teachers?"O'qituvchilar":'Ota-onalar';

// ---------- To'xtatilgan foydalanuvchi oynasi ----------
function lock(s,uid){LOCK=uid||LOCK;let el=document.getElementById('ykpz');if(!el){el=document.createElement('div');el.id='ykpz';document.body.append(el)}
 el.innerHTML=`<div class="pz" role="alertdialog" aria-labelledby="pzt"><img src="img/logo.png" alt="" onerror="this.remove()">
  <div class="pzi">${ic('pause')}</div><h2 id="pzt">Platforma vaqtincha to'xtatilgan</h2>
  <p class="mut" style="margin:0">${esc(M.nomi||M.qisqa||'Maktab')} ma'muriyati platformani vaqtincha to'xtatdi. Barcha ma'lumotlaringiz saqlanadi.</p>
  ${s.msg?`<div class="pzm">${esc(s.msg)}</div>`:''}
  <p class="mut" style="margin:12px 0 0">${s.until?`Platforma <b>${when(s.until)}</b> da o'zi qayta ochiladi.`:"Qayta ishga tushirilgach, bu oyna o'zi yopiladi."}</p>
  <div class="pzb"><button class="tab" data-pz="chk">${ic('clock')} Qayta tekshirish</button><button class="tab" data-pz="out">${ic('logout')} Chiqish</button></div></div>`}
function unlock(){const el=document.getElementById('ykpz');if(el)el.remove();LOCK=null}

// Kirishda: avval holat tekshiriladi — to'xtatilgan bo'lsa, profil umuman yuklanmaydi
const _lm=loadMe;loadMe=async function(uid){const s=await get();
 if(s&&s.me){ME=null;lock(s,uid);return}
 unlock();const r=await _lm.apply(this,arguments);if(ME&&ME.role=='admin')setTimeout(ban,0);return r};
const _so=signOut;signOut=async function(){unlock();PS=null;return _so.apply(this,arguments)};

// Ilova ochiq turganda: har daqiqada va ilovaga qaytilganda tekshiriladi
async function tick(){if(document.hidden||BUSY)return;
 if(LOCK){const s=await get();if(s&&!s.me){const u=LOCK;unlock();flash("✅ Platforma qayta ishga tushdi");await loadMe(u)}else if(s)lock(s);return}
 if(ME&&(ME.role=='teacher'||ME.role=='parent')){const s=await get();if(s&&s.me)lock(s,ME.id)}}
setInterval(tick,60000);document.addEventListener('visibilitychange',()=>{if(!document.hidden)tick()});

// ---------- Bosh admin: bo'lim va ogohlantirish chizig'i ----------
const MAINA=()=>!!ME&&ME.role=='admin'&&!ME._obs&&!ME._bux&&!ME._a2;
function banHtml(){return`<div class="pzban" id="pzban">${ic('pause')}<b>${who(PS)} profili to'xtatilgan${PS.until?` · ${when(PS.until)} gacha`:''}</b>
 <button class="pzgo run" data-pz="run">${ic('play')}Qayta ishga tushirish</button></div>`}
function ban(){const v=$('view');if(!v||!MAINA())return;const b=document.getElementById('pzban');
 if(!act(PS)||S.as=='toxtat'){if(b)b.remove();return}if(!b)v.insertAdjacentHTML('afterbegin',banHtml())}
const _r=render;render=function(){const p=_r.apply(this,arguments);Promise.resolve(p).then(()=>{if(MAINA())ban()}).catch(()=>{});return p};

const UNTIL=[['','Qo\'lda qayta yoqilguncha'],['1','1 soatga'],['3','3 soatga'],['m8','Ertaga 08:00 gacha'],['d8','Dushanba 08:00 gacha']];
function untilOf(k){const d=new Date();if(k=='1'||k=='3')return new Date(d.getTime()+(+k)*36e5);
 if(k=='m8'||k=='d8'){const t=new Date(d);t.setHours(8,0,0,0);t.setDate(t.getDate()+(k=='m8'?1:((8-t.getDay())%7||7)));return t}return null}
const DMSG="Platformada texnik ishlar olib borilmoqda. Tez orada qayta ishga tushadi.";

async function pzView(){const s=await get();
 if(!s)return`<div class="card"><b>${ic('pause')}Platformani to'xtatish</b><p class="mut">Bu imkoniyat uchun bazaga <b>27-platformani-toxtatish.sql</b> yangilanishini yuklash kerak (yurt/sql sahifasi).</p></div>`;
 if(act(s))return`<div class="card"><div class="pzst off"><i class="d"></i><div><b>${who(s)} profili to'xtatilgan</b>
  <div class="mut">${s.at?`${when(s.at)} dan`:''}${s.by?` · ${esc(s.by)}`:''}${s.until?` · <b>${when(s.until)}</b> da o'zi qayta yoqiladi`:' · qo\'lda qayta yoqilguncha'}</div></div></div>
  ${s.msg?`<p class="mut" style="margin:0 0 4px">Ularga ko'rsatilayotgan xabar:</p><div class="pzm" style="margin:0 0 14px;padding:12px 14px;border-radius:14px;background:var(--zb);border:1px solid var(--ln);white-space:pre-wrap">${esc(s.msg)}</div>`:''}
  <button class="pzgo run big" data-pz="run">${ic('play')}Qayta ishga tushirish</button>
  <p class="mut" style="margin:10px 0 0">Bosilgach, o'qituvchi va ota-onalarda platforma bir daqiqa ichida o'zi ochiladi. Hech qanday ma'lumot o'chmagan.</p></div>`;
 return`<div class="card"><div class="pzst on"><i class="d"></i><div><b>Platforma ishlayapti</b><div class="mut">O'qituvchilar va ota-onalar odatdagidek foydalanmoqda</div></div></div>
  <b>Kimlar uchun to'xtatiladi</b><div class="pzch"><label><input type="checkbox" id="pzt" checked>${ic('users')} O'qituvchilar</label><label><input type="checkbox" id="pzp" checked>${ic('user')} Ota-onalar</label></div>
  <label class="pzf"><span>Ularga ko'rsatiladigan xabar</span><textarea id="pzm" rows="3" maxlength="500">${esc(DMSG)}</textarea></label>
  <label class="pzf"><span>Qancha muddatga</span><select id="pzu">${UNTIL.map(([k,t])=>`<option value="${k}">${t}</option>`).join('')}</select></label>
  <button class="pzgo stop big" data-pz="stop" style="margin-top:8px">${ic('pause')}To'xtatish</button>
  <p class="mut" style="margin:10px 0 0">Bosh admin, yordamchi admin, buxgalter va kuzatuvchi ishlashda davom etadi. Hech qanday ma'lumot o'chmaydi — qayta ishga tushirilgach hammasi avvalgidek bo'ladi.</p></div>`}

async function setP(t,p,msg,until){BUSY=true;try{const{data,error}=await sb.rpc('pause_set',{p_teachers:t,p_parents:p,p_msg:msg,p_until:until?until.toISOString():null});
 if(error){flash(netMsg(error));return false}PS=data;return true}catch(e){flash(netMsg(e));return false}finally{BUSY=false}}
const rer=()=>{if(S.as)adminPage(++S.rt,true);else render()};

document.addEventListener('click',async e=>{const b=e.target.closest('[data-pz]');if(!b)return;const k=b.dataset.pz;
 if(k=='out'){await signOut();return}
 if(k=='chk'){b.disabled=true;await tick();b.disabled=false;if(LOCK)flash('Platforma hali to\'xtatilgan');return}
 if(!MAINA())return;
 if(k=='stop'){const t=$('pzt').checked,p=$('pzp').checked;if(!t&&!p){flash("Kamida bittasini tanlang: o'qituvchilar yoki ota-onalar");return}
  const u=untilOf($('pzu').value);if(!confirm(`${who({teachers:t,parents:p})} profili to'xtatilsinmi?${u?`\n\n${when(u)} da o'zi qayta yoqiladi.`:''}`))return;
  b.disabled=true;if(await setP(t,p,$('pzm').value,u))flash(`⏸ ${who(PS)} profili to'xtatildi`);b.disabled=false;rer();return}
 if(k=='run'){b.disabled=true;if(await setP(false,false,null,null))flash('▶️ Platforma qayta ishga tushdi');b.disabled=false;const x=document.getElementById('pzban');if(x)x.remove();rer()}});

const _ax=window.ADMX;window.ADMX=()=>(_ax?_ax():[]).concat(MAINA()?[[1,'toxtat',"Platformani to'xtatish","O'qituvchilar va ota-onalar profilini bitta tugma bilan vaqtincha to'xtatish va qayta ishga tushirish",'pause','#e03131',pzView]]:[]);
})();
