const puppeteer = require('puppeteer-core');

const CHROME_PATH = '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome';
const URL = 'http://localhost:8934';

function buildSave(overrides) {
  const mineIds = ["dirt","gravel","stone","sand","clay","granite","coal","copper","iron","redstone","lapis","gold","amethyst","emerald","diamond","netherrack","quartz","glowstone","nethergold","blackstone","magma","obsidian","enderpearl","chorus","netherite"];
  const unlockedMines = {};
  mineIds.forEach(id => unlockedMines[id] = true);
  const base = {
    credits: 48200000, diamonds: 41, xp: 4280, level: 24, premium: false, offlineCapHours: 2,
    cores: 156, rebirths: 3, totalEarned: 8400000000,
    counts: { diamond_gen1: 45, diamond_gen2: 22, diamond_gen3: 8 },
    coreUpgrades: { globalMult: 4, startBoost: 2, diamondLuck: 3 },
    multiplierLevels: { clickMult: 6, cpsMult: 5 },
    unlockedMines: unlockedMines,
    activeMine: "diamond",
    lastSave: Date.now(),
    lifetimeKg: 8400000000, lifetimeClicks: 15400, lifetimeDiamonds: 210, playtimeMs: 18000000,
    firstPlayedAt: Date.now() - 30*86400000, highestLevel: 24, highestMineId: "netherite"
  };
  return Object.assign(base, overrides);
}

async function seedAndScreenshot(page, save, filename, afterLoad) {
  await page.goto(URL, { waitUntil: 'networkidle0' });
  await page.evaluate((saveData) => {
    localStorage.setItem('neonIdleSave', JSON.stringify(saveData));
    localStorage.setItem = function(){};
  }, save);
  await page.reload({ waitUntil: 'networkidle0' });
  await new Promise(r => setTimeout(r, 300));
  await page.evaluate(() => {
    var btn = document.getElementById('farmSummaryOkBtn');
    if (btn) btn.click();
  });
  await new Promise(r => setTimeout(r, 300));
  if (afterLoad) await afterLoad(page);
  await new Promise(r => setTimeout(r, 400));
  await page.evaluate(() => {
    var c = document.getElementById('toastContainer');
    if (c) c.innerHTML = '';
  });
  await page.screenshot({ path: filename });
  console.log('saved', filename);
}

(async () => {
  const browser = await puppeteer.launch({
    executablePath: CHROME_PATH,
    headless: 'new',
    defaultViewport: { width: 1179, height: 2556 }
  });
  const page = await browser.newPage();

  await seedAndScreenshot(page, buildSave({ activeMine: 'diamond' }), 'shot1_hero.png');

  await seedAndScreenshot(page, buildSave({ activeMine: 'emerald' }), 'shot2_shop.png', async (page) => {
    await page.evaluate(() => { document.getElementById('menuToggleBtn').click(); });
    await new Promise(r => setTimeout(r, 200));
    await page.evaluate(() => { document.getElementById('openShopBtn').click(); });
    await new Promise(r => setTimeout(r, 200));
    await page.evaluate(() => { document.querySelector('[data-qty="max"]').click(); });
  });

  await seedAndScreenshot(page, buildSave({ activeMine: 'netherite' }), 'shot3_rebirth.png', async (page) => {
    await page.evaluate(() => { document.getElementById('menuToggleBtn').click(); });
    await new Promise(r => setTimeout(r, 200));
    await page.evaluate(() => { document.getElementById('openRebirthBtn').click(); });
  });

  await seedAndScreenshot(page, buildSave({ activeMine: 'amethyst' }), 'shot4_stats.png', async (page) => {
    await page.evaluate(() => { document.getElementById('menuToggleBtn').click(); });
    await new Promise(r => setTimeout(r, 200));
    await page.evaluate(() => { document.getElementById('openStatsBtn').click(); });
  });

  await browser.close();
})();
