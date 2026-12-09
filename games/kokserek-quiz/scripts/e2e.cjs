const { chromium } = require('playwright');
const Q = require(require('path').join(__dirname, '../src/data/questions.json'));
const OUT = require('os').tmpdir() + '/';
const URL = 'http://localhost:4173/';
const errors = [];
const assert = (c, m) => { if (!c) throw new Error('ASSERT: ' + m); console.log('ok -', m); };

(async () => {
  const b = await chromium.launch();
  const ctx = await b.newContext({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 1, hasTouch: true, isMobile: true });
  const p = await ctx.newPage();
  p.on('console', m => { if (m.type() === 'error' || m.type() === 'warning') errors.push(m.text()); });
  p.on('pageerror', e => errors.push('pageerror ' + e.message));
  
  await p.goto(URL);
  await p.waitForTimeout(2500);
  await p.screenshot({ path: OUT + 'm1_home.png', fullPage: true });
  await p.getByRole('button', { name: 'Ойынды бастау' }).click();
  await p.waitForTimeout(1500);
  await p.screenshot({ path: OUT + 'm2_groups.png', fullPage: true });

  // --- timer off, group 1 all correct => exact 750
  await p.getByRole('radio', { name: 'Өшірулі' }).click();
  const startGroup = async (n) => { await p.locator('article').nth(n - 1).getByRole('button').click(); await p.waitForTimeout(1200); };
  const opt = (i) => p.getByRole('group', { name: 'Жауап нұсқалары' }).getByRole('button').nth(i);
  const playGroup = async (g, pick, shotPrefix) => {
    for (let k = 0; k < 5; k++) {
      const q = Q[g - 1][k];
      const all = await p.locator('h2').allInnerTexts(); if (all.length !== 1) console.log('h2s', all); const txt = all[all.length-1];
      assert(txt === q.text, `G${g}Q${k + 1} text matches DOCX`);
      for (let i = 0; i < 3; i++) {
        const t = await opt(i).innerText();
        assert(t.replace(/\s+/g, ' ').trim().endsWith(q.options[i]), `G${g}Q${k + 1} option ${i} matches`);
      }
      const choice = pick(q);
      await opt(choice).click();
      await p.waitForTimeout(700);
      const fb = choice === q.correct ? 'Дұрыс!' : 'Қате жауап';
      assert(await p.getByText(fb, { exact: true }).isVisible(), `G${g}Q${k + 1} feedback "${fb}"`);
      assert(await opt(0).isDisabled() && await opt(1).isDisabled() && await opt(2).isDisabled(), 'options locked after answer');
      if (shotPrefix && k === 3) await p.screenshot({ path: OUT + shotPrefix + '_q4_answered.png', fullPage: true });
      await p.getByRole('button', { name: k === 4 ? 'Нәтижені көру' : 'Келесі сұрақ' }).click();
      await p.waitForTimeout(900);
    }
    await p.waitForTimeout(2500);
  };
  await startGroup(1);
  await p.screenshot({ path: OUT + 'm3_game_q1.png', fullPage: true });
  await playGroup(1, q => q.correct, 'm4_g1');
  await p.screenshot({ path: OUT + 'm5_results_g1.png', fullPage: true });
  const body = await p.locator('body').innerText();
  assert(body.includes('750'), 'G1 all-correct, timer off => 750 points');
  assert(body.includes('100%'), 'G1 100%');

  // replay button returns to same group, Q1
  await p.getByRole('button', { name: 'Қайта ойнау' }).click();
  await p.waitForTimeout(1200);
  assert((await p.locator('h2').innerText()) === Q[0][0].text, 'Replay restarts group 1 at Q1');
  // exit modal
  await p.getByRole('button', { name: 'Ойыннан шығу' }).click();
  await p.waitForTimeout(500);
  await p.screenshot({ path: OUT + 'm6_exit_modal.png' });
  await p.getByRole('button', { name: 'Шығу', exact: true }).click();
  await p.waitForTimeout(1200);
  assert(await p.getByText('Топты таңдаңыз').isVisible(), 'Exit returns to groups');

  // group 2 all wrong (timer still off) => 0
  await startGroup(2);
  await playGroup(2, q => (q.correct + 1) % 3, 'm7_g2');
  let b2 = await p.locator('body').innerText();
  assert(/\n0\n/.test(b2) && b2.includes('0%'), 'G2 all wrong => 0 points, 0%');
  await p.getByRole('button', { name: 'Топтарға оралу' }).click();
  await p.waitForTimeout(1200);

  // group 3: timer 20 s, mixed + timeout on Q3 + long question shot
  await p.getByRole('radio', { name: '20 с' }).click();
  await startGroup(3);
  await opt(Q[2][0].correct).click(); await p.waitForTimeout(600);
  const sc1 = await p.locator('header').innerText();
  console.log('score after fast correct (20s timer):', sc1.replace(/\n/g, ' | '));
  await p.getByRole('button', { name: 'Келесі сұрақ' }).click(); await p.waitForTimeout(900);
  await p.waitForTimeout(10000); // wait 10s then answer correct => speed bonus ~ 25 + streak 25
  await opt(Q[2][1].correct).click(); await p.waitForTimeout(600);
  console.log('feedback Q2:', (await p.locator('[aria-live]').innerText()).replace(/\n/g, ' | '));
  await p.getByRole('button', { name: 'Келесі сұрақ' }).click(); await p.waitForTimeout(900);
  await p.waitForTimeout(15000);
  await p.screenshot({ path: OUT + 'm8_timer_low.png', fullPage: true });
  await p.waitForTimeout(6000);
  assert(await p.getByText('Уақыт бітті!').isVisible(), 'Timeout after 20 s');
  assert(await opt(0).isDisabled(), 'locked after timeout');
  await p.getByRole('button', { name: 'Келесі сұрақ' }).click(); await p.waitForTimeout(900);
  await p.screenshot({ path: OUT + 'm9_long_question.png', fullPage: true });
  await opt(Q[2][3].correct).click(); await p.waitForTimeout(600);
  await p.getByRole('button', { name: 'Келесі сұрақ' }).click(); await p.waitForTimeout(900);
  await opt((Q[2][4].correct + 1) % 3).click(); await p.waitForTimeout(600);
  await p.screenshot({ path: OUT + 'm10_wrong_reveal.png', fullPage: true });
  await p.getByRole('button', { name: 'Нәтижені көру' }).click(); await p.waitForTimeout(3000);
  await p.screenshot({ path: OUT + 'm11_results_g3.png', fullPage: true });
  console.log('G3 results:', (await p.locator('main').innerText()).replace(/\n/g, ' | '));

  // persistence
  const ls = await p.evaluate(() => localStorage.getItem('kokserek-quiz'));
  console.log('localStorage:', ls);
  await p.reload(); await p.waitForTimeout(2000);
  await p.getByRole('button', { name: 'Ойынды бастау' }).click(); await p.waitForTimeout(1500);
  await p.screenshot({ path: OUT + 'm12_groups_after_reload.png', fullPage: true });
  const g = await p.locator('main').innerText();
  assert((g.match(/Өтті/g) || []).length === 3, '3 groups marked done after reload');
  console.log(JSON.stringify(g.slice(0,600))); assert(/Үздік:\s*750/.test(g), 'best 750 persisted');
  assert(await p.getByRole('radio', { name: '20 с' }).getAttribute('aria-checked') === 'true', 'timer setting persisted');

  // desktop
  const d = await b.newPage({ viewport: { width: 1440, height: 900 } });
  d.on('console', m => { if (m.type() === 'error') errors.push('desk ' + m.text()); });
  await d.goto(URL); await d.waitForTimeout(2500);
  await d.screenshot({ path: OUT + 'd1_home.png' });
  await d.getByRole('button', { name: 'Ойынды бастау' }).click(); await d.waitForTimeout(1200);
  await d.screenshot({ path: OUT + 'd2_groups.png' });
  await d.locator('article').nth(3).getByRole('button').click(); await d.waitForTimeout(1200);
  await d.keyboard.press('2'); await d.waitForTimeout(800);
  await d.screenshot({ path: OUT + 'd3_game.png' });
  await d.keyboard.press('Enter'); await d.waitForTimeout(900);
  assert((await d.locator('h2').innerText()) === Q[3][1].text, 'keyboard: 2 answers, Enter goes next');
  // tablet
  const t = await b.newPage({ viewport: { width: 820, height: 1180 } });
  await t.goto(URL); await t.waitForTimeout(800);
  await t.getByRole('button', { name: 'Ойынды бастау' }).click(); await t.waitForTimeout(1200);
  await t.locator('article').nth(3).getByRole('button').click(); await t.waitForTimeout(1000);
  for (let k=0;k<3;k++){ await t.keyboard.press('1'); await t.waitForTimeout(500); await t.keyboard.press('Enter'); await t.waitForTimeout(800);} 
  await t.screenshot({ path: OUT + 't1_game_long.png' });
  // horizontal overflow check
  for (const pg of [p, d, t]) {
    const ov = await pg.evaluate(() => document.documentElement.scrollWidth - document.documentElement.clientWidth);
    assert(ov <= 0, 'no horizontal overflow at ' + pg.viewportSize().width);
  }
  console.log('CONSOLE ERRORS/WARNINGS:', errors.length ? errors : 'none');
  await b.close();
})().catch(e => { console.error(e); console.log('CONSOLE:', errors); process.exit(1); });
