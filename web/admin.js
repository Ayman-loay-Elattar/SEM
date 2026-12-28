let directoryData, tab='buildings';
$('main').insertAdjacentHTML('beforeend',`
<section class="page" id="adminPage">
 <div class="metric-grid" id="accessStats"></div>
 <div class="page-heading"><div><p class="panel-kicker">Platform administration</p><h2>Building access</h2></div>
 <button class="secondary-button" id="newSite">Add building</button><button class="primary-button" id="grantNew">＋ Assign role</button></div>
 <div class="table-card">
 <div class="tools accessbar"><button data-list="buildings">Buildings</button><button data-list="users">Users</button><button data-list="grants">Assignments</button><button data-list="sessions">Sessions</button>
 <input type="search" placeholder="Search by name, ID or email" id="findAccess">
 <button class="text-button" id="reloadAccess">Refresh</button></div>
 <div class="responsive-table" id="accessTable"></div></div>
<details class="panel"><summary>My account and reports</summary><div id="personalAdmin" class="tools"></div></details></section>`);
document.body.insertAdjacentHTML('beforeend',`<dialog id="accessModal"><form id="accessForm">
<p class="panel-kicker">Building access</p><h2 id="accessTitle"></h2>
<label class="dialog-field">Building<select id="grantBuilding" required></select></label>
<label class="dialog-field" id="searchLabel">Find user<input id="userSearch" placeholder="Name, ID or email"></label>
<label class="dialog-field">User<select id="grantUser" required></select></label>
<label class="dialog-field">Role<select id="grantRole" required></select></label>
<label class="dialog-field" id="expiryLabel">Expires at (UTC) · optional<input type="datetime-local" id="grantEnd" step="0.001"></label>
<p id="grantHint"></p><p id="grantError" role="alert"></p>
<div class="dialog-actions"><button type="button" class="secondary-button" id="grantCancel">Cancel</button><button class="primary-button" id="grantSave">Save</button></div></form></dialog>`);
const optRows=rows=>rows.map(x=>`<option value="${x.id}">#${x.id} · ${escapeHtml(x.name)} ${escapeHtml(x.email||x.city||"")}</option>`).join('');
async function refreshAccess(){
 if(!state.account?.admin)return;
 directoryData=await api('/api/admin/access');
 const {buildings,users,grants,roles}=directoryData;
 $('#accessStats').innerHTML=[['Buildings',buildings.length],['Registered users',users.length],['Effective assignments',grants.filter(g=>g.effective).length],['Building roles',roles.length]].map(([k,n],i)=>`<article class="metric-card ${i?'':'featured'}"><div class="metric-head">${k}</div><div class="metric-value"><strong>${n}</strong></div></article>`).join('');
 drawDirectory();
}
function drawDirectory(){
 const {buildings,users,grants,roles}=directoryData;
 const by=(list,id)=>list.find(r=>r.id===id);
 const search=$('#findAccess').value.trim().toLowerCase();
 const match=items=>items.join(' ').toLowerCase().includes(search);
 const button=(text,mode,i)=>`<button class="small-action" data-mode="${mode}" data-row="${i}">${text}</button>`;
 const heads={sessions:['Session','User','IP address','Issued (UTC)','Expires (UTC)',''],buildings:['Building','City','Organization','Type','Assignments',''],users:['User','Email','Status','Assignments',''],grants:['User','Building','Role','Expires (UTC)','Access','']};
 $$('[data-list]').forEach(b=>b.className=b.dataset.list===tab?'primary-button':'secondary-button');
 let rows=[];
 directoryData[tab].forEach((x,i)=>{
  let cells,actions;
  if(tab==='sessions'){
   const u=by(users,x.user_id);
   cells=['#'+x.id,u.name+' #'+u.id,x.ip_address,x.issued_at.replace('T',' '),x.expires_at?.replace('T',' ')||'No expiry'];
   if(!match([...cells,u.email]))return;
   actions=button('End session','end',i);
  }else if(tab==='grants'){
   const u=by(users,x.user_id),b=by(buildings,x.building_id);
   cells=[u.name+' #'+u.id,b.name+' #'+b.id,by(roles,x.role_id).name,x.expires_at?.replace('T',' ')||'No expiry',x.effective?'Active':'Blocked'];
   if(!match([...cells,u.email]))return;
   actions=button('Edit','edit',i)+button('Revoke','revoke',i);
  }else{
   const site=tab==='buildings';
   const count=grants.filter(g=>g[site?'building_id':'user_id']===x.id).length;
   cells=['#'+x.id+' · '+x.name,...(site?[x.city,x.org_name||'Independent',x.kind]:[x.email,x.status]),count];
   if(!match(cells))return;
   actions=button('Assign','assign',i)+(!site&&x.id!==state.account.id?button('Status','status',i):'');
  }
  rows.push('<tr>'+cells.map(v=>'<td>'+escapeHtml(v)+'</td>').join('')+'<td>'+actions+'</td></tr>');
 });
 $('#accessTable').innerHTML='<table><thead><tr>'+heads[tab].map(t=>'<th>'+t+'</th>').join('')+'</tr></thead><tbody>'+rows.join('')+'</tbody></table>'+(rows.length?'':'<p>No matching records</p>');
 $$('#accessTable button').forEach(btn=>btn.onclick=()=>openGrant(btn.dataset.mode,directoryData[tab][+btn.dataset.row]));
}
function openGrant(mode,x={}){
 if(mode==='status'){
   form('account',forms.account.split(' ')[1],{id:x.id});
   $('#dialogTitle').textContent='Account status · '+x.name+' #'+x.id;
   $('#dialogBody [name=status]').value=x.status;return
 }
 if(mode==='end'){
   if(confirm('End session #'+x.id+' for user #'+x.user_id+'? This signs that session out.'))
    post('revoke',{id:x.id}).then(()=>refreshAccess()).catch(()=>location.reload());
   return
 }
 const {buildings,users,roles}=directoryData;
 const editing=mode!=='assign',remove=mode==='revoke';
 const b=$('#grantBuilding'),u=$('#grantUser'),r=$('#grantRole'),end=$('#grantEnd'),filter=$('#userSearch');
 b.innerHTML=optRows(buildings);u.innerHTML=optRows(users);r.innerHTML=optRows(roles);
 b.value=x.building_id||(tab==='buildings'?x.id:'')||'';
 u.value=x.user_id||(tab==='users'?x.id:'')||'';
 r.value=x.role_id||3;end.value=x.expires_at||'';
 filter.value='';filter.oninput=()=>{u.innerHTML=optRows(users.filter(y=>[y.id,y.email,y.name].join(' ').toLowerCase().includes(filter.value.toLowerCase())))};
 b.disabled=u.disabled=editing;r.disabled=end.disabled=remove;
 $('#searchLabel').hidden=editing;$('#expiryLabel').hidden=remove;
 $('#accessTitle').textContent={assign:'Assign role',edit:'Edit assignment',revoke:'Revoke this role?'}[mode];
 $('#grantHint').textContent=remove?'This ends this assignment immediately. Other roles and organization membership are preserved.':'Missing organization membership will be added automatically. Other assignments remain unchanged.';
 $('#grantError').textContent='';$('#grantSave').textContent=remove?'Revoke role':'Save';
 $('#accessModal').showModal();
 $('#accessForm').onsubmit=async e=>{
  e.preventDefault();$('#grantSave').disabled=true;
  try{
   await api('/api/admin/access/'+mode,{method:'POST',body:JSON.stringify({building_id:+b.value,user_id:+u.value,role_id:+r.value,old_role:x.role_id,assigned_at:x.assigned_at,expires:end.value})});
   $('#accessModal').close();selected=0;await Promise.all([refreshAccess(),loadAll()]);toast('Building access updated')
  }catch(err){$('#grantError').textContent=err.message;toast(err.message)}
  finally{$('#grantSave').disabled=false}
 }
}
$('#grantCancel').onclick=()=>$('#accessModal').close();
$('#grantNew').onclick=()=>openGrant('assign');
$('#reloadAccess').onclick=()=>refreshAccess().catch(e=>toast(e.message));
$('#findAccess').oninput=drawDirectory;
$$('[data-list]').forEach(btn=>btn.onclick=()=>{tab=btn.dataset.list;$('#findAccess').value='';drawDirectory()});
$('#newSite').onclick=()=>form('site');
for(const op of ['profile','channel','dashboard','widget','schedule']){
 const b=document.createElement('button');b.className='secondary-button';b.textContent=op[0].toUpperCase()+op.slice(1);b.onclick=()=>form(op);$('#personalAdmin').append(b)
}
let auditOffset=0;
async function databaseView(audit){
 if(!state.account?.admin)return;
 $('#editor').hidden=audit;$('#auditPanel').hidden=!audit;
 $('#showRecords').className=audit?'secondary-button':'primary-button';
 $('#showAudit').className=audit?'primary-button':'secondary-button';
 try{
  if(!audit){if(!$('#tbl'))await records();return}
  const logs=await api('/api/admin/audit?offset='+auditOffset);
  $('#auditRows').innerHTML=grid(logs.slice(0,50));
  $('#newer').disabled=!auditOffset;$('#older').disabled=logs.length<=50;
 }catch(e){toast(e.message)}
}
$('#showRecords').onclick=()=>databaseView(false);
$('#showAudit').onclick=$('#auditRefresh').onclick=()=>{auditOffset=0;databaseView(true)};
$('#newer').onclick=()=>{auditOffset=Math.max(0,auditOffset-50);databaseView(true)};
$('#older').onclick=()=>{auditOffset+=50;databaseView(true)};
