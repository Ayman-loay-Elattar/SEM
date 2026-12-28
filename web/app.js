const state = {
  dashboard:null, sites:[], devices:[], alerts:[], bills:[], automations:[],
  account:null, token:sessionStorage.getItem("SEM_token") || null
};

const $ = (selector, scope=document) => scope.querySelector(selector);
const $$ = (selector, scope=document) => [...scope.querySelectorAll(selector)];

async function api(path, options={}) {
  const headers = {"Content-Type":"application/json", ...(options.headers || {})};
  if(state.token) headers.Authorization = `Bearer ${state.token}`;
  const response = await fetch(path,{...options,headers});
  const body = await response.json().catch(()=>({detail:"Request failed"}));
  if(response.status===401&&state.token){sessionStorage.removeItem("SEM_token");location.reload()} if(!response.ok) throw new Error(body.detail || "Request failed");
  return body;
}

function escapeHtml(value) {
  return String(value).replace(/[&<>"']/g, char => ({ "&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;","'":"&#039;" })[char]);
}

function toast(message) {
  const el=$("#toast"); el.textContent=message; el.classList.add("show");
  clearTimeout(toast.timer); toast.timer=setTimeout(()=>el.classList.remove("show"),2400);
}

let selected=0,customDay='',version=0;
function money(rows,field){
 const totals={};for(const r of rows)totals[r.currency_code]=(totals[r.currency_code]||0)+Number(r[field]);
 return Object.entries(totals).map(([k,v])=>k+" "+v.toFixed(2)).join(" · ")||"—"
}
async function loadAll(){
 const n=++version;
 const x=await api(`/api/workspace?site_id=${selected}${customDay?'&day='+customDay:''}`);if(n!==version)return;
 Object.assign(state,x);$("#asof").value=x.day;
 $("#dbNav").hidden=!x.account.admin;
 $('[data-page="operations"]').hidden=x.account.admin&&!x.account.manage.length&&!x.account.service.length;
 $("#adminNav").hidden=!x.account.admin;if(x.account.admin&&!window.adminStarted){window.adminStarted=true;navigate("admin")}
 $("#siteSelect").innerHTML='<option value="0">All sites</option>'+x.sites.map(s=>`<option value="${s.id}">${escapeHtml(s.name)}</option>`).join("");
 $("#siteSelect").value=selected;$("#todayLabel").textContent="REPORTING DAY · "+x.day;
 renderDashboard();renderSites();renderDevices();renderAlerts();renderBills();renderAutomations();applyRoleUi();drawAnalytics();tasks()
}
$("#siteSelect").onchange=()=>{selected=+$("#siteSelect").value;customDay="";loadAll().then(()=>{if($("#reportsPage").classList.contains('active'))showReport($("#reportType").value)}).catch(e=>toast(e.message))}
$("#asof").onchange=()=>{customDay=$("#asof").value;loadAll().catch(e=>toast(e.message))}
function renderDashboard(){
 const {dashboard:x,devices,bills,day,alerts}=state;
 const daily=a=>a.find(t=>t.day===day)?.kwh??"—";
 $("#todayEnergy").textContent=daily(x.energy);$("#carbonSaved").textContent=daily(x.generation);
 $("#monthlyCost").textContent=money(bills.filter(b=>b.period===day.slice(0,7)),"amount");
 const current=bills.filter(b=>b.period===day.slice(0,7)),due=current.reduce((n,b)=>n+b.amount,0);
 $(".cost-track span").style.width=due&&new Set(current.map(x=>x.currency_code)).size===1?(100*current.reduce((n,b)=>n+b.paid,0)/due)+"%":"0%";
 $("#activeDevices").textContent=devices.length;$("#alertBadge").textContent=alerts.filter(a=>a.status==="open").length;
 $("#deviceDonut").innerHTML=`<div><b>${devices.filter(v=>v.is_controllable).length}</b><small>controls</small></div>`
 $("#miniBars").innerHTML=x.energy.slice(-12).map(t=>`<i style="height:${Math.min(50,5+t.kwh/10)}px" title="${t.day} · ${t.kwh} kWh"></i>`).join("");
 $("#activityList").innerHTML=x.activity.map(a=>`<div class="activity-item"><div class="activity-dot">◇</div><div><strong>${escapeHtml(a.title)}</strong><small>${escapeHtml(a.location)}</small></div><time>${a.time.slice(0,10)}</time></div>`).join("")||"No incidents";
 renderTopSites(state.sites.filter(t=>!selected||t.id===selected));drawEnergyChart();drawSolarChart()
}
function chart(id,series){
 if(!state.dashboard)return;
 const {ctx:c,width:w,height:h}=fitCanvas($(id));if(w<50)return;
 const max=Math.max(1,...series.flat().map(t=>t.kwh)),x=i=>40+(w-60)*i/30;
 c.font="11px sans-serif";c.fillStyle="#57716b";c.fillText(max.toFixed(1),0,15);c.fillText("kWh",0,30)
 for(let i=0;i<30;i++){
  const dt=new Date(state.day+"T00:00:00Z");dt.setUTCDate(dt.getUTCDate()-29+i);
  const date=dt.toISOString().slice(0,10);
  c.fillStyle="#57716b";if(i%7===0)c.fillText(date.slice(5),x(i)-10,h-6);
  series.forEach((a,j)=>{const n=a.find(t=>t.day===date);if(n==null)return;
  c.fillStyle=j||id==="#solarChart"?"#ed9c55":"#1f6f4a";
  const height=Math.max(1,n.kwh/max*(h-45));c.fillRect(x(i)+j*(w-60)/65,h-25-height,Math.max(1,(w-60)/68),height)})
 }
 if(!series.flat().length)c.fillText("No samples in this period",45,h/2)
}
function drawEnergyChart(){if(state.dashboard)chart("#energyChart",[state.dashboard.energy,state.dashboard.generation])}
function drawSolarChart(){if(state.dashboard)chart("#solarChart",[state.dashboard.generation])}
function drawAnalytics(){if(!state.dashboard)return;chart("#analyticsChart",[state.dashboard.energy]);$("#costBreakdown").innerHTML=state.ranking.slice().sort((a,b)=>b.kWh-a.kWh).slice(0,6).map(r=>`<div class="breakdown-row"><span>${escapeHtml(r.device_name)}</span><b>${r.kWh}</b></div>`).join("")||"No device samples"}


function applyRoleUi() {
  if(!state.account) return;
  const role=state.account.role;
  const initials=state.account.name.split(/\s+/).map(p=>p[0]).join("").slice(0,2).toUpperCase();
  $("#accountAvatar").textContent=initials;
  $("#accountName").textContent=state.account.name;
  $("#accountRole").textContent=state.account.admin?"Administrator":{manager:"Facility manager",technician:"Maintenance technician",viewer:"Trusted reporter"}[role];
  $$(".nav-item").forEach(item=>{
    if(item.dataset.page==="billing") item.hidden=role==="technician" || role==="viewer";
  });
  $("#addDeviceButton").hidden=role!=="manager";
  $("#devicePageAdd").hidden=role!=="manager";
  $("#addSiteButton").hidden=role!=="manager";
  $("#createRuleButton").hidden=role!=="manager";
  $("#resolveAllButton").hidden=role==="viewer";
}


function renderTopSites(sites) {
  $("#topSites").innerHTML=sites.slice(0,4).map((site,i)=>`
    <div class="site-row">
      <div class="site-badge">${i+1}</div>
      <div><strong>${escapeHtml(site.name)}</strong><small>${escapeHtml(site.city)} · ${site.devices} devices</small></div>
      <div class="usage">${site.usage??'—'} kWh<i>${site.change==null?'—':site.change<0?"↓":"↑"} ${site.change==null?'':Math.abs(site.change)+'%'}</i></div>
    </div>`).join("") || `<p class="metric-note">No sites found</p>`;
}

function fitCanvas(canvas) {
  if(!canvas) return null;
  const rect=canvas.getBoundingClientRect();
  const dpr=window.devicePixelRatio||1;
  canvas.width=Math.max(1,rect.width*dpr);
  canvas.height=Math.max(1,Number(canvas.dataset.h || (canvas.dataset.h=canvas.getAttribute("height")))*dpr);
  const ctx=canvas.getContext("2d");
  ctx.setTransform(dpr,0,0,dpr,0,0);
  return {ctx,width:rect.width,height:Number(canvas.dataset.h || (canvas.dataset.h=canvas.getAttribute("height")))};
}


function renderSites(filtered=state.sites) {
  $("#sitesTable").innerHTML=`<table><thead><tr><th>Site</th><th>Type</th><th>Devices</th><th>Daily kWh</th><th>Change</th><th>Status</th></tr></thead><tbody>${filtered.map(site=>`
    <tr><td class="table-name"><strong>${escapeHtml(site.name)}</strong><small>${escapeHtml(site.city)}</small></td><td>${escapeHtml(site.type)}</td><td>${site.devices}</td><td>${site.usage??'—'} kWh</td><td>${site.change==null?'—':site.change<0?"↓":"↑"} ${site.change==null?'':Math.abs(site.change)+'%'}</td><td><span class="table-status ${site.status.toLowerCase()}">${escapeHtml(site.status)}</span></td></tr>`).join("")}</tbody></table>`;
}

function renderDevices() {
  const symbols={HVAC:"⌁",EV:"ϟ",Appliance:"◫",Solar:"☀"};
  $("#deviceGrid").innerHTML=state.devices.map(device=>`
    <article class="device-card">
      <div class="device-card-head"><div class="device-symbol">${symbols[device.type]||"◫"}</div><span class="device-state">${escapeHtml(device.status)}</span></div>
      <h3>${escapeHtml(device.name)}</h3><p>${escapeHtml(device.room)} · ${escapeHtml(device.site)}</p>
      <div class="device-card-foot"><strong>${device.power==null?"—":device.power.toFixed(2)} kW last</strong>
        ${state.account.manage.includes(device.building_id)&&device.is_controllable?`<div class="device-actions">${(device.commands||"").split(",").filter(Boolean).map(c=>`<button class="small-action" data-command="${escapeHtml(c)}" data-device="${device.id}">${escapeHtml(c)}</button>`).join("")}</div>`:""}</div>
</article>`).join("");
  $$("[data-command]").forEach(button=>button.addEventListener("click",async()=>{
    try{await action("command",{id:+button.dataset.device,command:button.dataset.command});toast("Command queued · allow up to 12 seconds")}
catch(error){toast(error.message)}
  }));
}

function renderAlerts(){
 $("#alertList").innerHTML=state.alerts.map(a=>`<article class="alert-card ${escapeHtml(a.severity)}"><div class="alert-icon">${a.status==="resolved"?"✓":"!"}</div><div><strong>${escapeHtml(a.title)} · ${escapeHtml(a.severity)}</strong><small>#${a.id} · ${escapeHtml(a.location)} · ${escapeHtml(a.ack||a.status)}</small></div><div class="alert-actions"><time>${a.time.slice(0,16)}</time>${a.status==="open"&&state.account.service.includes(a.building_id)?["acknowledge","snooze","resolve"].map(op=>`<button class="small-action" data-alert="${a.id}" data-op="${op}">${op}</button>`).join(""):""}</div></article>`).join("")||"No alerts";
 $$("[data-alert]").forEach(btn=>btn.onclick=()=>form(btn.dataset.op,'comment?'+(btn.dataset.op==='snooze'?' minutes=30':''),{id:+btn.dataset.alert}))
}

function renderBills() {
  $("#billsTable").innerHTML=`<table><thead><tr><th>Bill</th><th>Site</th><th>Period</th><th>Due date</th><th>Amount</th><th>Paid</th><th>Status</th></tr></thead><tbody>${state.bills.map(b=>`
    <tr><td>#${b.id}</td><td>${escapeHtml(b.site)}</td><td>${escapeHtml(b.period)}</td><td>${b.due}</td><td>${escapeHtml(b.currency_code)} ${b.amount.toFixed(2)}</td><td>${b.paid.toFixed(2)}</td><td><span class="table-status ${b.status}">${b.status} ${b.is_overdue?"· overdue":""}</span></td></tr>`).join("")}</tbody></table>`;
  $("#outstandingAmount").textContent=money(state.bills,"balance_due");
$("#paidTotal").textContent=money(state.bills,"paid");$("#late").textContent=state.bills.filter(b=>b.is_overdue).length;
}
function renderAutomations() {
  $("#automationGrid").innerHTML=state.automations.map(rule=>`
    <article class="automation-card"><div class="automation-head"><div class="rule-icon">⌘</div>${state.account.manage.includes(rule.building_id)?`<button class="toggle ${rule.enabled?"on":""}" data-rule="${rule.id}" aria-label="Toggle ${escapeHtml(rule.name)}"><i></i></button>`:""}</div>
      <h3>${escapeHtml(rule.name)}</h3><p>${escapeHtml(rule.site)} · ${escapeHtml(rule.schedule)}</p>
      <div class="automation-meta"><span>${rule.runs} commands</span><span>${rule.enabled?"Enabled":"Paused"}</span></div>
    </article>`).join("");
  $$("[data-rule]").forEach(button=>button.addEventListener("click",async()=>{
    try{await action("toggle",{id:+button.dataset.rule});toast("Rule updated")}
    catch(error){toast(error.message)}
  }));
}

function openDialog(title,body) {
  $("#dialogTitle").textContent=title; $("#dialogBody").innerHTML=body;
  $("#actionDialog").showModal();
}

function navigate(page) {
  document.body.classList.toggle("admin-view",["admin","database"].includes(page));if(page==="admin")refreshAccess().catch(e=>toast(e.message))
  $$(".page").forEach(el=>el.classList.remove("active"));
  $$(".nav-item").forEach(el=>el.classList.toggle("active",el.dataset.page===page));
  const pageEl=$(`#${page}Page`); if(pageEl) pageEl.classList.add("active");
  $("#pageTitle").textContent={database:"Database Management",admin:"Administration",operations:"Operations",reports:"Reports",overview:"Energy overview",analytics:"Analytics",sites:"Sites",devices:"Smart devices",alerts:"Alerts",billing:"Billing",automation:"Automation"}[page];
  if(page==="database")databaseView(!$("#auditPanel").hidden);
  if(page==="analytics") setTimeout(drawAnalytics,50);
  if(page==="overview") setTimeout(()=>{drawEnergyChart();drawSolarChart()},50);
}


function downloadCsv(filename,rows) {
  const csv=rows.map(row=>row.map(value=>`"${String(value).replace(/"/g,'""')}"`).join(",")).join("\n");
  const url=URL.createObjectURL(new Blob([csv],{type:"text/csv;charset=utf-8"}));
  const link=document.createElement("a");link.href=url;link.download=filename;link.click();URL.revokeObjectURL(url);
}

function openAuth(mode="login") {
  const dialog=$("#authDialog"),signup=mode==="signup";
  $("#authTitle").textContent=signup?"Create an account":"Welcome back";
  $("#authSubmit").textContent=signup?"Create account":"Sign in";
  $$(".auth-tabs button").forEach(b=>b.classList.toggle("active",b.dataset.authTab===mode));
  $$(".auth-signup-only").forEach(el=>el.hidden=!signup);
  $("#authName").closest("label").hidden=!signup;
  $("#phone").closest("label").hidden=!signup;
  $("#authError").textContent="";
  if(!dialog.open) dialog.showModal();
}

async function restoreSession() {
  if(!state.token){openAuth("login");return}
  try{state.account=await api("/api/auth/me");await loadAll()}
  catch{state.token=null;sessionStorage.removeItem("SEM_token");openAuth("login")}
}

$$("[data-page]").forEach(button=>button.addEventListener("click",()=>navigate(button.dataset.page)));
$("#notificationButton").addEventListener("click",()=>navigate("alerts"));
$("#siteSearch").addEventListener("input",event=>{
  const text=event.target.value.trim().toLowerCase();
  renderSites(state.sites.filter(site=>`${site.name} ${site.city}`.toLowerCase().includes(text)));
});

$(".card-menu").onclick=()=>showReport("lines");
$(".filter-button").addEventListener("click",()=>openDialog("Filter sites",
  `<label class="dialog-field">Status<select id="siteStatusFilter"><option value="all">All statuses</option><option>Optimal</option><option>Watch</option><option>Attention</option></select></label>`));
$("#accountMenuButton").addEventListener("click",()=>openDialog("Account menu",
  `<label class="dialog-field">Signed in as<input value="${escapeHtml(state.account?.name||"Guest")}" readonly></label>
   <label class="dialog-field">Role<input value="${escapeHtml(state.account?.role||"")}" readonly></label>
   <button type="button" class="secondary-button" id="logoutButton" style="margin-top:14px;width:100%">Sign out</button>`));


$("#billingExport").addEventListener("click",()=>{
  downloadCsv("SEM-billing.csv",[["bill","site","period","due","amount","paid","status","currency"],...state.bills.map(b=>[b.id,b.site,b.period,b.due,b.amount,b.paid,b.status,b.currency_code])]);
  toast("Billing statements downloaded");
});


$("#actionDialog").addEventListener("click",async event=>{
  if(event.target.id==="logoutButton"){
    await api("/api/auth/logout",{method:"POST"}).catch(()=>{});
    state.token=null;state.account=null;sessionStorage.removeItem("SEM_token");
    location.reload();
  }
});

$$("[data-auth-tab]").forEach(button=>button.addEventListener("click",()=>openAuth(button.dataset.authTab)));
$$("[data-demo-email]").forEach(button=>button.addEventListener("click",()=>{
  openAuth("login");$("#authEmail").value=button.dataset.demoEmail;$("#authPassword").value=button.dataset.demoPassword;
}));
$("#authForm").addEventListener("submit",async event=>{
  event.preventDefault();
  const mode=$("[data-auth-tab].active").dataset.authTab;
  const payload=mode==="signup"
    ?{name:$("#authName").value,email:$("#authEmail").value,password:$("#authPassword").value,phone:$("#phone").value}
    :{email:$("#authEmail").value,password:$("#authPassword").value};
  try{
    const result=await api(`/api/auth/${mode}`,{method:"POST",body:JSON.stringify(payload)});
    state.token=result.token;state.account=result.account;sessionStorage.setItem("SEM_token",state.token);
    await loadAll();$("#authDialog").close();toast(`Signed in as ${state.account.name}`);
  }catch(error){$("#authError").textContent=error.message}
});
$("#authDialog").addEventListener("cancel",event=>event.preventDefault());

window.addEventListener("resize",()=>{
  if($("#overviewPage").classList.contains("active")){drawEnergyChart();drawSolarChart()}
  if($("#analyticsPage").classList.contains("active"))drawAnalytics();
});
$("#todayLabel").textContent=new Intl.DateTimeFormat("en-US",{weekday:"long",month:"long",day:"numeric"}).format(new Date()).toUpperCase();


