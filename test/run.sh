#!/bin/sh
# Runs the built command and compares its output with what is expected.
#
#   test/run.sh [BINARY]
#
# BINARY defaults to build/host/bin/picoeval. RUNNER, when set, runs the
# binary, such as "qemu-aarch64 -L /usr/aarch64-linux-gnu" for a cross build.
set -eu

binary=${1:-build/host/bin/picoeval}
failed=0

check() {
  expected=$1
  shift
  # shellcheck disable=SC2086
  actual=$(${RUNNER:-} "$binary" "$@" || true)
  if [ "$actual" = "$expected" ]; then
    echo "ok   picoeval $*"
  else
    echo "FAIL picoeval $*: expected '$expected', got '$actual'"
    failed=1
  fi
}

check '2' 1 + 1
check '55' '(1..10).sum'
check '[2, 4, 6]' '[1, 2, 3].map { |n| n * 2 }'
check '6765' 'def fib(n) = n < 2 ? n : fib(n - 1) + fib(n - 2); fib(20)'
check '1267650600228229401496703205376' '2 ** 100'
check '"mruby"' RUBY_ENGINE
check 'ZeroDivisionError: divided by 0' 1 / 0
check 'usage: picoeval EXPRESSION'

# The exit status: 0 for a result, 1 for an exception.
# shellcheck disable=SC2086
${RUNNER:-} "$binary" 1 + 1 >/dev/null || { echo "FAIL exit status of 1 + 1"; failed=1; }
# shellcheck disable=SC2086
if ${RUNNER:-} "$binary" 1 / 0 >/dev/null; then echo "FAIL exit status of 1 / 0"; failed=1; fi

# CRuby is a build tool only. The binary must not link it.
if [ -z "${RUNNER:-}" ]; then
  case $(uname -s) in
    Darwin) linked=$(otool -L "$binary" | tail -n +2) ;;
    *) linked=$(ldd "$binary") ;;
  esac
  if echo "$linked" | grep -Ei 'libruby|Ruby\.framework'; then
    echo "FAIL $binary links CRuby"
    failed=1
  else
    echo "ok   $binary does not link CRuby"
  fi
fi

exit $failed
