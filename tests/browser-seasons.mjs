import fs from 'node:fs';import http from 'node:http';import assert from 'node:assert/strict';import {createRequire} from 'node:module';
const require=createRequire(import.meta.url),{chromium}=require(process.env.SKOR_PLAYWRIGHT_PATH||'playwright');
const boot=()=>{
 window.actor='captain';window.canWrite=true;window.calls=[];window.fault=false;window.receipts=new Map();
 window.dbData={seasons:[{id:'fall',name:'Fall 2026',is_current:true,archived:false,revision:0,public_roster:true},{id:'spring',name:'Spring 2027',tag:'Spring 2027',is_current:false,archived:false,revision:0,public_roster:false}],members:[{season_id:'fall',player_id:'p1',active:true},{season_id:'fall',player_id:'p2',active:true}],players:[{id:'p1',player_key:'first',name:'First',number:7,active:true,portal_enabled:true},{id:'p2',player_key:'second',name:'Second',number:null,active:true,portal_enabled:true}],matches:[]};
 const decorate=s=>({...s,players:dbData.players.filter(p=>dbData.members.some(m=>m.season_id===s.id&&m.player_id===p.id&&m.active)).map(p=>({player_key:p.player_key,display_name:p.name,jersey_number:p.number})),stats:{totals:{goals:0,assists:0,motm:0},players:[]},announcements:s.id==='spring'?[{id:'a',title:'Private Spring update',body:'Selected members only',publish_date:'2027-01-01'}]:[],matches:[]});
 window.client={auth:{getSession:async()=>({data:{session:{user:{id:actor}}}})},rpc:async(name,p)=>{
  if(name==='get_captain_seasons')return {data:structuredClone(dbData)};
  if(name==='get_my_team_seasons')return {data:{seasons:dbData.seasons.filter(s=>dbData.members.some(m=>m.season_id===s.id&&m.player_id===actor&&(m.active||s.archived))).map(decorate)}};
  if(name==='get_public_team_seasons')return {data:{seasons:dbData.seasons.filter(s=>s.public_roster).map(decorate)}};
  calls.push(structuredClone(p));const x=p.p_payload;if(receipts.has(x.request_id))return {data:receipts.get(x.request_id)};
  let s=dbData.seasons.find(s=>s.id===x.id);
  if(p.p_action==='create'){s={id:x.id,name:x.name,tag:x.tag,is_current:false,archived:false,revision:0,public_roster:false};dbData.seasons.push(s);}
  else if(s.revision!==x.revision)return {error:{code:'40001',message:'Stale'}};
  else if(p.p_action==='members'){dbData.members=dbData.members.filter(m=>m.season_id!==s.id).concat(x.players.map(player_id=>({season_id:s.id,player_id,active:true})));s.revision++;}
  else if(p.p_action==='activate'){for(const old of dbData.seasons)if(old.is_current){old.is_current=false;old.archived=true;}s.is_current=true;s.public_roster=true;s.revision++;}
  const result={ok:true};receipts.set(x.request_id,result);if(fault){fault=false;return {error:{message:'Fixture lost response'}};}return {data:result};
 }};
 window.confirm=()=>true;
 window.manager=SKORTeamSeasons.mountCaptain({client,getContext:()=>({userId:actor,canUse:true,canWrite})});void manager.start();
 window.publicView=SKORTeamSeasons.mountPublic({client,rootId:'publicPicker',onChange:s=>document.getElementById('publicTitle').textContent=s?s.name+' roster':'No public roster'});void publicView.refresh();
 window.playerView=SKORTeamSeasons.mountPlayer({client,rootId:'playerSeasons',getContext:()=>({userId:actor,canUse:actor!=='captain'})});
};
const html='<!doctype html><html><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><style>'+fs.readFileSync('team-seasons.css','utf8')+'</style></head><body style="font-family:Arial;margin:10px"><section id="teamSeasons" class="season-panel"></section><section id="publicPicker" class="season-panel"></section><h2 id="publicTitle"></h2><section id="playerSeasons" class="season-panel"></section><script>'+fs.readFileSync('team-seasons.js','utf8')+'('+boot.toString()+')();</script></body></html>';
const server=http.createServer((req,res)=>{res.setHeader('content-type','text/html; charset=utf-8');res.end(html)});await new Promise(r=>server.listen(0,'127.0.0.1',r));
const browser=await chromium.launch({headless:true,executablePath:process.env.SKOR_CHROMIUM_EXECUTABLE||undefined});
try{for(const viewport of [{width:390,height:844},{width:1440,height:1000}]){
 const page=await browser.newPage({viewport}),errors=[];page.on('pageerror',e=>errors.push(e.message));await page.goto('http://127.0.0.1:'+server.address().port);await page.waitForFunction(()=>manager.state().data);
 assert.match(await page.locator('#publicTitle').textContent(),/Fall 2026 roster/);
 await page.locator('#teamSeasons details').last().locator('summary').click();
 await page.locator('[data-season-new] input[name=name]').fill('Spring 2027');
 await page.locator('[data-season-new] input[name=tag]').fill(' spring 2027 ');
 await page.locator('[data-season-new] button:not([type=button])').click();
 assert.equal(await page.locator('[data-open-existing]').innerText(),'Open Spring 2027 roster');
 await page.locator('[data-open-existing]').click();
 assert.equal(await page.locator('[data-season-select]').inputValue(),'spring');
 assert.equal(await page.evaluate(()=>calls.length),0);
 assert.equal(await page.locator('[data-season-members] input:checked').count(),0,'Spring starts empty');await page.locator('[data-season-members] input[value=p2]').check();await page.evaluate(()=>fault=true);
 await page.locator('[data-season-members] button').click();await page.waitForFunction(()=>!manager.state().busy&&manager.state().message==='Fixture lost response');
 assert.equal(await page.locator('[data-season-members] input[value=p2]').isChecked(),true,'failed saves keep selected players');const request=await page.evaluate(()=>calls.at(-1).p_payload.request_id);
 await page.locator('[data-season-members] button').click();await page.waitForFunction(()=>!manager.state().busy&&manager.state().data.seasons.find(s=>s.id==='spring').revision===1);
 assert.equal(await page.evaluate(()=>calls.at(-1).p_payload.request_id),request,'retry does not repeat membership mutation');assert.equal(await page.locator('[data-season-members] input[value=p1]').isChecked(),false);
 await page.locator('[data-season-activate]').click();await page.waitForFunction(()=>manager.state().data.seasons.find(s=>s.id==='spring').is_current);
 await page.evaluate(async()=>{await publicView.refresh();actor='p1';await playerView.start();});assert.doesNotMatch(await page.locator('#playerSeasons').textContent(),/Spring 2027|Private Spring/);assert.match(await page.locator('#playerSeasons').textContent(),/Fall 2026/);
 await page.evaluate(async()=>{playerView.clear();actor='p2';await playerView.start();});assert.match(await page.locator('#playerSeasons').textContent(),/Private Spring update/);assert.match(await page.locator('#playerSeasons').textContent(),/TBD/);
 await page.locator('#publicPicker details > summary').click();await page.locator('[data-history-season=fall]').click();assert.match(await page.locator('#publicTitle').textContent(),/Fall 2026 roster/);
 assert.equal(await page.evaluate(()=>document.documentElement.scrollWidth>innerWidth),false,'phone layout fits');
 await page.evaluate(()=>{playerView.clear();actor='captain';});await page.locator('[data-season-select]').selectOption('spring');
 await page.locator('#teamSeasons details').last().locator('summary').click();await page.locator('[data-season-new] input[name=name]').fill('Summer 2027');await page.locator('[data-season-new] input[name=tag]').fill('Summer 2027');await page.locator('[data-season-new] button:not([type=button])').click();await page.waitForFunction(()=>manager.state().data.seasons.some(s=>s.name==='Summer 2027'));
 assert.equal(await page.locator('[data-season-members] input:checked').count(),0,'newly created seasons do not copy players');assert.deepEqual(errors,[]);await page.close();
}console.log('Native seasons: phone/desktop empty Spring, selected roster, lost-reply retry and retained choices, activation, private member portal, Fall history, TBD and empty new-season creation pass.');}
finally{await browser.close();await new Promise(r=>server.close(r));}
