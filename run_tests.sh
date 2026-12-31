#!/usr/bin/env bash
# Build and test the student marks average program.
# Needs only bash, gcc and standard coreutils.

set -u
REPO="$(cd "$(dirname "$0")" && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

FAIL=""
fail() {
    if [ -z "$FAIL" ]; then
        FAIL="$1"
    fi
}
has() {
    if ! grep -Fq -- "$2" "$1"; then
        fail "missing output: $2"
    fi
}

COMPILED=1
if ! gcc -Wall -Wextra -std=c11 "$REPO/main.c" -o "$TMP/student" >"$TMP/cc.txt" 2>&1; then
    COMPILED=0
    fail "compile failed: $(head -n 1 "$TMP/cc.txt")"
elif [ -s "$TMP/cc.txt" ]; then
    COMPILED=0
    fail "compiler warning: $(head -n 1 "$TMP/cc.txt")"
fi

if [ "$COMPILED" = 1 ]; then
    printf '3\n80\n90\n70\n' >"$TMP/in1.txt"
    timeout 5 "$TMP/student" <"$TMP/in1.txt" >"$TMP/out1.txt" 2>&1
    rc=$?
    [ "$rc" -eq 0 ] || fail "valid marks: expected exit 0, got $rc"
    has "$TMP/out1.txt" "Maximum: 90.00"
    has "$TMP/out1.txt" "Minimum: 70.00"
    has "$TMP/out1.txt" "Average: 80.00"
    has "$TMP/out1.txt" "Grade: B"
    has "$TMP/out1.txt" "Pass"

    printf '2\n50\n40\n' >"$TMP/in2.txt"
    timeout 5 "$TMP/student" <"$TMP/in2.txt" >"$TMP/out2.txt" 2>&1
    rc=$?
    [ "$rc" -eq 0 ] || fail "failing marks: expected exit 0, got $rc"
    has "$TMP/out2.txt" "Average: 45.00"
    has "$TMP/out2.txt" "Grade: F"
    has "$TMP/out2.txt" "Fail"

    printf '0\n' >"$TMP/in3.txt"
    timeout 5 "$TMP/student" <"$TMP/in3.txt" >"$TMP/out3.txt" 2>&1
    rc=$?
    [ "$rc" -ne 0 ] || fail "zero count: expected non-zero exit, got 0"
    has "$TMP/out3.txt" "Invalid input!"

    printf '2\n50\n150\n' >"$TMP/in4.txt"
    timeout 5 "$TMP/student" <"$TMP/in4.txt" >"$TMP/out4.txt" 2>&1
    rc=$?
    [ "$rc" -ne 0 ] || fail "bad grade: expected non-zero exit, got 0"
    has "$TMP/out4.txt" "Invalid grade!"

    printf 'abc\n' >"$TMP/in5.txt"
    timeout 5 "$TMP/student" <"$TMP/in5.txt" >"$TMP/out5.txt" 2>&1
    rc=$?
    [ "$rc" -ne 0 ] || fail "non-numeric input: expected non-zero exit, got 0"
    has "$TMP/out5.txt" "Invalid input!"

    : >"$TMP/in6.txt"
    timeout 5 "$TMP/student" <"$TMP/in6.txt" >"$TMP/out6.txt" 2>&1
    rc=$?
    [ "$rc" -ne 0 ] || fail "end of input: expected non-zero exit, got 0"
    has "$TMP/out6.txt" "Invalid input!"
fi

if [ -z "$FAIL" ]; then
    echo "PASS main.c"
    echo
    echo "1 passed, 0 failed"
    exit 0
else
    echo "FAIL main.c: $FAIL"
    echo
    echo "0 passed, 1 failed"
    exit 1
fi
