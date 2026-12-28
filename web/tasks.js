const names="monthly daily grid ranking devices loads solar sensors goals billing lines taxes access alerts frequency dr assets sessions inbox dashboards spaces meters charging tickets repairs warranty calibration commands firmware payments assignments panels groups scenes policies channels".split(" ");
const esc=escapeHtml, title=s=>s.replaceAll("_"," ").replace(/^./,a=>a.toUpperCase());
const options=a=>a.map(x=>`<option value="${esc(x)}">${esc(title(x))}</option>`).join("");
const post=(op,p={})=>api("/api/action/"+op,{method:"POST",body:JSON.stringify(p)}).then(x=>x.result)
async function action(op,p){const res=await post(op,p);await loadAll();toast("Saved · "+JSON.stringify(res));return res}
function grid(rows){
 if(!rows.length)return "<p>No matching records in this scope.</p>";
 const cols=Object.keys(rows[0])
 return `<p>${rows.length} records</p><table><thead><tr>${cols.map(k=>`<th>${esc(title(k))}</th>`).join("")}</tr></thead><tbody>${rows.map(r=>`<tr>${cols.map(k=>`<td>${esc(r[k]??"—")}</td>`).join("")}</tr>`).join("")}</tbody></table>`
}
let rows=[];
let reportVersion=0;
$("#reportType").innerHTML=options(names);
$('.nav-item[data-page="reports"]').addEventListener("click",()=>showReport($("#reportType").value));
async function showReport(name){
const token=++reportVersion;
 navigate("reports");$("#reportType").value=name;$("#reportGrid").textContent="Loading…";rows=[];
 try{
 const fresh=await api(`/api/report/${name}?start=${$("#from").value}&end=${$("#to").value}&site_id=${selected}`)
if(token!==reportVersion)return;rows=fresh;
 $("#reportGrid").innerHTML=grid(rows);
 if(name==="inbox")rows.forEach(r=>{const v=JSON.parse(r.change_payload);if(v.records){const b=document.createElement("button");b.className="secondary-button";b.textContent="Download "+v.name;b.onclick=async()=>{
 if(v.format!=="pdf")return exportRows(v.records,"report")
 const res=await fetch("/api/inbox/"+r.audit_id+".pdf",{headers:{Authorization:"Bearer "+state.token}})
 if(!res.ok)return toast("Download failed")
 const a=document.createElement("a");a.href=URL.createObjectURL(await res.blob());a.download="report.pdf";a.click();setTimeout(()=>URL.revokeObjectURL(a.href),5000)
};$("#reportGrid").prepend(b)}})
 if(name==="dashboards")widgets(rows,token)
 }catch(e){$("#reportGrid").textContent=e.message}
}
function exportRows(a,n){if(!a.length)return toast("No records");downloadCsv(n+".csv",[Object.keys(a[0]),...a.map(r=>Object.values(r).map(x=>typeof x==='string'&&/^[=+@-]/.test(x)?"'"+x:x??""))])}
$("#runReport").onclick=()=>showReport($("#reportType").value)
$("#reportType").onchange=$("#runReport").onclick
$("#csv").onclick=()=>exportRows(rows,$("#reportType").value)
$("#exportButton").onclick=()=>exportRows(state.ranking,"device-ranking")
const forms={
 space:"building_id floor=1 floor_name=Ground floor_area=100 name code type area occupants temp=22",
 assign:"building_id user role_id=3 job_title? expires?",
 enroll:"building_id program kw opt_in=1|0",participate:"building_id id response actual_kw",
 firmware:"id scheduled_at version=2.1",charge:"id start_at end_at? target energy",
 make_scene:"building_id name icon? description? devices command=off|on value?",
 make_group:"building_id name devices type=flexible",override:"building_id rules reason start_at end_at",
 widget:"id title chart=table|bar report=monthly|grid|ranking|solar|goals refresh=900 position?",
 profile:"language=en phone? remove_phone?",channel:"type=email|sms|push destination quiet_start? quiet_end?",revoke:"id",account:"id status=active|disabled|suspended|closed",
 site:"name address city postal country=US latitude longitude timezone=America/New_York area=150 year=2020 type=Residential|Commercial category=House occupants=3 opens=08:00 closes=18:00 score=80 room=Utility org_id?",
 device:"name space_id model_id serial? circuit? gateway? type=General|HVAC|EV|Appliance btu=18000 minimum=16 maximum=30 priority=1 dimming=0 cycle=30 connector=J1772 kw=7 v2g=0",
 rule:"name device_id schedule event? command=off|on description? priority=1 cooldown=60 logic=AND|OR delay=0 metric? target_id? operator=>|<|==|>=|<= threshold? unit? parameters?",
 policy:"id name metric=temperature_c upper? lower? window=5 severity=warning|critical escalation?",
 fault:"id code severity=critical|warning details?",ticket:"id summary priority=high|medium|low alert? assignee?",work:"id work minutes cost=0 close=0|1",calibrate:"id date certificate drift next",
 goal:"building_id name metric=import_kwh|net_kwh target start end",scene:"id",group:"id command=off|on",dr_command:"building_id id device_id command=off|on",
 dashboard:"name building_id? shared=0|1 title chart=table|bar report=monthly|grid|ranking|solar|goals refresh=900 position?",
 schedule:"name building_id? report=monthly|grid|ranking|solar|goals|billing cron format=csv|pdf grain=month|day limit=20 filters? recipients?",
 sensor:"id time? battery metrics",heartbeat:"id",meter:"id time? imports exports=0 peak",reading:"id time? watts energy voltage amps factor status=on|off",generation:"id time? energy kw flow soc temp",
 bill:"id start tax=1",payment:"id receipt method=ACH amount allocations"
}
const target={firmware:"Asset",charge:"EV charger",participate:"DR event",widget:"Dashboard",policy:"Monitored entity",ticket:"Asset",work:"Ticket",calibrate:"Meter",account:"User",revoke:"Session",scene:"Scene",group:"Group",dr_command:"DR event",fault:"Target",sensor:"Sensor",heartbeat:"Gateway",meter:"Meter",reading:"Device",generation:"Inverter",bill:"Utility account",payment:"Utility account"}
const samples={devices:"[1010]",rules:"[1]",schedule:"0 21 * * *",cron:"0 8 1 * *",metrics:'[{"metric":"temperature_c","value":28}]',allocations:'[{"bill_id":1,"amount":10}]',filters:'{"start":"2025-01-01","end":"2025-12-31"}',parameters:"{}",details:"{}",recipients:`[]`}
let task=null
const choose=(arr,f)=>arr.map(r=>`<option value="${r.id}">${r.id} · ${esc(f(r))}</option>`).join("")
function form(op,fields=forms[op],fixed={}){
 task={op,fixed}
 let html=fields.split(" ").map(part=>{
 let [left,...right]=part.split("="),k=left.replace("?",""),def=right.join("=")||samples[k]||"",optional=left.endsWith("?")
 let list=k==="building_id"?choose(state.sites,r=>r.name):k==="space_id"?choose(state.spaces.map(x=>({...x,id:x.target_id})),r=>r.name):k==="device_id"?choose(state.devices,r=>r.name):k==="model_id"?choose(state.models.map(x=>({...x,id:x.model_id})),r=>r.model_number):""
 let vals=def.includes("|")?options(def.split("|")):list
 let val=k==="recipients"?JSON.stringify([state.account.id]):def
 const input=vals?`<select name="${k}">${optional?'<option value="">All my sites</option>':''}${vals}</select>`:`<input name="${k}" value="${esc(val)}" type="${['date','next','start','end'].includes(k)?'date':(k==='time'||k.endsWith('_at')||k==='expires')?'datetime-local':'text'}">`
 return `<label class="dialog-field">${k==='id'?(target[op]||op)+' ID':title(k)}${optional?' (optional)':''}${input}</label>`
 }).join("")
 openDialog(title(op),html+'<p id="dialogError"></p>');$("#dialogBody").className="fields"
 const field=$('#dialogBody [name=building_id]');if(field&&selected)field.value=String(selected)
 if(op==="device"){
  const kind=$('#dialogBody [name=type]')
  kind.onchange=()=>{for(const [key,fields] of Object.entries({HVAC:["btu","minimum","maximum"],EV:["connector","kw","v2g"],Appliance:["priority","dimming","cycle"]}))for(const f of fields)document.querySelector('#dialogBody [name='+f+']').parentElement.hidden=kind.value!==key};kind.onchange()
 }
}
$("#dialogConfirm").onclick=async e=>{
 e.preventDefault()
 try{
 if(task){
 const {op,fixed}=task,p={...fixed}
 for(const el of $$("#dialogBody [name]")){
 let v=el.value.trim()
 if(v)p[el.name]=["rules","devices","details","parameters","filters","metrics","allocations","recipients"].includes(el.name)?JSON.parse(v):v
 }
 await action(op,p)
 if(state.account.admin && ["site","account","revoke"].includes(op))await refreshAccess()
 }else if($("#siteStatusFilter")){const s=$("#siteStatusFilter").value;renderSites(state.sites.filter(r=>s==="all"||r.status===s))}
 $("#actionDialog").close()
 }catch(e){($("#dialogError")||$("#dialogTitle")).textContent=e.message}
}
$("#actionDialog").onclose=()=>{task=null}
$("#devicePageAdd").onclick=$("#addDeviceButton").onclick=()=>form("device")
$("#addSiteButton").onclick=()=>form("site")
$("#createRuleButton").onclick=()=>form("rule")
$("#resolveAllButton").onclick=async()=>{try{for(const a of state.alerts.filter(a=>a.status==="open"&&state.account.service.includes(a.building_id)))await post("resolve",{id:a.id});await loadAll()}catch(e){toast(e.message)}}
function tasks(){
 const groups={"My account and reports":"profile channel revoke dashboard widget schedule"}
 if(state.account.service.length)groups.Maintenance="ticket work calibrate"
 if(state.account.manage.length)Object.assign(groups,{"Control and policies":"site space device assign rule override policy goal fault make_scene scene make_group group firmware charge enroll participate dr_command","Readings":"meter sensor generation heartbeat reading","Billing":"bill payment"})
 if(state.account.admin){
  delete groups["My account and reports"]
  if(groups["Control and policies"])groups["Control and policies"]=groups["Control and policies"].replace("site ","").replace("assign ","")

 }
 $("#tasks").innerHTML=Object.entries(groups).map(([g,s])=>`<h3>${g}</h3><div>${s.split(" ").map(t=>`<button class="secondary-button" data-task="${t}">${title(t)}</button>`).join("")}</div>`).join("")
 $$("[data-task]").forEach(b=>b.onclick=()=>b.dataset.task==="records"?records():form(b.dataset.task))
}
async function records(){
 const meta=await post("catalog");let queue=[],offset=0
 $("#editor").innerHTML=`<h3>Relational records</h3><p>Choose a table. For new rows, fill starred fields. To update, supply the primary key and changed fields only. Stage related rows together and use @1 for the ID generated by the first row. Blank fields are omitted.</p><div class="tools"><select id="tbl">${options(Object.keys(meta).sort())}</select><button id="prev" class="secondary-button">Previous</button><button id="next" class="secondary-button">Next</button></div><div id="browse" class="responsive-table"></div><p id="keyInfo"></p><div id="inputs" class="fields"></div><div class="tools"><button class="secondary-button" id="insert">Stage insert</button><button class="secondary-button" id="update">Stage update</button><button class="primary-button" id="commit">Commit changes</button><button class="secondary-button" id="reset">Clear</button></div><p id="queue"></p>`
 const tbl=$("#tbl")
 async function browse(){
 const {fields,pk,required}=meta[tbl.value]
 $("#keyInfo").textContent="Primary key · "+pk.join(", ")
 $("#inputs").innerHTML=fields.map(k=>`<label class="dialog-field">${title(k)} ${required.includes(k)?'*':''}<input name="${k}"></label>`).join("")
 $("#browse").innerHTML=grid(await post("browse",{table:tbl.value,offset}))
 }
 tbl.onchange=()=>{offset=0;browse()};$("#next").onclick=()=>{offset+=100;browse()};$("#prev").onclick=()=>{offset=Math.max(0,offset-100);browse()}
 for(const mode of ["insert","update"])$("#"+mode).onclick=()=>{
 const values=Object.fromEntries($$("#inputs input").filter(x=>x.value).map(x=>[x.name,x.value]))
 queue.push({table:tbl.value,values,update:mode==="update"})
 $("#queue").textContent=JSON.stringify(queue);$$("#inputs input").forEach(x=>x.value="")
 }
 $("#reset").onclick=()=>{queue=[];$("#queue").textContent=""}
 $("#commit").onclick=async()=>{try{const ids=await action("batch",{rows:queue});queue=[];$("#queue").textContent="Applied · "+ids.join(", ");await browse()}catch(e){toast(e.message)}}
 await browse()
}
restoreSession()
setInterval(()=>{if(state.token&&!document.hidden&&!document.querySelector("dialog[open]"))loadAll().catch(e=>toast(e.message))},30000)
async function widgets(list,token){
 const dest=$("#reportGrid");
 dest.innerHTML='<div id="savedPanels"></div>'
 if(!list.length){dest.textContent="No dashboards in this scope";return}
 for(const r of list){
 const card=document.createElement("article");card.className="panel"
 card.style.order=Number.parseInt(r.grid_position)||r.widget_seq
 card.innerHTML=`<p class="panel-kicker">${esc(r.dashboard_name)} · #${r.dashboard_id}</p><h3>${esc(r.widget_title)}</h3><div class="responsive-table"></div>`
 $("#savedPanels").append(card)
 async function update(){
 if(token!==reportVersion||!card.isConnected||!$("#reportsPage").classList.contains("active"))return
 const out=card.querySelector("div"),name=names.includes(r.metric_query)&&r.metric_query!=="dashboards"?r.metric_query:"monthly";
 try{
 const a=await api(`/api/report/${name}?start=${$("#from").value}&end=${$("#to").value}&site_id=${r.building_id||selected}`)
 const measure={monthly:"imports",daily:"imports",ranking:"kWh",grid:"import_kwh",solar:"solar_energy_kwh",goals:"progress_pct"}[name]
 if(!a.length||!measure||r.chart_type!=="bar"){out.innerHTML=grid(a)}
 else{
 const max=Math.max(1,...a.map(x=>Number(x[measure])))
 out.innerHTML=a.slice(0,50).map(x=>`<div class="series"><span>${esc(x.period||x.day||x.device_name||x.goal_name||x.reading_timestamp||x.measured_at)}</span><meter min="0" max="${max}" value="${Number(x[measure])||0}"></meter><span>${esc(x[measure]??"—")} ${measure==="progress_pct"?"%":"kWh"}</span></div>`).join("")
 }
 }catch(e){out.textContent=e.message}
 if(card.isConnected)setTimeout(update,1000*Math.max(10,Number(r.refresh_interval_sec)||60))
 }
 update()
 }
}
