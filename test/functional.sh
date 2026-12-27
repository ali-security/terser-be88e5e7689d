#!/bin/bash

set -exuo pipefail

workdir=$(pwd)
# for tests that need terser-under-test path and @terser/require-terser
export TERSER_PATH="$workdir"

# build terser
npm run build -- --configTest

# grab the functional tests
# pinned to the terser-functional-tests commit that was HEAD on the 4.8.1 release
# date; later commits target node 16 / terser 5
rm -rf terser-functional-tests
git clone https://github.com/terser/terser-functional-tests terser-functional-tests
cd terser-functional-tests
git checkout 7e44745883a4c4f6f739aa7fc414468b6f3898a8

# install packages and link terser in (can't npm link .., it crashes)
npm ci
(cd node_modules && rm -rf terser && ln -s ../.. terser)

npm t

# skip report: the vendored suites' own xit/it.skip tests (jest only prints a count)
set +x
echo "Skipped tests (marked xit/it.skip upstream in terser-functional-tests):"
grep -rnE "(^|[^a-zA-Z_.])(xit|it\.skip)\(" --include='*.js' . --exclude-dir=node_modules \
  | sed -E "s/^\.\/([^:]+):([0-9]+):.*(xit|it\.skip)\(\s*['\"\`]([^'\"\`]*).*/SKIPPED \1:\2 \"\4\" - disabled upstream (xit\/it.skip)/"
