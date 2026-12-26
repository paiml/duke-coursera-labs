# Search a long text with Bash

Moby-Dick by Herman Melville (1851) is in the public domain. Compare grep -o -i sun with grep -o -i -w sun: only the second one counts the word, and not a part of Sunday.

## Run

```bash
grep -o -i -w sun mobydick.txt | wc -l
```

Bash and the GNU tools.

| file | |
|---|---|
| `mobydick.txt` | The text of the novel. |

---

<sub>Generated — do not edit by hand. Edit `regex-search/example.toml` and re-render.</sub>
