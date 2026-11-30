"""Regenerate synthetic fixtures: python -m pip install mdict-utils==1.3.14."""
from pathlib import Path

from mdict_utils.base.writemdict import MDictWriter

entries = {
    "group:group": "社团",
    "rows:group": "团队",
    "language:english": "英语",
    "english": "英语",
    "blocked": "访问受限",
    "7": "七",
    "a&b": "A &amp; B &lt;C&gt;",
    "html": "<p>A &amp; B</p><script>bad()</script><style>bad{}</style><div>Second<br>Line</div>",
    "empty": "  ",
    "redirect": "@@@LINK=english",
    "repeat:english:english": "重复",
}
entries.update({f"filler:{i:04}": "sample " * 24 for i in range(300)})

for name, data in [
    ("one", entries),
    ("two", {"english": "另一份译文", "group:group": "另一个社团"}),
]:
    with (Path(__file__).parent / f"{name}.mdx").open("wb") as output:
        MDictWriter(
            data,
            title=f"CatWeb synthetic {name}",
            description="Generated synthetic fixture; no upstream dictionary data",
            block_size=1024,
        ).write(output)
