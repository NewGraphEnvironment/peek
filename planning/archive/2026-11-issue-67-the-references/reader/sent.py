"""sent.py <pdf or attachKey> <pdf page> <regex> [before=200] [after=300]: text around a match, page read in reading order."""
import subprocess, glob, os, re, sys
Z = os.path.expanduser("~/Zotero/storage")
k = sys.argv[1]; f = k if os.path.isfile(k) else sorted(glob.glob(os.path.join(Z, k, "*.pdf")))[0]
t = subprocess.run(["pdftotext", "-f", sys.argv[2], "-l", sys.argv[2], f, "-"], capture_output=True, text=True).stdout
t = re.sub(r"\s+", " ", t)
b = int(sys.argv[4]) if len(sys.argv) > 4 else 200; a = int(sys.argv[5]) if len(sys.argv) > 5 else 300
ms = list(re.finditer(sys.argv[3], t, re.I))
if not ms: print("no match")
for m in ms[:3]: print("…" + t[max(0, m.start() - b): m.end() + a] + "…")
