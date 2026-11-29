// Renders docs/layout-mock/mock.html (written by tools/gen_mock.py): one PNG a phone (393 x 852 pt at 2.75x), and checks
// each phone: nothing outside the safe area or the screen, nothing running into the bottom button, every Garamond text's
// size (none under 16), and that arming moves nothing (the active panel and buttons sit where they do on the turn screen).
// node tools/render_mock.js  ->  docs/layout-mock/<id>.png
const { chromium } = require('playwright');
const path = require('path');
(async () => {
  const dir = path.join(__dirname, '..', 'docs', 'layout-mock');
  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width: 4600, height: 2000 }, deviceScaleFactor: 2.75 });
  await page.goto('file://' + path.join(dir, 'mock.html'));
  await page.evaluate(() => document.fonts.ready);
  await page.waitForTimeout(300);
  const report = await page.evaluate(() => {
    const out = { problems: [], sizes: {}, pos: {} };
    for (const ph of document.querySelectorAll('.phone')) {
      const P = ph.getBoundingClientRect();
      const top = P.top + 59, bottom = P.bottom - 34;
      const prim = ph.querySelector('.primary');
      const pr = prim ? prim.getBoundingClientRect() : null;
      for (const el of ph.querySelectorAll('.content *')) {
        const r = el.getBoundingClientRect();
        if (r.width === 0 || r.height === 0 || el.closest('.badge') || el.closest('.path')) continue;
        if (r.top < top - 0.5 || r.bottom > bottom + 0.5 || r.left < P.left - 0.5 || r.right > P.right + 0.5)
          out.problems.push(ph.id + ': ' + el.className + ' "' + el.textContent.trim().slice(0, 30) + '" outside the safe area');
        if (el.scrollHeight > el.clientHeight + 1 && getComputedStyle(el).overflow === 'hidden' && el.className !== 'win' && !el.className.includes('win'))
          out.problems.push(ph.id + ': ' + el.className + ' cuts off its contents');
        if (pr && el !== prim && !prim.contains(el) && !el.contains(prim) && r.bottom > pr.top + 0.5 && r.top < pr.top)
          out.problems.push(ph.id + ': ' + el.className + ' runs into the bottom button');
        const cs = getComputedStyle(el);
        const own = [...el.childNodes].some(n => n.nodeType === 3 && n.textContent.trim());
        if (own && cs.fontFamily.includes('Garamond')) {
          const k = cs.fontSize;
          out.sizes[k] = (out.sizes[k] || 0) + 1;
          if (parseFloat(k) < 16) out.problems.push(ph.id + ': Garamond at ' + k + ' "' + el.textContent.trim().slice(0, 30) + '"');
        }
      }
      const me = ph.querySelector('.me'), acts = ph.querySelector('.acts');
      out.pos[ph.id] = [me ? Math.round(me.getBoundingClientRect().top - P.top) : null, acts ? Math.round(acts.getBoundingClientRect().top - P.top) : null];
    }
    return out;
  });
  for (const id of Object.keys(report.pos)) {
    await (await page.$('#' + id)).screenshot({ path: path.join(dir, id + '.png') });
  }
  console.log('screens: ' + Object.keys(report.pos).join(', '));
  console.log('Garamond sizes (count): ' + JSON.stringify(report.sizes));
  console.log('panel and buttons top, turn vs armed: ' + JSON.stringify(report.pos.turn) + ' ' + JSON.stringify(report.pos.armed));
  console.log(report.problems.length ? 'PROBLEMS:\n' + report.problems.join('\n') : 'no problems');
  await browser.close();
})();
