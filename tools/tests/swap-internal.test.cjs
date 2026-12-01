// Run with node --test tools/tests/swap-internal.test.cjs.
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const test = require('node:test');
const vm = require('node:vm');

const source = fs.readFileSync(path.resolve(__dirname, '../../hotkeys/swap_internal.das'), 'utf8');
const windowNames = ['Primary_OE', 'Secondary_OE', 'Primary_Chart', 'Secondary_Chart', 'Secondary_TS'];

function runSwap(presentNames, primarySymbol = 'AAPL', secondarySymbol = 'MSFT') {
  const windows = new Map();
  const writes = [];
  for (const name of presentNames) {
    const window = { Symb: name.startsWith('Primary') ? primarySymbol : secondarySymbol };
    Object.defineProperty(window, 'Symbol', {
      set(symbol) {
        writes.push({ name, symbol });
        window.Symb = symbol;
      }
    });
    windows.set(name, window);
  }
  vm.runInNewContext('(function(){\n' + source + '\n})()', {
    GetWindowObj: name => windows.get(name) || 0,
    IsObj: value => value !== null && typeof value === 'object'
  }, { filename: 'swap_internal.das', timeout: 1000 });
  return { windows, writes };
}

for (let mask = 0; mask < 32; mask++) {
  const presentNames = windowNames.filter((_, index) => mask & (1 << index));
  test('swap with windows ' + (presentNames.join(', ') || '(none)'), () => {
    const { windows, writes } = runSwap(presentNames);
    if (!windows.has('Primary_OE') || !windows.has('Secondary_OE')) {
      assert.deepEqual(writes, []);
      return;
    }
    assert.deepEqual(writes, presentNames.map(name => ({
      name,
      symbol: name.startsWith('Primary') ? 'MSFT' : 'AAPL'
    })));
    assert.equal(windows.get('Primary_OE').Symb, 'MSFT');
    assert.equal(windows.get('Secondary_OE').Symb, 'AAPL');
  });
}

test('identical montage symbols leave all windows untouched', () => {
  const { writes } = runSwap(windowNames, 'AAPL', 'AAPL');
  assert.deepEqual(writes, []);
});
