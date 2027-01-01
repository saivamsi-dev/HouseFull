#!/usr/bin/env bash
# Vercel's build machines have no Flutter, so fetch the version this app uses.
set -euo pipefail
version=3.50.4
git clone --quiet --depth 1 --branch "$version" https://github.com/flutter/flutter.git .flutter
git config --global --add safe.directory "$PWD/.flutter"
./.flutter/bin/flutter config --no-analytics
./.flutter/bin/flutter pub get
