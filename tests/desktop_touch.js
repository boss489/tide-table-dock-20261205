const {chromium}=require('playwright');
const fs=require('fs'),path=require('path'),crypto=require('crypto');
(async()=>{
 const browser=await chromium.launch({headless:true,executablePath:'/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',args:['--enable-webgl','--use-gl=angle','--use-angle=swiftshader']});
 const dir=path.join(__dirname,'evidence');fs.mkdirSync(dir,{recursive:true});
 async function shot(page,name){let file=path.join(dir,name+'.png');await page.locator('canvas').screenshot({path:file});let hash=crypto.createHash('sha256').update(fs.readFileSync(file)).digest('hex').slice(0,12);console.log(name,hash);return hash}
 const desktop=await browser.newContext({viewport:{width:1280,height:720},deviceScaleFactor:1});let p=await desktop.newPage(),errors=[];p.on('pageerror',e=>errors.push(String(e)));
 await p.goto('http://127.0.0.1:8765/?desktop=1');await p.waitForTimeout(1600);
 console.log('desktop canvas',await p.locator('canvas').evaluate(e=>[e.width,e.height,e.getBoundingClientRect().width,e.getBoundingClientRect().height]));
 const d0=await shot(p,'desktop-menu');await p.mouse.click(640,535);await p.waitForTimeout(100);const d1=await shot(p,'desktop-tutorial');await p.mouse.click(640,650);await p.waitForTimeout(100);const d2=await shot(p,'desktop-planning');
 if(new Set([d0,d1,d2]).size!==3)throw Error('Desktop flow did not render three distinct states');
 await p.mouse.move(640,460);await p.mouse.wheel(0,252);await p.waitForTimeout(100);await shot(p,'desktop-chart-scrolled');
 const mobile=await browser.newContext({viewport:{width:320,height:568},deviceScaleFactor:1,hasTouch:true,isMobile:true});let t=await mobile.newPage();t.on('pageerror',e=>errors.push(String(e)));await t.goto('http://127.0.0.1:8765/?touch=1');await t.waitForTimeout(1600);
 let m0=await shot(t,'touch-menu');await t.touchscreen.tap(160,419);await t.waitForTimeout(100);let m1=await shot(t,'touch-tutorial');await t.touchscreen.tap(160,499);await t.waitForTimeout(100);let m2=await shot(t,'touch-planning');
 if(new Set([m0,m1,m2]).size!==3)throw Error('Touch flow did not render three distinct states');
 await t.touchscreen.tap(90,281);await t.touchscreen.tap(72,511);await t.waitForTimeout(100);let m3=await shot(t,'touch-advance');if(m3===m2)throw Error('Touch advance did not work');
 console.log('page errors',JSON.stringify(errors));if(errors.length)throw Error('Page errors');await browser.close();
})().catch(e=>{console.error(e);process.exit(1)});
