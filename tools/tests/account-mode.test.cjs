// Offline source decisions only. Native inquiry/route effects need user and host qualification.
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const test = require('node:test');
const root = path.resolve(__dirname, '../..');
const accounts = { LIVE: 'LIVE', SIMULATED: 'TRSIM' };

function runMode(mode, options = {}) {
  const target = mode === 'live' ? accounts.LIVE : accounts.SIMULATED;
  const previous = mode === 'live' ? accounts.SIMULATED : accounts.LIVE;
  const state = {
    montage: { Account: options.account ?? previous, Symb: options.symbol ?? 'AAA', Share: options.shares ?? 300 },
    locate: options.missingLocate ? null : { account: previous, symbol: 'OLD', shares: 77, visibleRoute: mode === 'live' ? 'TESTSL' : 'STG' },
    explicitRoute: mode === 'live' ? 'TESTSL' : 'STG',
    focus: '', accountWrites: [], fillCalls: 0, routeWrites: [], filters: [], button: {},
    inquiries: [], execScripts: [], steps: [], logs: [],
  };
  const montage = new Proxy(state.montage, {
    set(object, name, value) {
      assert.equal(name, 'AutoLocateRoute', 'Only the future locate route may be assigned directly');
      state.routeWrites.push(value);
      if (state.locate) state.explicitRoute = value;
      return true;
    },
    get(object, name) {
      assert(!['AutoLocate', 'Inquire', 'InquireAll', 'LocateLowest'].includes(name), 'Mode switch must use only the explicit inquiry command');
      if (name === 'Exec') return command => {
        const match = /^LocateInquire (STG|TESTSL) ([1-9]\d*);$/.exec(command);
        assert(match, 'Only the explicit route-specific inquiry is allowed: ' + command);
        state.execScripts.push(command);
        state.steps.push('inquire');
        if (!state.locate) return 0; // Fixture result only; native missing-form behavior is separately qualified.
        assert.equal(state.locate.account, state.montage.Account, 'FillLocate must select the new account before the inquiry');
        if ((options.availableRoutes ?? ['STG', 'TESTSL']).includes(match[1])) state.locate.visibleRoute = match[1];
        state.locate.symbol = state.montage.Symb;
        state.locate.shares = Number(match[2]);
        state.inquiries.push({ account: state.locate.account, symbol: state.locate.symbol, shares: state.locate.shares, route: state.locate.visibleRoute });
        return 0;
      };
      return object[name];
    }
  });
  const forbidden = () => { throw new Error('Mode switch must not auto-locate, purchase, trade, create windows, or use an implicit-route inquiry'); };
  const context = {
    GetWindowObj(name) {
      if (name === 'Primary_OE') return options.missingMontage ? 0 : montage;
      return options.positionsPresent ? { AlwaysOnTop: 0 } : 0;
    },
    IsObj: value => value !== null && typeof value === 'object',
    StrTrim: value => String(value).trim(), StrLen: value => String(value).length,
    StrFind: (value, text) => String(value).indexOf(text), Color: value => value,
    MsgLog: message => state.logs.push(message),
    GetCustButObj: () => options.missingButton ? 0 : state.button,
    FocusWindow: name => { state.focus = name; },
    SetFilterAccount: account => state.filters.push({ window: state.focus, account }),
    DoFilter() {},
    SetMontageAccount(account) {
      assert.equal(state.focus, 'Primary_OE');
      state.accountWrites.push(account); state.steps.push('account');
      if (!options.rejectAccountSelection) state.montage.Account = account;
    },
    FillLocate() {
      assert.equal(state.focus, 'Primary_OE');
      state.fillCalls++; state.steps.push('fill');
      if (state.locate) Object.assign(state.locate, { account: state.montage.Account, symbol: state.montage.Symb, shares: state.montage.Share });
    },
    AutoLocate: forbidden, Inquire: forbidden, InquireAll: forbidden, LocateLowest: forbidden,
    NewWindowObj: forbidden, NewOrderObj: forbidden,
  };
  const source = fs.readFileSync(path.join(root, 'hotkeys/switch_to_' + mode + '.das'), 'utf8')
    .replace(/FocusWindow (\w+);/g, 'FocusWindow("$1");')
    .replace(/SetFilter Account %%(\w+)%%;/g, (_, name) => 'SetFilterAccount(' + JSON.stringify(accounts[name]) + ');')
    .replace(/Account %%(\w+)%%;/g, (_, name) => 'SetMontageAccount(' + JSON.stringify(accounts[name]) + ');')
    .replace(/%%(\w+)%%/g, (_, name) => accounts[name])
    .replace(/\bDoFilter;/g, 'DoFilter();')
    .replace(/\bFillLocate;/g, 'FillLocate();');
  vm.runInNewContext('(function(){\n' + source + '\n})()', context, { filename: 'switch_to_' + mode + '.das', timeout: 1000 });
  return { ...state, target };
}

for (const mode of ['sim', 'live']) {
  test(mode + ' selection copies context then inquires on the requested visible route', () => {
    const state = runMode(mode);
    assert.equal(state.locate.account, state.target);
    assert.equal(state.locate.symbol, 'AAA'); assert.equal(state.locate.shares, 300);
    assert.equal(state.explicitRoute, mode === 'live' ? 'STG' : 'TESTSL');
    assert.equal(state.fillCalls, 1);
    assert.deepEqual(state.accountWrites, [state.target]);
    assert.deepEqual(state.filters, [{ window: 'Trades', account: state.target }, { window: 'Orders', account: state.target }]);
    assert.equal(state.button.Text, mode === 'live' ? 'LIVE' : 'SIM');
    assert.equal(state.locate.visibleRoute, mode === 'live' ? 'STG' : 'TESTSL');
    assert.deepEqual(state.inquiries, [{ account: state.target, symbol: 'AAA', shares: 300, route: mode === 'live' ? 'STG' : 'TESTSL' }]);
    assert(state.steps.indexOf('fill') < state.steps.indexOf('inquire'));
  });
  test(mode + ' preset resynchronizes stale locate context when montage is already in that mode', () => {
    const state = runMode(mode, { account: mode === 'live' ? 'LIVE' : 'TRSIM' });
    assert.equal(state.locate.account, state.target); assert.equal(state.fillCalls, 1);
    assert.equal(state.explicitRoute, mode === 'live' ? 'STG' : 'TESTSL');
    assert.deepEqual(state.accountWrites, []); assert.deepEqual(state.filters, []);
    assert.equal(state.inquiries.length, 1);
  });
  test(mode + ' selection preserves the account switch when the fixture supplies no locate form', () => {
    const state = runMode(mode, { missingLocate: true });
    assert.equal(state.montage.Account, state.target); assert.equal(state.locate, null);
    assert.equal(state.execScripts.length, 1);
  });
  test(mode + ' failed account selection leaves the locate context and override unchanged', () => {
    const state = runMode(mode, { rejectAccountSelection: true });
    assert.equal(state.fillCalls, 0); assert.deepEqual(state.routeWrites, []); assert.equal(state.inquiries.length, 0);
    assert.notEqual(state.locate.account, state.target);
  });
  test(mode + ' selection handles optional position windows and missing chart button', () => {
    const state = runMode(mode, { positionsPresent: true, missingButton: true });
    assert.equal(state.locate.account, state.target); assert.equal(state.fillCalls, 1);
  });
  test(mode + ' selection skips a missing primary montage', () => {
    const state = runMode(mode, { missingMontage: true });
    assert.equal(state.fillCalls, 0); assert.deepEqual(state.accountWrites, []); assert.deepEqual(state.routeWrites, []); assert.equal(state.inquiries.length, 0);
  });
  test(mode + ' inquiry uses the editable montage share quantity', () => {
    const state = runMode(mode, { shares: 1234 });
    assert.equal(state.inquiries.length, 1); assert.equal(state.inquiries[0].shares, 1234);
  });
  for (const symbol of ['', '   ']) {
    test(mode + ' selection skips inquiry for a blank symbol ' + JSON.stringify(symbol), () => {
      const state = runMode(mode, { symbol });
      assert.equal(state.montage.Account, state.target); assert.equal(state.inquiries.length, 0);
      assert.equal(state.execScripts.length, 0); assert(state.logs.some(line => line.includes('inquiry skipped')));
    });
  }
  for (const shares of [0, -1, NaN]) {
    test(mode + ' selection skips inquiry for invalid shares ' + shares, () => {
      const state = runMode(mode, { shares });
      assert.equal(state.montage.Account, state.target); assert.equal(state.inquiries.length, 0);
      assert.equal(state.execScripts.length, 0); assert(state.logs.some(line => line.includes('inquiry skipped')));
    });
  }
  test(mode + ' documents native previous-route fallback if the required route is unavailable', () => {
    const state = runMode(mode, { availableRoutes: [] });
    assert.equal(state.inquiries.length, 1);
    assert.equal(state.inquiries[0].route, mode === 'live' ? 'TESTSL' : 'STG');
  });
  test(mode + ' selection skips an empty account', () => {
    const state = runMode(mode, { account: '' });
    assert.equal(state.fillCalls, 0); assert.deepEqual(state.accountWrites, []); assert.deepEqual(state.routeWrites, []); assert.equal(state.inquiries.length, 0);
  });
}
