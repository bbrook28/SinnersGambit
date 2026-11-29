// Renders docs/layout-mock/mock.html: one PNG a phone (393 x 852 pt at 2.75x, the 1080-wide screenshots' scale).
// node tools/render_mock.js  ->  docs/layout-mock/<id>.png
const { chromium } = require('playwright');
const path = require('path');
(async () => {
  const dir = path.join(__dirname, '..', 'docs', 'layout-mock');
  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width: 2900, height: 1000 }, deviceScaleFactor: 2.75 });
  await page.goto('file://' + path.join(dir, 'mock.html'));
  await page.evaluate(() => document.fonts.ready);
  await page.waitForTimeout(300);
  for (const id of await page.$$eval('.phone', els => els.map(e => e.id))) {
    await (await page.$('#' + id)).screenshot({ path: path.join(dir, id + '.png') });
    console.log('mock', id);
  }
  await browser.close();
})();
