"""rfcs.py <checkout of rust-lang/rfcs> <out.md>: puts all Rust RFCs in one file, the long one of the film."""
import glob, os, sys

parts = ["# The Rust RFC Book\n\nAll accepted RFCs in one file, from [rust-lang/rfcs](https://github.com/rust-lang/rfcs).\n"]
for path in sorted(glob.glob(os.path.join(sys.argv[1], "text", "*.md"))):
    number, _, name = os.path.basename(path)[:-3].partition("-")
    with open(path, encoding="utf-8") as f:
        parts.append(f"# RFC {number}: {name.replace('-', ' ')}\n\n{f.read().strip()}\n")
text = "\n".join(parts)
with open(sys.argv[2], "w", encoding="utf-8") as f:
    f.write(text)
print(f"{len(parts) - 1} RFCs, {len(text.encode()) / 1e6:.1f} MB, {len(text.split())} words")
