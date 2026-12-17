#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

if ! command -v ruby >/dev/null 2>&1; then
  echo "setup: ruby not found. Please install Ruby $(sed 's/^ruby-//' .ruby-version) first." >&2
  exit 1
fi

expected="$(sed 's/^ruby-//' .ruby-version | tr -d '[:space:]')"
actual="$(ruby -e 'print RUBY_VERSION')"
if [ "$actual" != "${expected%%-*}" ]; then
  echo "setup: warning: Ruby $actual found, but .ruby-version expects $expected" >&2
fi

exec ruby bin/setup "$@"
