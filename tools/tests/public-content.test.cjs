// Checks the files Git will publish, without containing any real account identifiers.
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const { execFileSync } = require('node:child_process');
const test = require('node:test');
const root = path.resolve(__dirname, '../..');
const tracked = execFileSync('git', ['ls-files', '-z'], { cwd: root, encoding: 'utf8' }).split('\0').filter(Boolean);

test('published files exclude compiled keymaps and local development or installation records', () => {
  const privateArtifact = /(^|\/)AGENTS\.md$|^graphify-out\/|^\.local\/|^\.vscode\/settings\.json$|(^|\/)\.env(?:\.|$)|\.htk$|^assets\/streamdeck\/.*-installation\.json$/i;
  assert.deepEqual(tracked.filter(name => privateArtifact.test(name) && !name.endsWith('.env.example')), []);
});

test('canonical account globals and mode readbacks retain build-time placeholders', () => {
  const source = fs.readFileSync(path.join(root, 'hotkeys/set_global_variables.das'), 'utf8');
  for (const [variable, token] of [['TRSIM', 'SIMULATED'], ['LIVEACT', 'LIVE']]) {
    const assignment = source.match(new RegExp('^\\$' + variable + '\\s*=\\s*"([^"]*)";', 'm'));
    assert(assignment, variable + ' assignment missing');
    assert.equal(assignment[1], '%%' + token + '%%', variable + ' must not publish an account identifier');
    const mode = token === 'LIVE' ? 'live' : 'sim';
    const preset = fs.readFileSync(path.join(root, 'hotkeys/switch_to_' + mode + '.das'), 'utf8');
    assert(preset.includes('== \"%%' + token + '%%\"'), mode + ' account readback must keep its placeholder');
  }
});

test('native account-selection commands retain placeholders in published DAS source', () => {
  let checked = 0;
  for (const name of tracked.filter(name => name.endsWith('.das'))) {
    const source = fs.readFileSync(path.join(root, name), 'utf8');
    for (const match of source.matchAll(/^\s*(?:SetFilter Account|Account)\s+([^;\r\n]+);/gm)) {
      assert(['%%LIVE%%', '%%SIMULATED%%'].includes(match[1].trim()), name + ': use a build-time account placeholder');
      checked++;
    }
  }
  assert(checked > 0, 'No account-selection commands checked');
});
