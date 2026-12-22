'use strict';

const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const { test } = require('node:test');
const { URLSearchParams } = require('node:url');
const root = path.resolve(__dirname, '../..');
const read = (file) => fs.readFileSync(path.join(root, file), 'utf8');
const escapeHtml = (value) => value
  .replaceAll('&', '&amp;')
  .replaceAll('<', '&lt;')
  .replaceAll('>', '&gt;')
  .replaceAll('"', '&quot;')
  .replaceAll("'", '&#x27;');
const pages = [
  {
    route: 'imprint',
    dart: 'lib/legal/imprint_page.dart',
    lookup: /localizations\.(imprint\w*)/g,
    other: 'consumer',
  },
  {
    route: 'consumer',
    dart: 'lib/legal/consumer_information_page.dart',
    lookup: /l10n\.(consumer\w*|imprint\w*)/g,
    other: 'imprint',
  },
];

for (const page of pages) {
  for (const language of ['de', 'en']) {
    test(`${page.route}: public ${language} text matches the Flutter legal source`, () => {
      const html = read(`web/${page.route}/index.html`);
      const section = html.match(new RegExp(
        `<section id="content-${language}" lang="${language}">([\\s\\S]*?)</section>`,
      ))?.[1];
      assert.ok(section);
      const arb = JSON.parse(read(`lib/l10n/app_${language}.arb`));
      const dart = read(page.dart);
      const keys = [...dart.matchAll(page.lookup)].map((match) => match[1]);
      assert.ok(keys.length > 10);
      const expected = keys.filter((key) => key !== 'imprintUpdated').map((key) => {
        assert.equal(typeof arb[key], 'string', key);
        return escapeHtml(arb[key]);
      });
      assert.deepEqual(
        [...section.matchAll(/<(h1|h2|h3|p)>([\s\S]*?)<\/\1>/g)].map((m) => m[2]),
        expected,
      );
      const date = page.route === 'imprint'
        ? arb.imprintUpdated : dart.match(/lastUpdated: '([^']+)'/)?.[1];
      assert.ok(date && section.includes(`<p class="updated">${language === 'de' ? 'Stand: ' : 'Last updated: '}${date}</p>`));
      const links = [...section.matchAll(/href="([^"]+)"/g)].map((m) => m[1]);
      assert.deepEqual(links.slice(0, 10), [
        '/', `/${page.other}/?lang=${language}`, `/terms/?lang=${language}`,
        `/privacy/?lang=${language}`, `/premium/?lang=${language}`,
        `/cancellation/?lang=${language}`, `/withdrawal/?lang=${language}`,
        `/refund/?lang=${language}`, '/delete-account/', 'mailto:support@filalog.de',
      ]);
      if (page.route === 'consumer') {
        assert.deepEqual(links.slice(10), [
          'https://www.paddle.com/legal/buyer-terms',
          'https://www.paddle.com/legal/refund-policy',
          `https://play.google.com/intl/ALL_${language}/about/play-terms/`,
        ]);
      } else {
        assert.equal(links.length, 10);
      }
      assert.doesNotMatch(html, /<script\b[^>]*\bsrc\s*=|<form\b|<input\b|<iframe\b/i);
      assert.doesNotMatch(html, /(?:ec\.europa\.eu\/consumers\/odr|web\/withdrawal\/form|\/api\/withdrawal)/i);
    });
  }
}

test('landing exposes all public legal destinations without app launch or login', () => {
  const html = read('web/index.html');
  const nav = html.match(/<nav\s+class="filalog-legal-nav"[\s\S]*?<\/nav>/)?.[0];
  assert.ok(nav);
  for (const route of ['imprint', 'consumer', 'premium', 'cancellation', 'terms', 'privacy', 'refund', 'withdrawal', 'delete-account']) {
    assert.ok(nav.includes(`href="/${route}/" data-static-link`), route);
    assert.ok(fs.existsSync(path.join(root, 'web', route, 'index.html')), route);
  }
  assert.doesNotMatch(nav, /onclick=|<button\b|<form\b/);
  const app = html.indexOf('id="filalog-open-button"');
  const withdrawal = html.indexOf('class="filalog-withdrawal-link" href="/withdrawal/"');
  const cancellation = html.indexOf('class="filalog-cancellation-link" href="/cancellation/"');
  assert.ok(app >= 0 && app < withdrawal && withdrawal < cancellation && cancellation < html.indexOf(nav));
});

test('both new pages retain content and working language selection when browser storage is blocked', () => {
  for (const page of pages) {
    const html = read(`web/${page.route}/index.html`);
    const script = html.match(/<script>([\s\S]*?)<\/script>/)?.[1];
    assert.ok(script);
    const elements = Object.fromEntries(['content-de', 'content-en', 'language-de', 'language-en'].map((id) => [id, {
      hidden: false,
      attributes: {},
      setAttribute(name, value) { this.attributes[name] = value; },
    }]));
    for (const language of ['de', 'en']) {
      assert.ok(html.includes(`<section id="content-${language}" lang="${language}">`));
    }
    const ctx = vm.createContext({
      document: { documentElement: { lang: 'de' }, getElementById: (id) => elements[id] },
      localStorage: {
        getItem() { throw new Error('Storage disabled'); },
        setItem() { throw new Error('Storage disabled'); },
      },
      navigator: { language: 'de-DE' },
      location: { search: '?lang=en' },
      URLSearchParams,
    });
    vm.runInContext(script, ctx);
    assert.equal(ctx.document.documentElement.lang, 'en');
    assert.equal(elements['content-en'].hidden, false);
    assert.equal(elements['content-de'].hidden, true);
    ctx.showLanguage('de');
    assert.equal(ctx.document.documentElement.lang, 'de');
    assert.equal(elements['content-de'].hidden, false);
    assert.equal(elements['content-en'].hidden, true);
    assert.equal(elements['language-de'].attributes['aria-pressed'], 'true');
  }
});
