'use strict';
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const { test } = require('node:test');
const root = path.resolve(__dirname, '../..');
const read = (file) => fs.readFileSync(path.join(root, file), 'utf8');

test('public landing exposes withdrawal beside the app-opening button', () => {
  const landing = read('web/index.html');
  const appButton = landing.indexOf('id="filalog-open-button"');
  const withdrawalLink = landing.indexOf('class="filalog-withdrawal-link" href="/withdrawal/"');
  const featureSection = landing.indexOf('class="filalog-legal-nav"');
  assert.ok(appButton >= 0);
  assert.ok(withdrawalLink > appButton && withdrawalLink < featureSection);
  assert.match(landing, /href="\/withdrawal\/" data-static-link>Vertrag widerrufen \/ Withdraw from contract<\/a>/);
});

for (const language of ['de', 'en']) {
  test(`withdrawal choices precede notice and use session-free provider URLs (${language})`, () => {
    const page = read('web/withdrawal/index.html');
    const arb = JSON.parse(read(`lib/l10n/app_${language}.arb`));
    const section = page.match(new RegExp(String.raw`<section id="content-${language}"[^>]*>([\s\S]*?)</section>`))?.[1];
    assert.ok(section);
    const panel = section.match(/<div class="withdrawal-access">([\s\S]*?)<\/div>/)?.[1];
    assert.ok(panel);
    assert.ok(section.indexOf(panel) < section.indexOf(`<h2>${arb.withdrawalExerciseTitle}</h2>`));
    assert.ok(panel.includes(`<h2>${arb.withdrawalAccessAction}</h2>`));
    const targets = [...panel.matchAll(/href="([^"]+)"/g)].map((match) => match[1].replaceAll('&amp;', '&'));
    assert.deepEqual(targets, [
      'https://customer-portal.paddle.com/cpl_01m1czw1hmjh7vwj8q9vfcfek8',
      `https://support.google.com/googleplay/contact/withdrawal_form?ctx=7659581&hl=${language}`,
      `https://support.google.com/googleplay/answer/15576634?hl=${language}`,
      'mailto:support@filalog.de',
    ]);
    assert.ok(!panel.includes('sjid='));
    assert.ok(!/<form\b|<input\b|<script\b|onclick=/i.test(panel));
  });
}
