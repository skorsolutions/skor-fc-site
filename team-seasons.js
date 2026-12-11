(function(global){
 'use strict';
 const esc=v=>String(v??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
 const label=s=>s.is_current?'Current':s.archived?'Historical':'Upcoming';
 const jersey=p=>p.number==null?'TBD':'#'+p.number;
 function normalize(data,mode){
  if(!data||!Array.isArray(data.seasons))throw Error('Season data is unavailable.');
  const ids=new Set();for(const s of data.seasons){if(!s.id||ids.has(s.id)||!s.name||typeof s.is_current!=='boolean'||typeof s.archived!=='boolean')throw Error('Season data is incomplete.');ids.add(s.id);}
  if(data.seasons.filter(s=>s.is_current).length>1)throw Error('Only one season can be current.');
  if(mode==='captain'&&(!Array.isArray(data.players)||!Array.isArray(data.members)||!Array.isArray(data.matches)))throw Error('Season roster is incomplete.');
  return data;
 }
 function createController({client,getContext,mode,onState=()=>{},onChanged=()=>{}}){
  let data=null,owner=null,generation=0,busy=false,message='',receipt=null;
  const state=()=>({data,owner,busy,message}),emit=()=>onState(state());
  function clear(){generation++;owner=null;data=null;busy=false;message='';receipt=null;emit();}
  const valid=e=>{const c=getContext();return e===generation&&c.canUse&&c.userId===owner;};
  async function load(){const c=getContext();if(!c.canUse||!c.userId){clear();return false;}if(owner!==c.userId){clear();owner=c.userId;}if(busy)return false;const e=generation;message='Loading seasons…';emit();
   try{const r=await client.rpc(mode==='captain'?'get_captain_seasons':'get_my_team_seasons');if(!valid(e))return false;if(r.error)throw r.error;data=normalize(r.data,mode);message='';emit();onChanged(data);return true;}catch(error){if(valid(e)){if(error.code==='42501')data=null;message=error.message||'Could not load seasons.';emit();}return false;}
  }
  async function write(action,payload){if(mode!=='captain'||busy||!getContext().canWrite)throw Error('Captain edit access required.');const e=generation;
   const signature=JSON.stringify({action,payload});if(receipt?.signature!==signature)receipt={signature,id:global.crypto.randomUUID()};busy=true;message='Saving…';emit();
   try{const c=getContext(),s=await client.auth.getSession();if(!valid(e)||s.data?.session?.user?.id!==c.userId)throw Error('Captain session changed.');
    const r=await client.rpc('manage_team_season',{p_action:action,p_payload:{...payload,request_id:receipt.id}});if(!valid(e))return false;if(r.error)throw r.error;if(r.data?.ok!==true)throw Error('Season save was not verified. Retry unchanged.');receipt=null;busy=false;await load();if(valid(e)){message='Season saved. No fees or login changes were made.';emit();}return true;
   }catch(error){if(valid(e)){message=action==='create'&&error.code==='23505'?'That season tag is already in use. Reload the season list to find it, or choose another tag.':error.code==='40001'?'Season changed. Reload and review before saving.':error.message||'Save failed. Retry unchanged.';emit();}return false;}finally{if(valid(e)){busy=false;emit();}}
  }
  return {state,load,write,clear,contextChanged(){if(owner&&!valid(generation))clear();}};
 }
 function mountCaptain({client,getContext,onChanged=()=>{},doc=global.document}){
  const root=doc.getElementById('teamSeasons');let chosen=null,editing=false,newId=null;
  function render(state){if(!root)return;if(editing&&state.data){root.querySelectorAll('input,select,button').forEach(n=>{if(state.busy){if(n.dataset.seasonWasDisabled===undefined)n.dataset.seasonWasDisabled=String(n.disabled);n.disabled=true;}else if(n.dataset.seasonWasDisabled!==undefined){n.disabled=n.dataset.seasonWasDisabled==='true';delete n.dataset.seasonWasDisabled;}});const out=root.querySelector('[data-season-status]');if(out)out.textContent=state.message;return;}
   const d=state.data;if(!d){chosen=null;editing=false;newId=null;root.innerHTML=`<h2>Seasons & season rosters</h2><p role="status">${esc(state.message||'Sign in to manage seasons.')}</p><button data-season-reload>Reload seasons</button>`;return;}
   const s=d.seasons.find(x=>x.id===chosen)||d.seasons.find(x=>x.is_current)||d.seasons[0];chosen=s?.id;
   const members=new Set(d.members.filter(m=>m.season_id===chosen&&m.active).map(m=>m.player_id));
   root.innerHTML=`<div class="season-head"><div><h2>Seasons & season rosters</h2><p>Choose who plays each season. Profiles, login access and previous stats stay attached to the same player.</p></div><button data-season-reload>Reload</button></div><label>Season<select data-season-select>${d.seasons.map(x=>`<option value="${esc(x.id)}" ${x.id===chosen?'selected':''}>${esc(x.name)} · ${label(x)}</option>`).join('')}</select></label>${s?`<h3>${esc(s.name)} roster</h3><p>${members.size} selected · ${label(s)} · ${s.public_roster?'Public roster published':'Roster private until published'}</p><form data-season-settings><label>Season name<input name="name" required maxlength="100" value="${esc(s.name)}"></label><div class="season-grid"><label>Starts<input name="starts_on" type="date" value="${esc(s.starts_on||'')}"></label><label>Ends<input name="ends_on" type="date" value="${esc(s.ends_on||'')}"></label></div><label class="season-check"><input name="public_roster" type="checkbox" ${s.public_roster?'checked':''}> Publish this roster on the public site</label><button ${!getContext().canWrite?'disabled':''}>Save season details</button>${!s.is_current&&!s.archived?'<button type="button" data-season-activate>Make current season & publish roster</button>':''}</form><details ${s.archived?'':'open'}><summary>${s.archived?'Historical roster (frozen)':'Select season players'}</summary><p>New seasons start empty. Select players individually. Removing a season membership never disables their login or deletes earlier stats. Payment participants use this same selection; charges and receipts are preserved.</p><form data-season-members><div class="season-player-list">${d.players.map(p=>`<label class="season-check"><input type="checkbox" name="player" value="${esc(p.id)}" ${members.has(p.id)?'checked':''} ${s.archived?'disabled':''}><span>${esc(jersey(p))} ${esc(p.name)}${p.is_guest?' · Guest':''}${!p.active?' · Former profile':''}${!p.portal_enabled?' · Login disabled':''}</span></label>`).join('')}</div>${s.archived?'':`<button ${!getContext().canWrite?'disabled':''}>Save ${esc(s.name)} players</button>`}</form></details>`:''}<details><summary>Add a new season</summary><form data-season-new><label>Name<input name="name" required maxlength="100" placeholder="e.g. Summer 2027"></label><label>Season tag<input name="tag" required maxlength="60" placeholder="e.g. Summer 2027"></label><p>For an existing season, use the Season dropdown above.</p><p data-tag-status role="status"></p><button type="button" data-open-existing hidden>Open existing roster</button><button ${!getContext().canWrite?'disabled':''}>Create season</button></form></details><p data-season-status role="status">${esc(state.message)}</p>`;
   if(state.busy)root.querySelectorAll('button,input,select').forEach(n=>n.disabled=true);
  }
  const c=createController({client,getContext,mode:'captain',onState:render,onChanged});
  root?.addEventListener('input',e=>{
   editing=true;
   const form=e.target.closest('[data-season-new]');
   if(form){form.querySelector('[data-open-existing]').hidden=true;form.querySelector('[data-tag-status]').textContent='';}
  });
  root?.addEventListener('change',e=>{if(e.target.hasAttribute('data-season-select')){editing=false;newId=null;chosen=e.target.value;render(c.state());}});
  root?.addEventListener('click',async e=>{const b=e.target.closest('button');if(!b||b.disabled)return;if(b.hasAttribute('data-season-reload')){if(editing&&!global.confirm('Reload season data and discard these unsaved changes?'))return;editing=false;await c.load();}
   if(b.hasAttribute('data-open-existing')){
    const existing=c.state().data?.seasons.find(season=>season.id===b.dataset.openExisting);
    if(!existing)return;
    chosen=existing.id;newId=null;editing=false;render(c.state());
    root.querySelector('[data-season-select]')?.focus();return;
   }
   if(b.hasAttribute('data-season-activate')){const s=c.state().data.seasons.find(s=>s.id===chosen);if(!global.confirm(`Make ${s.name} current and publish its selected roster? The previous current roster becomes historical. Login access and old stats remain.`))return;editing=false;await c.write('activate',{id:chosen,revision:s.revision});}
  });
  root?.addEventListener('submit',async e=>{const f=e.target;e.preventDefault();if(c.state().busy||!getContext().canWrite)return;const s=c.state().data?.seasons.find(s=>s.id===chosen),form=new FormData(f);let action,payload;
   if(f.hasAttribute('data-season-new')){const tag=String(form.get('tag')).trim().toLowerCase();
    const existing=c.state().data.seasons.find(season=>String(season.tag||'').trim().toLowerCase()===tag);
    if(existing){
     const open=f.querySelector('[data-open-existing]');
     f.querySelector('[data-tag-status]').textContent=existing.name+' already uses this tag. Open its roster or choose a different tag.';
     open.dataset.openExisting=existing.id;open.textContent='Open '+existing.name+' roster';open.hidden=false;open.focus();return;
    }
    newId??=global.crypto.randomUUID();action='create';payload={id:newId,name:String(form.get('name')).trim(),tag:String(form.get('tag')).trim()};}
   else if(f.hasAttribute('data-season-members')){action='members';payload={id:chosen,revision:s.revision,players:form.getAll('player').map(String)};}
   else if(f.hasAttribute('data-season-settings')){action='save';payload={id:chosen,revision:s.revision,name:String(form.get('name')).trim(),starts_on:String(form.get('starts_on')),ends_on:String(form.get('ends_on')),public_roster:form.get('public_roster')==='on'};}else return;
   editing=true;if(await c.write(action,payload)){editing=false;if(action==='create')chosen=newId;newId=null;render(c.state());}
  });
  return {...c,load:()=>editing?Promise.resolve(false):c.load(),start:()=>{editing=false;return c.load();},selected:()=>chosen,matches:()=>c.state().data?.matches||[],allowedPlayer(key,mid){const d=c.state().data;if(!d||mid==='tinker'||String(key).startsWith('temp:'))return true;const sid=d.matches.find(m=>m.id===mid)?.season_id;if(!sid)return true;const p=d.players.find(p=>p.player_key===key||p.id===key);return !!p&&d.members.some(m=>m.season_id===sid&&m.player_id===p.id&&m.active);},seasons:()=>c.state().data?.seasons||[]};
 }
 function mountPlayer({client,getContext,rootId='mySeasons',doc=global.document}){
  const root=doc.getElementById(rootId);let chosen=null,active=false,timer=null;
  function render(state){if(!root)return;const seasons=state.data?.seasons;if(!seasons){chosen=null;root.innerHTML=`<h2>My seasons</h2><p role="status">${esc(state.message||'Loading seasons…')}</p>`;return;}
   const s=seasons.find(s=>s.id===chosen)||seasons.find(s=>s.is_current)||seasons[0];chosen=s?.id;
   root.innerHTML=`<div class="season-head"><h2>My seasons</h2><button type="button" data-season-reload>Refresh</button></div>${s?`<label>Your seasons<select data-player-season>${seasons.map(x=>`<option value="${esc(x.id)}" ${x.id===chosen?'selected':''}>${esc(x.name)} · ${label(x)}</option>`).join('')}</select></label><h3>${esc(s.name)}</h3><p>${label(s)} season</p>${s.record?`<div class="season-stats" aria-label="My season stats"><span><b>${s.record.attended}</b> Games attended</span><span><b>${s.record.goals}</b> Goals</span><span><b>${s.record.assists}</b> Assists</span><span><b>${s.record.motm}</b> Player of the Match</span></div>`:''}<h4>Season announcements</h4>${s.announcements.map(a=>`<article class="season-announcement"><strong>${esc(a.title)}</strong><small>${esc(a.publish_date)}</small><p>${esc(a.body)}</p></article>`).join('')||'<p>No announcements for this season yet.</p>'}<details><summary>${esc(s.name)} roster · ${s.players.length} players</summary>${s.players.map(p=>`<p>${esc(p.jersey_number==null?'TBD':'#'+p.jersey_number)} ${esc(p.display_name)}</p>`).join('')}</details><details><summary>Season matches · ${s.matches.length}</summary>${s.matches.map(m=>`<p>${esc(m.label)} · ${esc(new Date(m.kickoff).toLocaleDateString())}</p>`).join('')||'<p>No published matches yet.</p>'}</details>`:'<p>No season memberships yet. Your profile and earlier match record remain available below.</p>'}<p role="status">${esc(state.message)}</p>`;
  }
  const c=createController({client,getContext,mode:'player',onState:render});root?.addEventListener('change',e=>{if(e.target.hasAttribute('data-player-season')){chosen=e.target.value;render(c.state());}});root?.addEventListener('click',e=>{if(e.target.closest('[data-season-reload]'))void c.load();});
  doc.addEventListener('visibilitychange',()=>{if(active&&!doc.hidden&&getContext().canUse)void c.load();});global.addEventListener?.('focus',()=>{if(active&&getContext().canUse)void c.load();});
  return {...c,clear(){active=false;if(timer)global.clearInterval(timer);timer=null;c.clear();},start(){active=true;if(!timer&&global.setInterval)timer=global.setInterval(()=>{if(active&&!doc.hidden&&getContext().canUse)void c.load();},30000);return c.load();}};
 }
 function mountPublic({client,rootId,onChange,doc=global.document}){
  const root=doc.getElementById(rootId);let data=null,chosen=null,request=null;
  const selected=()=>data?.seasons.find(s=>s.id===chosen)||null;
  function render(){if(!root||!data)return;const s=selected();root.innerHTML=`<label>Roster season<select data-public-season>${data.seasons.map(x=>`<option value="${esc(x.id)}" ${x.id===chosen?'selected':''}>${esc(x.name)}${x.archived?' · Historical':''}</option>`).join('')}</select></label><details><summary>Historical teams</summary>${data.seasons.filter(x=>x.archived).map(x=>`<button type="button" data-history-season="${esc(x.id)}">${esc(x.name)} roster</button>`).join('')||'<p>Previous teams will appear here when a new season becomes current.</p>'}</details>`;onChange(s);}
  async function refresh(){if(request)return request;request=(async()=>{try{const r=await Promise.resolve().then(()=>client.rpc('get_public_team_seasons'));if(r.error)throw r.error;data=normalize(r.data,'public');if(!data.seasons.some(s=>s.id===chosen))chosen=(data.seasons.find(s=>s.is_current)||data.seasons[0])?.id;render();return true;}catch{return false;}finally{request=null;}})();return request;}
  root?.addEventListener('change',e=>{if(e.target.hasAttribute('data-public-season')){chosen=e.target.value;render();}});root?.addEventListener('click',e=>{const b=e.target.closest('[data-history-season]');if(b){chosen=b.dataset.historySeason;render();}});
  return {refresh,selected};
 }
 global.SKORTeamSeasons={normalize,createController,mountCaptain,mountPlayer,mountPublic};
})(typeof window==='object'?window:globalThis);
