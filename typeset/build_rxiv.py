"""Rxiv-Maker Markdown -> TeX -> PDF for CellSize pre-draft.md (three pdflatex passes)."""
from pathlib import Path
import importlib
import json
import re
import shutil
import subprocess
import yaml

ROOT = Path(__file__).resolve().parents[1]
MAN, OUT = ROOT / "MANUSCRIPT", ROOT / "MANUSCRIPT" / "output"
OUT.mkdir(exist_ok=True)
gp = importlib.import_module("rxiv_maker.engines.operations.generate_preprint")
gp.get_template_path = lambda: ROOT / "typeset/preprint-template.tex"
config = yaml.safe_load((MAN / "00_CONFIG.yml").read_text(encoding="utf-8"))
style_dir = ROOT / "rxiv-maker-main/src/tex/style"
if not style_dir.is_dir():  # release layout: styles vendored under typeset/style
    style_dir = ROOT / "typeset/style"
for p in style_dir.iterdir():
    shutil.copy2(p, OUT / p.name)
shutil.copy2(MAN / "03_REFERENCES.bib", OUT / "03_REFERENCES.bib")
(MAN / "FIGURES").mkdir(exist_ok=True)
for f in (ROOT / "figures").glob("*.pdf"):
    shutil.copy2(f, MAN / "FIGURES" / f.name)
shutil.copytree(MAN / "FIGURES", OUT / "FIGURES", dirs_exist_ok=True)
tex = Path(gp.generate_preprint(str(OUT), config, str(MAN)))
tex = tex if tex.is_absolute() else OUT / tex
s = tex.read_text(encoding="utf-8")

assert s.count("\\section*{Main}\n") == 1
s = s.replace("\\section*{Main}\n", "")

for key, code in json.loads((MAN / "code_blocks.json").read_text(encoding="utf-8")).items():
    assert s.count(key) == 1, key
    s = s.replace(key, "\n\\begin{quote}\\footnotesize\n\\begin{verbatim}\n" + code + "\n\\end{verbatim}\n\\end{quote}\n")

s = s.replace("QUOTEBEGINPH", "\n\\begin{quote}\\setlength{\\parskip}{0.45em}\n")
s = s.replace("QUOTEENDPH", "\n\\end{quote}\n")
assert "QUOTEBEGINPH" not in s and "QUOTEENDPH" not in s

s, _ = re.subn(
    r"\\begin\{enumerate\}(\s*)\\item ENUMSTARTPH(\d+)X ?",
    lambda m: "\\begin{enumerate}\\setcounter{enumi}{" + str(int(m.group(2)) - 1) + "}" + m.group(1) + "\\item ",
    s,
)
assert "ENUMSTARTPH" not in s, "list marker left in the TeX"

EQS = []


def stash(m):
    EQS.append(m.group(1).strip())
    return "\\[@@EQ%d@@\\]" % (len(EQS) - 1)


s = re.sub(r"\$\$(.+?)\$\$", stash, s, flags=re.S)
ndisp = len(EQS)

REL = [r"\\Longleftrightarrow", r"\\Leftrightarrow", r"\\Rightarrow", r"\\Longrightarrow", r"\\iff", r"\\mapsto", r"\\approx", r"\\neq", r"\\le(?![a-z])", r"\\ge(?![a-z])", r"=", r"<", r">"]
OPEN = ("\\left", "\\bigl", "\\Bigl", "\\biggl", "\\Biggl")
CLOSE = ("\\right", "\\bigr", "\\Bigr", "\\biggr", "\\Biggr")


def pieces(e):
    """Split a formula at depth-0 separators (\\qquad/\\quad dropped, relations start a new piece)."""
    out, depth, i, cur = [], 0, 0, ""
    relre = re.compile("|".join(REL))
    while i < len(e):
        c = e[i]
        if e.startswith(OPEN, i) and not e[i:i + 8].startswith("\\left."):
            depth += 1
        if e.startswith(CLOSE, i):
            depth -= 1
        if e.startswith("\\begin{", i):
            depth += 1
        if e.startswith("\\end{", i):
            depth -= 1
        if c == "{":
            depth += 1
        elif c == "}":
            depth -= 1
        if depth == 0:
            m = re.match(r"(?:\\;)?\s*\\q?quad\s*|,\s*\\q?quad\s*", e[i:])
            if m and cur.strip():
                if m.group(0).startswith(","):
                    cur += ","
                out.append(cur)
                cur, i = "\\;", i + m.end()
                continue
            m = relre.match(e, i)
            if m and cur.strip() and not cur.rstrip().endswith(":") and not cur.rstrip().endswith("\\") and e[i - 1:i] != "\\":
                out.append(cur)
                cur = ""
        cur += c
        i += 1
    if cur.strip():
        out.append(cur)
    return out


def split_eq(e, ratio):
    ps = pieces(e)
    if len(ps) < 2:
        return e
    total = sum(len(p) for p in ps)
    budget = total / ratio * 0.7
    lines, cur = [], ""
    for p in ps:
        if cur and len(cur) + len(p) > budget:
            lines.append(cur)
            cur = ""
        cur += p
    lines.append(cur)
    if len(lines) < 2:
        return e
    return "\\begin{aligned}[t]&" + " \\\\\n&\\quad ".join(l.strip() for l in lines) + "\\end{aligned}"


def pdflatex(tag):
    r = subprocess.run(
        ["pdflatex", "-interaction=nonstopmode", "-halt-on-error", tex.name],
        cwd=OUT, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, errors="replace",
    )
    (OUT / f"pass-{tag}.log").write_text(r.stdout, encoding="utf-8")
    if r.returncode:
        print(r.stdout[-4000:])
        raise SystemExit(r.returncode)
    return r.stdout


def ratios(log):
    d = {}
    for m in re.finditer(r"FITMATH (\d+) ([\d.]+)pt ([\d.]+)pt", log):
        d[int(m.group(1)) - 1] = float(m.group(2)) / float(m.group(3))
    return d


def render(eqs):
    return re.sub(r"@@EQ(\d+)@@", lambda m: "\\fitmath{" + eqs[int(m.group(1))] + "}", s)


tex.write_text(render(EQS), encoding="utf-8")
log = pdflatex("1")
rat = ratios(log)
assert len(rat) == ndisp, (len(rat), ndisp)
EQS2 = [split_eq(e, rat[i]) if rat[i] > 1.0 else e for i, e in enumerate(EQS)]
tex.write_text(render(EQS2), encoding="utf-8")
pdflatex("2")
log = pdflatex("3")
rat = ratios(log)
worst = max(rat.values())
print(f"display equations: {ndisp}; still shrunk: {sum(r > 1.0 for r in rat.values())}; worst width ratio {worst:.2f}")
for i, r in rat.items():
    if r > 1.0:
        print("  shrunk eq", i, f"x{1 / r:.2f}", EQS2[i][:90].replace("\n", " "))

shutil.copy2(tex.with_suffix(".pdf"), ROOT / "pre-draft.pdf")
shutil.copy2(tex.with_suffix(".pdf"), MAN / "2026__nelson_et_al__rxiv.pdf")
print("Finished:", ROOT / "pre-draft.pdf")
