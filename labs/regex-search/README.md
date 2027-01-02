# Search a long text with Bash

Moby-Dick by Herman Melville (1851) is in the public domain. Compare grep -o -i sun with grep -o -i -w sun: only the second one counts the word, and not a part of Sunday. Start with exercises.md.

## Run

```bash
grep -o -i -w sun mobydick.txt | wc -l
```

Bash and the GNU tools.

| file | |
|---|---|
| `exercises.md` | The exercises, step by step. |
| `mobydick.txt` | The text of the novel. |
| `commands.out` | What each command prints. Try it yourself first. |
| `solution/top-words.sh` | One answer to the last question of Part 2. |
| `tests/run.sh` | The tests of this folder. |

---

<sub>Generated — do not edit by hand. Edit `regex-search/example.toml` and re-render.</sub>
