#!/usr/bin/env node
'use strict';

const { spawnSync } = require('node:child_process');
const path = require('node:path');
const { pathToFileURL } = require('node:url');
const { version } = require('./package.json');

function fail() {
  console.error('fleet-skill needs sh: run it on macOS, Linux or WSL.');
  process.exit(1);
}

if (process.platform === 'win32') fail();

const result = spawnSync('sh', [path.join(__dirname, 'install.sh'), ...process.argv.slice(2)], {
  stdio: 'inherit',
  env: {
    ...process.env,
    FLEET_BASE: pathToFileURL(path.join(__dirname, 'release')).href,
    FLEET_VERSION: version,
  },
});

if (result.error) fail();
process.exit(result.status === null ? 1 : result.status);
