# Searching for text with Bash

Count lines, words and matches in a whole novel with short shell pipelines. The text is
*Moby-Dick* by Herman Melville (1851), here as `mobydick.txt`.

## Start

You need Bash and the GNU tools, as in the terminal of the course lab or on any common Linux.

```text
git clone https://github.com/paiml/duke-coursera-labs
cd duke-coursera-labs/labs/regex-search
```

## Part 1: Count lines, words and matches

Lines, then words:

```bash
wc -l mobydick.txt
wc -w mobydick.txt
```

The second answer is 212785. Some versions of `wc` give 212784 in a terminal that is not set to UTF-8
(`locale` shows it): they do not know every sign of the text there.

How often does the word *sun* occur? `-o` prints each match on a line of its own, `-i` ignores
capitals, and `-w` takes whole words only:

```bash
grep -o -i -w sun mobydick.txt | wc -l
```

Now leave out `-w`. What else is counted?

```bash
grep -o -i sun mobydick.txt | wc -l
```

## Part 2: Find the ten most common words

```bash
cat mobydick.txt | tr " " "\n" | sort | uniq -c | sort -gr | head -10
```

`tr` puts each word on its own line, `sort` brings equal words together, `uniq -c` counts them,
and `sort -gr` puts the largest number first.

1. What did you find? One of the ten lines has a number but no word. Where does it come from?
2. How could you improve it? Are `The`, `the` and `the,` one word or three?

## More: patterns with `grep -E`

A regular expression finds a kind of text and not only one word. Lines that start with `CHAPTER` and a
number (the novel has 135 chapters; why is the answer twice that?):

```bash
grep -c -E '^CHAPTER [0-9]+\.' mobydick.txt
```

The word *sunrise* or *sunset*: `sun`, then one of the two endings `rise` and `set`:

```bash
grep -o -i -w -E 'sun(rise|set)' mobydick.txt | wc -l
```

Numbers from 1800 to 1899. In this text they are all years:

```bash
grep -o -w -E '18[0-9]{2}' mobydick.txt | sort | uniq -c
```

When nothing matches, `grep` prints nothing and its exit code is 1. Look at it with `echo $?`:

```bash
grep -w computer mobydick.txt
```

## Compare

Try it yourself first. [`commands.out`](commands.out) shows what the commands of this page print,
from Part 1 to the one below. [`solution/top-words.sh`](solution/top-words.sh) is one answer to the
last question of Part 2:

```bash
./solution/top-words.sh mobydick.txt 10
```

## Check this folder

| command | what it does |
|---|---|
| `./tests/steps.sh` | runs the ten steps of `steps.toml` and compares what they print with `commands.out` |
| `./tests/run.sh` | runs the tests |
| `./tests/falsify.sh` | plants faults, at least one for each test, and wants to see each one red |

`make test` at the top of the repository runs the last two, and CI runs them on each pull request.

## The text

*Moby-Dick* was published in 1851 and is in the public domain. A test holds the checksum of
`mobydick.txt`, because every number on this page belongs to this file. Other editions give other
numbers.
