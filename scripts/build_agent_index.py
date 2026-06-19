#!/usr/bin/env python3
"""Generate agent/crawler-friendly indexes for the property-diligence site.

The site (docs/index.html) is a client-side JS app, so a non-JS fetch only sees
the shell. This script makes every published Markdown document discoverable to
agents and crawlers WITHOUT changing the human frontend, by generating:

  docs/llms.txt        - index of every doc, grouped, with one-line descriptions
  docs/llms-full.txt   - the entire corpus concatenated (one fetch = everything)
  docs/sitemap.xml     - every document URL
  docs/robots.txt      - allow all + sitemap pointer

and by replacing the HTML between the AGENT-INDEX markers in docs/index.html
with a plain link index (the app removes that block on load, so users never see
it; a non-JS fetch keeps it).

Run after adding/removing property docs:  python3 scripts/build_agent_index.py
"""
import re
import sys
from pathlib import Path

BASE = "https://thefrozenfire.github.io/property-diligence/"
ROOT = Path(__file__).resolve().parent.parent
DOCS = ROOT / "docs"
INDEX_HTML = DOCS / "index.html"

DOC_LABELS = {
    "README.md": "Summary",
    "listing.md": "Full Details",
    "viewing-checklist.md": "Viewing Checklist",
    "viewing-notes.md": "Viewing Notes",
    "photo-analysis.md": "Photo Analysis",
    "seller-position-analysis.md": "Seller Position",
    "well-records.md": "Well & Aquifer",
    "well-and-septic-records.md": "Well & Septic",
    "subdivision-analysis.md": "Subdivision",
    "research-checklist.md": "Research Checklist",
    "mortgage-estimate.md": "Mortgage Estimate",
    "foi-request-csrd.md": "FOI Request",
    "strategy-demo-rebuild.md": "Strategy",
    "agent-correspondence.md": "Agent Correspondence",
}
# Preferred ordering of docs within a property folder.
DOC_ORDER = ["README.md", "listing.md", "seller-position-analysis.md",
             "viewing-notes.md", "viewing-checklist.md", "photo-analysis.md",
             "subdivision-analysis.md", "well-records.md",
             "well-and-septic-records.md", "research-checklist.md",
             "mortgage-estimate.md", "foi-request-csrd.md",
             "strategy-demo-rebuild.md", "agent-correspondence.md"]
METHOD_ORDER = ["methodology.md", "methodology/data-sources.md",
                "methodology/architecture.md",
                "methodology/expert-contributions.md",
                "methodology/guardrails.md",
                "methodology/regulatory-landscape.md",
                "methodology/conduct-ai-mapping.md"]


def rel(p: Path) -> str:
    return p.relative_to(DOCS).as_posix()


def url(p: Path) -> str:
    return BASE + rel(p)


def title_of(p: Path) -> str:
    for line in p.read_text(encoding="utf-8", errors="replace").splitlines():
        m = re.match(r"#\s+(.*)", line.strip())
        if m:
            return m.group(1).strip()
    return p.stem


def desc_of(p: Path) -> str:
    """First plain-prose paragraph, cleaned and truncated."""
    in_code = False
    for line in p.read_text(encoding="utf-8", errors="replace").splitlines():
        s = line.strip()
        if s.startswith("```"):
            in_code = not in_code
            continue
        if in_code or not s:
            continue
        if s[0] in "#>|-*" or s.startswith("<") or re.match(r"\d+\.", s):
            continue
        s = re.sub(r"[*_`]", "", s)            # strip emphasis/code marks
        s = re.sub(r"\[([^\]]+)\]\([^)]+\)", r"\1", s)  # links -> text
        s = re.sub(r"\s+", " ", s).strip()
        if len(s) > 200:
            s = s[:200].rsplit(" ", 1)[0] + "…"
        return s
    return ""


def property_order():
    """Curated property order + hidden flag, parsed from index.html's array."""
    html = INDEX_HTML.read_text(encoding="utf-8")
    start = html.find("const ALL_PROPERTIES")
    end = html.find("const PROPERTIES", start)
    region = html[start:end] if start != -1 and end != -1 else ""
    order, hidden = [], set()
    for m in re.finditer(r"id:\s*'([^']+)'", region):
        slug = m.group(1)
        order.append(slug)
        tail = region[m.end():m.end() + 200]
        if re.search(r"hidden:\s*true", tail.split("docs:")[0]):
            hidden.add(slug)
    return order, hidden


def collect():
    props = {}            # slug -> [Path,...]
    guides, methodology = [], []
    for p in sorted(DOCS.rglob("*.md")):
        r = rel(p)
        if r.startswith("properties/"):
            slug = r.split("/")[1]
            props.setdefault(slug, []).append(p)
        elif r == "methodology.md" or r.startswith("methodology/"):
            methodology.append(p)
        else:
            guides.append(p)
    # order docs within each property
    for slug in props:
        props[slug].sort(key=lambda p: (DOC_ORDER.index(p.name)
                                        if p.name in DOC_ORDER else 99, p.name))
    methodology.sort(key=lambda p: METHOD_ORDER.index(rel(p))
                     if rel(p) in METHOD_ORDER else 99)
    guides.sort(key=lambda p: title_of(p).lower())
    return props, guides, methodology


def doc_label(p: Path) -> str:
    return DOC_LABELS.get(p.name) or p.stem.replace("-", " ").title()


def main():
    props, guides, methodology = collect()
    order, hidden = property_order()
    # property display order: curated first, then any extras
    slugs = [s for s in order if s in props] + \
            [s for s in sorted(props) if s not in order]
    active = [s for s in slugs if s not in hidden]
    deprecated = [s for s in slugs if s in hidden]

    def prop_title(slug):
        readme = next((p for p in props[slug] if p.name == "README.md"), None)
        return title_of(readme) if readme else slug

    # ---------- llms.txt ----------
    L = ["# Property Diligence — BC property research", "",
         "> Public, plain-Markdown property-research dossiers and methodology. "
         "Every link below is a directly-fetchable "
         "Markdown file (the website itself is a JavaScript app). For the entire "
         "corpus in a single file, fetch llms-full.txt.", ""]

    def section(heading, items):
        L.append(f"## {heading}")
        L.extend(items)
        L.append("")

    for label, group in (("Active Properties", active),
                         ("Deprecated Properties", deprecated)):
        if not group:
            continue
        lines = []
        for slug in group:
            lines.append(f"### {prop_title(slug)}")
            for p in props[slug]:
                d = desc_of(p)
                lines.append(f"- [{doc_label(p)}]({url(p)})" + (f": {d}" if d else ""))
        section(label, lines)

    section("Research Guides",
            [f"- [{title_of(p)}]({url(p)})" + (f": {desc_of(p)}" if desc_of(p) else "")
             for p in guides])
    section("Methodology",
            [f"- [{title_of(p)}]({url(p)})" + (f": {desc_of(p)}" if desc_of(p) else "")
             for p in methodology])
    (DOCS / "llms.txt").write_text("\n".join(L).rstrip() + "\n", encoding="utf-8")

    # ---------- llms-full.txt ----------
    ordered = []
    for slug in slugs:
        ordered += props[slug]
    ordered += guides + methodology
    F = ["# Property Diligence — full corpus (every published document)", "",
         "> Concatenation of every published Markdown file. Each document is "
         "preceded by its source URL. Generated; do not edit.", ""]
    for p in ordered:
        F += ["", "=" * 72, f"# Source: {url(p)}", "=" * 72, "",
              p.read_text(encoding="utf-8", errors="replace").rstrip()]
    (DOCS / "llms-full.txt").write_text("\n".join(F) + "\n", encoding="utf-8")

    # ---------- sitemap.xml ----------
    urls = [BASE] + [url(p) for p in ordered]
    sm = ['<?xml version="1.0" encoding="UTF-8"?>',
          '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">']
    for u in urls:
        sm.append(f"  <url><loc>{u}</loc></url>")
    sm.append("</urlset>")
    (DOCS / "sitemap.xml").write_text("\n".join(sm) + "\n", encoding="utf-8")

    # ---------- robots.txt ----------
    (DOCS / "robots.txt").write_text(
        "User-agent: *\nAllow: /\n\nSitemap: " + BASE + "sitemap.xml\n",
        encoding="utf-8")

    # ---------- HTML fallback block in index.html ----------
    H = ['<h2>Property Diligence — document index (plain Markdown)</h2>',
         '<p>This site is a JavaScript app. Every property and guide below is also '
         'a plain-Markdown file you can fetch directly. Machine indexes: '
         f'<a href="{BASE}llms.txt">llms.txt</a> · '
         f'<a href="{BASE}llms-full.txt">llms-full.txt</a> · '
         f'<a href="{BASE}sitemap.xml">sitemap.xml</a>.</p>']

    def ul(items):
        return ["<ul>"] + [f"  <li>{i}</li>" for i in items] + ["</ul>"]

    for label, group in (("Active properties", active),
                         ("Deprecated properties", deprecated)):
        if not group:
            continue
        H.append(f"<h3>{label}</h3>")
        items = []
        for slug in group:
            links = ", ".join(f'<a href="{url(p)}">{doc_label(p)}</a>'
                              for p in props[slug])
            items.append(f"<strong>{prop_title(slug)}</strong>: {links}")
        H += ul(items)
    H.append("<h3>Research guides</h3>")
    H += ul(f'<a href="{url(p)}">{title_of(p)}</a>' for p in guides)
    H.append("<h3>Methodology</h3>")
    H += ul(f'<a href="{url(p)}">{title_of(p)}</a>' for p in methodology)

    block = "\n".join(H)
    html = INDEX_HTML.read_text(encoding="utf-8")
    new = re.sub(
        r"(<!-- AGENT-INDEX:START -->)(.*?)(<!-- AGENT-INDEX:END -->)",
        lambda m: m.group(1) + "\n" + block + "\n" + m.group(3),
        html, flags=re.DOTALL)
    if new == html and "AGENT-INDEX:START" not in html:
        print("ERROR: AGENT-INDEX markers not found in index.html", file=sys.stderr)
        sys.exit(1)
    INDEX_HTML.write_text(new, encoding="utf-8")

    print(f"Indexed {len(ordered)} docs across {len(props)} properties "
          f"({len(active)} active, {len(deprecated)} deprecated), "
          f"{len(guides)} guides, {len(methodology)} methodology.")
    print("Wrote: llms.txt, llms-full.txt, sitemap.xml, robots.txt; "
          "updated index.html fallback block.")


if __name__ == "__main__":
    main()
