'use strict';

const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const { test } = require('node:test');

const root = path.resolve(__dirname, '../..');
const read = (file) => fs.readFileSync(path.join(root, file), 'utf8');

test('public landing exposes cancellation beside app-opening and withdrawal buttons', () => {
  const page = read('web/index.html');
  const app = page.indexOf('id="filalog-open-button"');
  const withdrawal = page.indexOf('class="filalog-withdrawal-link" href="/withdrawal/"');
  const cancellation = page.indexOf('class="filalog-cancellation-link" href="/cancellation/"');
  const footer = page.indexOf('class="filalog-legal-nav"');
  assert.ok(app >= 0 && app < withdrawal && withdrawal < cancellation && cancellation < footer);
  assert.match(page, /href="\/cancellation\/" data-static-link>Abonnement kündigen \/ Cancel subscription<\/a>/);
  assert.match(page.slice(footer), /href="\/cancellation\/" data-static-link/);
});

for (const language of ['de', 'en']) {
  test(`cancellation options and fallback links are public, localized and do not submit a cancellation (${language})`, () => {
    const page = read('web/cancellation/index.html');
    const section = page.match(new RegExp(String.raw`<section id="${language}" lang="${language}">([\s\S]*?)</section>`))?.[1];
    assert.ok(section);
    const targets = [...section.matchAll(/href="([^"]+)"/g)].map((match) => match[1]);
    assert.deepEqual(targets, [
      'https://customer-portal.paddle.com/cpl_01m1czw1hmjh7vwj8q9vfcfek8',
      'https://paddle.net/contact',
      'https://play.google.com/store/account/subscriptions',
      `https://support.google.com/googleplay/answer/7018481?hl=${language}`,
      `/withdrawal/?lang=${language}`,
      'mailto:support@filalog.de',
    ]);
    assert.equal([...section.matchAll(/class="action"/g)].length, 2);
    assert.ok(!/<form\b|<input\b|<script\b|onclick=/i.test(section));
    assert.match(section, language === 'de' ? /Das Öffnen eines Links ist noch keine Kündigung/ : /Opening a link does not submit a cancellation/);
    assert.match(section, language === 'de' ? /Kontolöschung oder Deinstallation allein beendet dein Abonnement nicht/ : /Deleting your account or uninstalling the app alone does not cancel your subscription/);
  });
}
