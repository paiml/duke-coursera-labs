#!/bin/bash
# Count a word in Moby-Dick: as a part of any word, then as a word of its own.
word="${1:-sun}"
echo "anywhere:  $(grep -o -i "${word}" mobydick.txt | wc -l)"
echo "as a word: $(grep -o -i -w "${word}" mobydick.txt | wc -l)"
