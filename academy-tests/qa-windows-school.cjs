const assert=require('assert/strict'),{chromium}=require(process.env.PLAYWRIGHT_MODULE||'playwright');
(async()=>{const b=await chromium.launch({headless:true});try{const p=await b.newPage(),errors=[];p.on('pageerror',e=>errors.push(e.message));await p.goto((process.argv[2]||'https://intune-md102-academy.pages.dev/')+'#windows-workplace-school',{waitUntil:'load'});await p.getByRole('heading',{name:'Learn and build a Windows endpoint',exact:true}).waitFor();const config=await p.evaluate(()=>{const e=NorthstarWindowsSchool.exhibit;return [
{serial:e.serial,owner:'Corporate',scope:'Finance-Pilot'},
{upn:e.upn,license:'Approved M365 + Intune',group:'Finance-Users',role:'User',mfa:'Registered'},
{serial:e.serial,mode:'User-driven',join:'Microsoft Entra joined',scope:'Finance-Pilot',mdm:'Finance-Users',esp:'Selected required apps'},
{network:'Online',signin:e.upn,sync:'Sync and inspect'},
{scope:'Finance-Pilot',encryption:'Require encryption',backup:'Microsoft Entra ID',av:'Enabled',fw:'Enabled'},
{package:'FinanceLedger.intunewin',install:e.install,context:'System',arch:'x64',path:e.path,intent:'Required',scope:'Finance-Pilot'},
{compliance:'Require',users:'Finance-Users',exclude:'Emergency access excluded',grant:'MFA AND compliant device',mode:'Report-only'},
{approval:'FIN-CHG-01',mode:'On',resource:'Finance SharePoint'},
{scope:'Finance-Pilot',build:e.build,restart:'Restart in approved window'},
{cause:'Detection rule mismatch',path:e.newPath,scope:'Finance-Pilot',approval:'FIN-CHG-02'},
{signin:'Blocked',sessions:'Revoke and review',grants:'Remove approved obsolete grants',data:'Preserve and hand off',license:'Review and release after approval'},
{custody:'Confirmed',approval:'FIN-CHG-03',action:'Autopilot Reset',verify:'Verify management retained and user data cleared'}]});
const lessons=await p.evaluate(()=>NorthstarWindowsLessons);assert.equal(lessons.length,12);let fields=0,terms=0,checks=0;for(let i=0;i<lessons.length;i++){let l=lessons[i];fields+=l.fields.length;terms+=l.terms.length;let before=await p.evaluate(()=>NorthstarWindowsSchool.replay());assert.equal(before.count,i);for(const field of l.fields){const v={...config[i],[field.key]:field.options?.find(x=>x!==config[i][field.key])||'invalid'};const r=await p.evaluate(({id,v})=>{const m=NorthstarWindowsSchool,p=m.replay();return m.evaluate(id,p.s,v)},{id:l.id,v});assert.equal(r.pass,false,l.id+' '+field.key);assert.deepEqual(r.state,before.s);checks++}
const form=p.locator('form[data-wschool="'+l.id+'"]');await form.waitFor();for(const f of l.fields){let ctl=form.locator('[name="'+f.key+'"]');if(f.options)await ctl.selectOption(config[i][f.key]);else await ctl.fill(config[i][f.key]);}
if(l.id==='apps'){await form.locator('[name=path]').fill('C:\\Wrong.exe');await form.locator('button').click();assert.equal(await p.evaluate(()=>NorthstarWindowsSchool.replay().count),i);assert(await p.getByText('Installer exit code: 0',{exact:false}).count());await form.locator('[name=path]').fill(config[i].path);}
await form.locator('button').click();let after=await p.evaluate(()=>NorthstarWindowsSchool.replay());assert.equal(after.count,i+1);assert.deepEqual(after.s.hr,before.s.hr);
if(l.id==='access'||l.id==='enforce'){let s=await p.evaluate(()=>{let m=NorthstarWindowsSchool;return m.signins(m.replay().s)});assert.equal(s[1].effective,l.id==='access'?'Not enforced':'Blocked by modeled policy');assert.equal(s[2].effective,'Outside this policy')}
}
await p.reload();const end=await p.evaluate(()=>({p:NorthstarWindowsSchool.replay(),audit:MD102MasteryAudit.verify().filter(x=>!x.pass).length}));assert.equal(end.p.count,12);assert.equal(end.p.s.asset.status,'Ready for reassignment');assert(end.p.s.device.enrolled&&end.p.s.user.blocked&&end.p.s.handoff);assert.equal(end.p.s.device.primaryUser,null);assert.equal(end.audit,0);assert.deepEqual(errors,[]);console.log(JSON.stringify({stages:12,fields,terms,invalidFieldTests:checks,reload:true,legacyAuditFailures:end.audit,errors:errors.length}));}finally{await b.close()}})().catch(e=>{console.error(e);process.exitCode=1});
