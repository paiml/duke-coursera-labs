# cell 1
# The markdown of the instructions, rendered. A list must be a list, and bold must be bold.
import json
from markdown_it import MarkdownIt

with open("Text.Cells.ipynb") as notebook:
    text = "".join(json.load(notebook)["cells"][0]["source"])
html = MarkdownIt("commonmark").enable(["table", "strikethrough"]).render(text.replace("````", "").replace("~~~~", ""))
for part in ("<li>item1</li>", "<em>Italic</em>", "<strong>Bold</strong>", "<s>Strikethrough</s>", "<td>Tiger</td>"):
    assert part in html, part
assert html.count("<li>item1</li>") == 2
