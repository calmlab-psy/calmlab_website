const assert = require('node:assert/strict');
const fs = require('node:fs');
const test = require('node:test');
const vm = require('node:vm');

class Element {
  constructor() {
    this.listeners = new Map();
    this.style = {};
    this.dataset = {};
    this.disabled = false;
    this.classList = { add() {}, remove() {} };
  }

  addEventListener(type, callback) {
    const listeners = this.listeners.get(type) || [];
    listeners.push(callback);
    this.listeners.set(type, listeners);
  }

  dispatchEvent(event) {
    for (const listener of this.listeners.get(event.type) || []) {
      listener.call(this, event);
    }
    if (event.bubbles && this.parentElement) this.parentElement.dispatchEvent(event);
  }
}

class FixtureEvent {
  constructor(type, options = {}) {
    this.type = type;
    this.bubbles = !!options.bubbles;
  }
}

function createFixture() {
  const document = new Element();
  const window = new Element();
  const root = new Element();
  const row = new Element();
  const fill = new Element();
  const track = new Element();
  const prev = new Element();
  const next = new Element();
  const buttons = ['all', 'lab', 'team', 'papers'].map((filter) => {
    const button = new Element();
    button.dataset.filter = filter;
    return button;
  });
  const cards = ['team', 'team', 'lab', 'lab'].map((category) => {
    const card = new Element();
    card.dataset.categories = category;
    card.offsetWidth = 100;
    Object.defineProperty(card, 'offsetLeft', {
      get: () => Math.max(0, visibleCards().indexOf(card)) * 120
    });
    return card;
  });
  const visibleCards = () => cards.filter((card) => card.style.display !== 'none');

  row.children = cards;
  row.clientWidth = 100;
  row.scrollLeft = 0;
  row.parentElement = root;
  Object.defineProperty(row, 'scrollWidth', {
    get: () => Math.max(row.clientWidth, visibleCards().length * 120 - 20)
  });
  row.scrollBy = ({ left }) => {
    row.scrollLeft = Math.max(0, Math.min(row.scrollWidth - row.clientWidth, row.scrollLeft + left));
    row.dispatchEvent(new FixtureEvent('scroll'));
  };
  row.scrollTo = ({ left }) => {
    row.scrollLeft = Math.max(0, Math.min(row.scrollWidth - row.clientWidth, left));
    row.dispatchEvent(new FixtureEvent('scroll'));
  };
  root.querySelector = (selector) => ({
    '.listing-scroll-row': row,
    '.scroll-nav__fill': fill,
    '.scroll-nav__track': track,
    '.scroll-nav__prev': prev,
    '.scroll-nav__next': next
  })[selector];
  root.querySelectorAll = (selector) => ({
    '.listing-toolbar .pill-filter': buttons,
    '.listing-card': cards
  })[selector] || [];
  document.querySelectorAll = (selector) => ({
    '.listing-scroll-component': [root],
    '[data-filterable="true"]': [root]
  })[selector] || [];

  const sandbox = {
    document,
    window,
    Event: FixtureEvent,
    getComputedStyle: (element) => element === row
      ? { paddingLeft: '0px', columnGap: '20px', gap: '20px' }
      : { display: element.style.display || 'flex' },
    requestAnimationFrame: (callback) => {
      queueMicrotask(callback);
      return 1;
    }
  };
  const scripts = fs.readFileSync('assets/scripts.html', 'utf8');
  const scrollScript = [...scripts.matchAll(/<script>([\s\S]*?)<\/script>/g)]
    .map((match) => match[1])
    .find((script) => script.includes('function initScrollNavs()'));
  assert.ok(scrollScript, 'carousel script must exist');
  vm.runInNewContext(scrollScript, sandbox);
  vm.runInNewContext(fs.readFileSync('assets/listings/listing-filters.js', 'utf8'), sandbox);
  document.dispatchEvent(new FixtureEvent('DOMContentLoaded'));

  return { buttons, cards, row, prev, next, window };
}

test('filtering updates carousel navigation using visible cards', async () => {
  const { buttons, cards, row, prev, next } = createFixture();
  buttons[1].dispatchEvent(new FixtureEvent('click'));
  assert.deepEqual(cards.map((card) => card.style.display), ['none', 'none', '', '']);
  assert.equal(prev.disabled, true);
  assert.equal(next.disabled, false);

  next.dispatchEvent(new FixtureEvent('click'));
  await Promise.resolve();
  assert.equal(row.scrollLeft, 120);
  assert.equal(prev.disabled, false);
  assert.equal(next.disabled, true);

  buttons[3].dispatchEvent(new FixtureEvent('click'));
  assert.equal(row.scrollLeft, 0);
  assert.equal(prev.disabled, true);
  assert.equal(next.disabled, true);

  cards[0].dataset.categories = 'papers';
  buttons[3].dispatchEvent(new FixtureEvent('click'));
  assert.equal(cards[0].style.display, '');
  assert.equal(next.disabled, true);
});

test('carousel arrows are disabled when all visible cards fit', () => {
  const { row, prev, next, window } = createFixture();
  row.clientWidth = 500;
  window.dispatchEvent(new FixtureEvent('resize'));
  assert.equal(prev.disabled, true);
  assert.equal(next.disabled, true);
});
