"""pg.py <attachKey> <regex> [context=2] [maxhits=6]: grep a Zotero PDF page by page (pdftotext -layout), case-insensitive."""
import subprocess, glob, os, re, sys
Z = os.path.expanduser("~/Zotero/storage")
k, rx = sys.argv[1], re.compile(sys.argv[2], re.I)
ctx = int(sys.argv[3]) if len(sys.argv) > 3 else 2
mx = int(sys.argv[4]) if len(sys.argv) > 4 else 6
f = sorted(glob.glob(os.path.join(Z, k, "*.pdf")))[0] if not os.path.isfile(k) else k
t = subprocess.run(["pdftotext", "-layout", f, "-"], capture_output=True, text=True).stdout
hits = 0
for i, page in enumerate(t.split("\f"), 1):
    ls = page.split("\n")
    # also match across line breaks: join with spaces and report the page
    joined = re.sub(r"\s+", " ", page)
    for j, l in enumerate(ls):
        if rx.search(l):
            hits += 1
            if hits > mx: sys.exit(0)
            print(f"--- pdf page {i}, line {j}")
            for x in ls[max(0, j - ctx): j + ctx + 1]: print("   " + re.sub(r"\s{2,}", "  ", x.strip())[:170])
    if not any(rx.search(l) for l in ls) and rx.search(joined):
        hits += 1
        m = rx.search(joined)
        print(f"--- pdf page {i} (across lines): ...{joined[max(0, m.start()-200): m.end()+200]}...")
if not hits: print("no match")
