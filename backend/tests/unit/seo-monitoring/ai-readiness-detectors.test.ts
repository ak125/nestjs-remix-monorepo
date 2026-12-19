import {
  detectExtractableTldr,
  detectFaqSchema,
  detectVisibleSources,
} from '../../../src/modules/seo-monitoring/helpers/ai-readiness-detectors';

describe('detectExtractableTldr', () => {
  it('returns 1 when first <p> has 50-200 chars of substantive text', () => {
    const html =
      '<html><body><h1>Symptôme</h1><p>La fumée noire au démarrage indique souvent un encrassement de la vanne EGR sur Clio 1.5 dCi.</p></body></html>';
    expect(detectExtractableTldr(html)).toBe(1);
  });
  it('returns 0 when no <p> in first 1000 chars', () => {
    const html =
      '<html><body><h1>Symptôme</h1><div>Texte sans paragraphe.</div></body></html>';
    expect(detectExtractableTldr(html)).toBe(0);
  });
  it('returns 0 when first <p> is too short (<50 chars)', () => {
    expect(
      detectExtractableTldr('<html><body><p>Trop court.</p></body></html>'),
    ).toBe(0);
  });
  it('returns 0 when first <p> is too long (>200 chars)', () => {
    const long = 'a'.repeat(250);
    expect(detectExtractableTldr(`<p>${long}</p>`)).toBe(0);
  });
  it.each([
    [49, 0],
    [50, 1],
    [200, 1],
    [201, 0],
  ])('applies the 50-200 bounds inclusively: %i chars → %i', (n, expected) => {
    expect(detectExtractableTldr(`<p>${'a'.repeat(n)}</p>`)).toBe(expected);
  });
  it.each([
    ['empty HTML', ''],
    ['an empty <p>', '<p></p>'],
    ['a <p> holding only tags and spaces', `<p> <b> </b>${' '.repeat(80)}</p>`],
    ['an unclosed <p>', `<p>${'a'.repeat(80)}`],
  ])('returns 0 on %s', (_label, html) => {
    expect(detectExtractableTldr(html)).toBe(0);
  });
  it('measures the text once nested tags and outer spaces are removed', () => {
    const wrap = (n: number) =>
      `<P class="intro">\n  <strong title="${'t'.repeat(60)}">${'a'.repeat(n - 1)}</strong>a\n  </P>`;
    expect(detectExtractableTldr(wrap(49))).toBe(0);
    expect(detectExtractableTldr(wrap(50))).toBe(1);
    expect(detectExtractableTldr(wrap(200))).toBe(1);
  });
  it('strips malformed nested tags without throwing', () => {
    // '<<b>b>' leaves 'b>' : 48 + 2 = 50 chars.
    expect(detectExtractableTldr(`<p><<b>b>${'a'.repeat(48)}</p>`)).toBe(1);
    expect(detectExtractableTldr(`<p><<b>b>${'a'.repeat(47)}</p>`)).toBe(0);
  });
  it("keeps a lone '<' and what follows it in the measured text", () => {
    expect(detectExtractableTldr(`<p>${'a'.repeat(45)} < 5mm</p>`)).toBe(1);
  });
  it('only looks at the first <p>', () => {
    const good = `<p>${'a'.repeat(80)}</p>`;
    expect(detectExtractableTldr(`<p>court</p>${good}`)).toBe(0);
    expect(detectExtractableTldr(`<p></p>${good}`)).toBe(0);
    expect(detectExtractableTldr(`${good}<p>court</p>`)).toBe(1);
  });
  it('requires </p> to end within the first 1000 chars', () => {
    const p = `<p>${'a'.repeat(80)}</p>`;
    expect(detectExtractableTldr(' '.repeat(1000 - p.length) + p)).toBe(1);
    expect(detectExtractableTldr(' '.repeat(1001 - p.length) + p)).toBe(0);
  });
});

describe('detectFaqSchema', () => {
  const FAQ = '{"@type":"FAQPage"}';
  const ld = (body: string) =>
    `<script type="application/ld+json">${body}</script>`;

  it('returns 1 when JSON-LD FAQPage is present', () => {
    const html = `<script type="application/ld+json">${JSON.stringify({ '@type': 'FAQPage', mainEntity: [{ '@type': 'Question' }] })}</script>`;
    expect(detectFaqSchema(html)).toBe(1);
  });
  it('returns 0 when JSON-LD is present but not FAQPage', () => {
    const html = `<script type="application/ld+json">${JSON.stringify({ '@type': 'Product' })}</script>`;
    expect(detectFaqSchema(html)).toBe(0);
  });
  it('returns 0 when no JSON-LD at all', () => {
    expect(detectFaqSchema('<p>nothing</p>')).toBe(0);
  });
  it('returns 1 when @graph contains FAQPage', () => {
    const html = `<script type="application/ld+json">${JSON.stringify({ '@graph': [{ '@type': 'WebPage' }, { '@type': 'FAQPage' }] })}</script>`;
    expect(detectFaqSchema(html)).toBe(1);
  });
  it('does not throw when JSON-LD is invalid (returns 0)', () => {
    expect(
      detectFaqSchema(
        '<script type="application/ld+json">{invalid json</script>',
      ),
    ).toBe(0);
  });
  it.each([
    ['empty HTML', ''],
    ['an empty JSON-LD script', ld('')],
    ['a blank JSON-LD script', ld(' \n ')],
    ['a null JSON-LD value', ld('null')],
    ['a scalar JSON-LD value', ld('"FAQPage"')],
    ['an empty @graph', ld('{"@graph":[]}')],
    ['an unclosed script', '<script type="application/ld+json">' + FAQ],
    ['another script type', `<script type="text/javascript">${FAQ}</script>`],
  ])('returns 0 on %s', (_label, html) => {
    expect(detectFaqSchema(html)).toBe(0);
  });
  it.each([
    ['an empty script', ld('')],
    ['an invalid script', ld('{invalid json')],
    ['a non-FAQ script', ld('{"@type":"Product"}')],
  ])('keeps scanning after %s', (_label, first) => {
    expect(detectFaqSchema(first + ld(FAQ))).toBe(1);
  });
  it('accepts a root array, single quotes, extra attributes and spaces', () => {
    expect(
      detectFaqSchema(
        `<SCRIPT id='x' type='application/ld+json' defer>\n [{"@type":"WebPage"}, ${FAQ}] \n</SCRIPT>`,
      ),
    ).toBe(1);
  });
});

describe('detectVisibleSources', () => {
  it('returns 1 when ≥1 external <a> outside nav/footer', () => {
    const html =
      '<html><body><a href="https://www.constructeurs.fr/clio">source constructeur</a></body></html>';
    expect(detectVisibleSources(html, 'www.automecanik.com')).toBe(1);
  });
  it('returns 0 when all <a> are internal (same hostname)', () => {
    const html =
      '<a href="/pieces/freinage">interne</a><a href="https://www.automecanik.com/aide">aussi interne</a>';
    expect(detectVisibleSources(html, 'www.automecanik.com')).toBe(0);
  });
  it('returns 0 when external <a> are in <nav> or <footer>', () => {
    const html =
      '<nav><a href="https://twitter.com/x">tweet</a></nav><footer><a href="https://facebook.com">fb</a></footer>';
    expect(detectVisibleSources(html, 'www.automecanik.com')).toBe(0);
  });
  it.each([
    ['empty HTML', ''],
    ['an empty href', '<a href="">x</a>'],
    ['a link without href', '<a name="x">x</a>'],
    ['an anchor', '<a href="#faq">x</a>'],
    ['a relative path', '<a href="pieces/freinage">x</a>'],
    ['a malformed URL', '<a href="https://">x</a>'],
    ['a URL without hostname', '<a href="mailto:contact@example.test">x</a>'],
    [
      'the own hostname in upper case',
      '<a href="HTTPS://WWW.AUTOMECANIK.COM/">x</a>',
    ],
    [
      'external links in upper-case <NAV> and <FOOTER>',
      '<NAV id="n">\n<a href="https://example.test">x</a>\n</NAV><FOOTER>\n<a href="https://example.test">x</a>\n</FOOTER>',
    ],
  ])('returns 0 on %s', (_label, html) => {
    expect(detectVisibleSources(html, 'www.automecanik.com')).toBe(0);
  });
  it.each([
    ['an empty href', '<a href="">x</a>'],
    ['an anchor', '<a href="#faq">x</a>'],
    ['an internal path', '<a href="/pieces">x</a>'],
    ['a malformed URL', '<a href="https://">x</a>'],
    ['an own absolute link', '<a href="https://www.automecanik.com/">x</a>'],
    ['a stripped <nav>', '<NAV id="n">\n<a href="/x">x</a>\n</NAV>'],
  ])('keeps scanning after %s', (_label, first) => {
    const external = "<A class='s' href='https://example.test/doc'>source</A>";
    expect(detectVisibleSources(first + external, 'www.automecanik.com')).toBe(
      1,
    );
  });
  it('compares full hostnames: a sibling subdomain is external', () => {
    expect(
      detectVisibleSources(
        '<a href="https://blog.automecanik.com/x">x</a>',
        'www.automecanik.com',
      ),
    ).toBe(1);
  });
  it('strips each <nav> and <footer> up to its own closing tag', () => {
    const link = '<a href="https://example.test">x</a>';
    expect(
      detectVisibleSources(
        `<nav>${link}</nav><nav>${link}</nav><footer>${link}</footer><footer>${link}</footer>`,
        'www.automecanik.com',
      ),
    ).toBe(0);
    expect(
      detectVisibleSources(
        `<nav></nav><footer></footer>${link}<nav></nav><footer></footer>`,
        'www.automecanik.com',
      ),
    ).toBe(1);
  });
});
