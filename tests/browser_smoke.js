const {chromium} = require('playwright');
const fs=require('fs'); const crypto=require('crypto');
(async()=>{
 const browser=await chromium.launch({executablePath:'/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',headless:true,args:['--enable-unsafe-swiftshader','--disable-background-timer-throttling','--disable-backgrounding-occluded-windows']});
 const context=await browser.newContext({viewport:{width:320,height:568},deviceScaleFactor:1,hasTouch:true});
 const page=await context.newPage(); const errors=[]; page.on('pageerror',e=>errors.push(e.message));
 await page.goto((process.env.TIDE_URL || 'http://127.0.0.1:8765/')+'?pw=2');await page.waitForSelector('canvas');
   for(let i=0;i<45;i++){let b=await page.locator('canvas').screenshot();if(b.length>10000)break;await page.waitForTimeout(1000);if(i===44)throw Error('Game did not render in 45 seconds');}
   const out='tests/evidence';fs.mkdirSync(out,{recursive:true});
   async function snap(name){let b=await page.locator('canvas').screenshot({path:`${out}/${process.env.TIDE_EVIDENCE_PREFIX || ''}${name}.png`});let hash=crypto.createHash('sha256').update(b).digest('hex').slice(0,12);console.log(name,b.length,hash);return hash;}
 await snap('mobile-menu');await page.mouse.click(145,420);await page.waitForTimeout(150);await snap('mobile-tutorial');
 await page.mouse.click(145,515);await page.waitForTimeout(150);await snap('mobile-planning');
 await page.mouse.click(40,205);await page.mouse.wheel(0,380);await page.waitForTimeout(150);await snap('mobile-scroll');
 const paths=[[[0,0],[0,1],[1,2]],[[0,1],[1,2],[0,3],[0,5]],[[0,2],[1,0],[0,3],[0,5],[1,2]]];
 let row=0,col=0;
 async function solve(day){for(let i=0;i<paths[day-1].length;i++){
   const [r,c]=paths[day-1][i];await page.keyboard.press(String(i+1));
   await page.keyboard.press(r?'ArrowDown':'ArrowUp');row=r;
   while(col<c){await page.keyboard.press('ArrowRight');col++}while(col>c){await page.keyboard.press('ArrowLeft');col--}
   await page.keyboard.press('Enter');
   if(day===2) {await page.waitForTimeout(80);await snap(`mobile-day2-step${i+1}`)}
  }
  await page.waitForTimeout(100);await snap(`mobile-day${day}-assigned`);
  for(let t=0;t<6;t++)await page.keyboard.press('Space');
  await page.waitForTimeout(200);await snap(`mobile-day${day}-result`);
 }
 await solve(1);
 await page.reload();await page.waitForTimeout(1700);await snap('mobile-saved-menu');
 await page.mouse.click(150,488);col=0;row=0;await page.waitForTimeout(200);await snap('mobile-resumed-day2');
 await solve(2);await page.keyboard.press('Enter');col=0;row=0;await page.waitForTimeout(100);await snap('mobile-day3-start');await solve(3);
 await page.keyboard.press('Enter');await page.waitForTimeout(100);await snap('mobile-restart');
 for(let t=0;t<6;t++)await page.keyboard.press('Space');await page.waitForTimeout(100);await snap('mobile-fail');
 console.log('errors',JSON.stringify(errors));if(errors.length)process.exitCode=1;
 await browser.close();
})().catch(e=>{console.error(e);process.exitCode=1});
