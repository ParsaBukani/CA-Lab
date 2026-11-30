#!/bin/sh
set -eu
cd "$(dirname "$0")"
sim=$(mktemp)
trap 'rm -f "$sim"' EXIT
for bench in ../code/ARM_tb.v Forwarding_tb.v; do
    top=$(basename "$bench" .v)
    iverilog -g2012 -Wall -s "$top" -o "$sim" -f rtl.f "$bench"
    vvp -n "$sim"
done
