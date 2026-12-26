#!/usr/bin/env bash
# Reverse each word that you pass: ./reverse.sh foo bar biz

i=1 # the number of the word

while [ "$#" -gt 0 ]; do
  printf 'Reversing string %s-%s: ' "${i}" "$1"
  printf '%s\n' "$1" | rev
  i=$((i+1)) # count
  shift      # go to the next word
done
