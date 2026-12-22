'use strict';

const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const { test } = require('node:test');
const { URLSearchParams } = require('node:url');

const root = path.resolve(__dirname, '../..');
const read = (file) => fs.readFileSync(path.join(root, file), 'utf8');
const html = read('web/withdrawal/index.html');

const groups = [
  ["withdrawalAccessAction"],
  [
    "withdrawalExerciseTitle",
    "withdrawalDeclarationTitle",
    "withdrawalElectronicTitle"
  ],
  [
    "withdrawalChannelsTitle",
    "withdrawalPaddleTitle",
    "withdrawalGoogleTitle",
    "withdrawalFilaLogTitle"
  ],
  [
    "withdrawalRightTitle",
    "withdrawalPeriodTitle",
    "withdrawalDeadlineTitle",
    "withdrawalTrialTitle"
  ],
  [
    "withdrawalPremiumTitle",
    "withdrawalDigitalServiceTitle",
    "withdrawalEarlyExpiryTitle",
    "withdrawalDigitalContentTitle"
  ],
  [
    "withdrawalConsequencesTitle",
    "withdrawalRepaymentTitle",
    "withdrawalCompensationTitle",
    "withdrawalAccessTitle"
  ],
  [
    "withdrawalModelSectionTitle",
    "withdrawalModelTitle"
  ],
  [
    "withdrawalInformationTitle",
    "withdrawalPurchaseInfoTitle"
  ]
];

const escapeHtml = (value) => value
  .replaceAll('&', '&amp;')
  .replaceAll('<', '&lt;')
  .replaceAll('>', '&gt;')
  .replaceAll('"', '&quot;')
  .replaceAll("'", '&#x27;');

for (const language of ['de', 'en']) {
  test(`Withdrawal web content matches all ${language} ARB texts and legal links`, () => {
    const arb = JSON.parse(read(`lib/l10n/app_${language}.arb`));
    const section = html.match(
      new RegExp(`<section id="content-${language}"[^>]*>([\\s\\S]*?)</section>`),
    )?.[1];
    assert.ok(section, 'language section missing');
    assert.ok(section.includes(`<h1>${escapeHtml(arb.withdrawal)}</h1>`));
    const headings = [...section.matchAll(/<h[23]>(.*?)<\/h[23]>/g)].map((m) => m[1]);
    assert.deepEqual(headings, groups.flat().map((key) => escapeHtml(arb[key])));
    for (const [, ...rows] of groups) {
      for (const title of rows) {
        const contentKey = title.replace(/Title$/, 'Content');
        assert.equal(typeof arb[contentKey], 'string', contentKey);
        const attr = contentKey === "withdrawalModelContent" ? ' class="model-form"' : '';
        const paragraph = `<p${attr}>${escapeHtml(arb[contentKey])}</p>`;
        assert.ok(section.includes(paragraph), contentKey);
      }
    }
    assert.ok(section.includes('<p class="updated">'));
    assert.ok(section.includes('18.12.2026'));
    const providerLinks = {
      withdrawalPaddleLink: 'https://customer-portal.paddle.com/cpl_01m1czw1hmjh7vwj8q9vfcfek8',
      withdrawalGoogleFormLink: `https://support.google.com/googleplay/contact/withdrawal_form?ctx=7659581&hl=${language}`,
      withdrawalGoogleLink: `https://support.google.com/googleplay/answer/15576634?hl=${language}`,
      withdrawalEmailLink: 'mailto:support@filalog.de',
    };
    for (const [key, url] of Object.entries(providerLinks)) {
      const cls = ['withdrawalPaddleLink', 'withdrawalGoogleFormLink'].includes(key)
        ? 'primary-provider-link' : 'provider-link';
      assert.ok(section.includes(`<a class="${cls}" href="${escapeHtml(url)}">${escapeHtml(arb[key])}</a>`));
    }
    for (const route of ['/', '/premium', '/terms', '/privacy', '/refund']) {
      assert.ok(section.includes(`href="${route}"`), route);
    }
  });
}

function runLanguageScript({ search = '', saved = null, locale = 'de-DE', blocked = false } = {}) {
  const script = html.match(/<script>([\s\S]*?)<\/script>/)?.[1];
  assert.ok(script, 'language script missing');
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
    document,
    localStorage,
    navigator: { language: locale },
    location: { search },
    URLSearchParams,
  });
  vm.runInContext(script, context);
  return {
    document,
    elements,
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

test('explicit language parameter takes priority without overwriting saved preference', () => {
  const page = runLanguageScript({ search: '?lang=en', saved: 'de' });
  assertLanguage(page, 'en');
  assert.equal(page.stored(), 'de');
});

test('saved language is used and explicit language switch is persisted', () => {
  const page = runLanguageScript({ saved: 'en', locale: 'de-DE' });
  assertLanguage(page, 'en');
  page.show('de');
  assertLanguage(page, 'de');
  assert.equal(page.stored(), 'de');
});

test('blocked storage and invalid language preference still permit language switching', () => {
  const page = runLanguageScript({ search: '?lang=invalid', blocked: true, locale: 'en-US' });
  assertLanguage(page, 'en');
  page.show('de');
  assertLanguage(page, 'de');
});
