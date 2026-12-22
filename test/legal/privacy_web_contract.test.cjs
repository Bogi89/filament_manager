'use strict';

const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const { test } = require('node:test');
const { URLSearchParams } = require('node:url');

const root = path.resolve(__dirname, '../..');
const read = (file) => fs.readFileSync(path.join(root, file), 'utf8');
const html = read('web/privacy/index.html');
const dart = read('lib/legal/privacy_policy_page.dart');
const escapeHtml = (value) => value
  .replaceAll('&', '&amp;')
  .replaceAll('<', '&lt;')
  .replaceAll('>', '&gt;')
  .replaceAll('"', '&quot;')
  .replaceAll("'", '&#x27;');

for (const language of ['de', 'en']) {
  test(`all privacy texts agree across Flutter and static web, with public legal and provider links (${language})`, () => {
    const arb = JSON.parse(read(`lib/l10n/app_${language}.arb`));
    const section = html.match(
      new RegExp(`<section id="content-${language}" lang="${language}">([\\s\\S]*?)</section>`),
    )?.[1];
    assert.ok(section);
    const keys = [...dart.matchAll(/l10n\.(privacyPolicy\w*)/g)].map((match) => match[1]);
    const arbKeys = Object.keys(arb).filter((key) => key.startsWith('privacyPolicy'));
    assert.equal(new Set(keys).size, keys.length, 'duplicate privacy reference');
    assert.deepEqual([...keys].sort(), arbKeys.sort());
    assert.match(section, /18\.12\.2026/);
    assert.ok(dart.includes("lastUpdated: l10n.privacyPolicyUpdated"));
    assert.ok(section.includes(arb.privacyPolicyUpdated));
    assert.deepEqual(
      [...section.matchAll(/<(h1|h2|h3|p)>([\s\S]*?)<\/\1>/g)]
        .map((match) => match[2]),
      keys.filter((key) => key !== "privacyPolicyUpdated").map((key) => escapeHtml(arb[key])),
      'all privacy text must match in the same order',
    );
    assert.deepEqual(
      [...section.matchAll(/href="([^"]+)"/g)].map((match) => match[1]),
      [
        '/',
        `/terms/?lang=${language}`,
        `/premium/?lang=${language}`,
        `/cancellation/?lang=${language}`,
        `/withdrawal/?lang=${language}`,
        '/delete-account/',
        'mailto:support@filalog.de',
        'https://firebase.google.com/support/privacy',
        `https://policies.google.com/privacy?hl=${language}`,
        'https://www.paddle.com/legal/privacy',
        'https://www.strato.de/datenschutz/',
        'https://www.ldi.nrw.de/',
      ],
    );
    assert.ok(!/<form\b|<input\b|<script\b/i.test(section));
  });
}

function runLanguageScript({ search, saved, locale, blocked }) {
  const script = html.match(/<script>([\s\S]*?)<\/script>/)?.[1];
  assert.ok(script);
  const elements = Object.fromEntries(
    ['content-de', 'content-en', 'language-de', 'language-en'].map((id) => [
      id,
      {
        hidden: false,
        attributes: {},
        setAttribute(name, value) { this.attributes[name] = value; },
      },
    ]),
  );
  const document = {
    documentElement: { lang: 'de' },
    getElementById: (id) => elements[id],
  };
  let stored = saved;
  const localStorage = {
    getItem(key) {
      assert.equal(key, 'filalog-language');
      if (blocked) throw new Error('Storage disabled');
      return stored;
    },
    setItem(key, value) {
      assert.equal(key, 'filalog-language');
      if (blocked) throw new Error('Storage disabled');
      stored = value;
    },
  };
  const context = vm.createContext({
    document, localStorage, navigator: { language: locale },
    location: { search }, URLSearchParams,
  });
  vm.runInContext(script, context);
  return {
    document, elements,
    show: (language) => context.showLanguage(language),
    stored: () => stored,
  };
}

function assertLanguage(page, language) {
  assert.equal(page.document.documentElement.lang, language);
  assert.equal(page.elements['content-de'].hidden, language !== 'de');
  assert.equal(page.elements['content-en'].hidden, language !== 'en');
  assert.equal(page.elements['language-de'].attributes['aria-pressed'], String(language === 'de'));
  assert.equal(page.elements['language-en'].attributes['aria-pressed'], String(language === 'en'));
}

test('privacy text remains readable and language can be selected without a storage dependency', () => {
  const explicit = runLanguageScript({ search: '?lang=en', saved: 'de', locale: 'de-DE' });
  assertLanguage(explicit, 'en');
  assert.equal(explicit.stored(), 'de');
  explicit.show('de');
  assertLanguage(explicit, 'de');
  assert.equal(explicit.stored(), 'de');
  const blocked = runLanguageScript({
    search: '?lang=invalid', saved: 'invalid', locale: 'en-US', blocked: true,
  });
  assertLanguage(blocked, 'en');
  blocked.show('de');
  assertLanguage(blocked, 'de');
  assert.match(html, /<section id="content-de" lang="de">/);
  assert.match(html, /<section id="content-en" lang="en">/);
});
