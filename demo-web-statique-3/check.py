"""Contrôle les pages : balises équilibrées, langue et titre."""

import sys
from html.parser import HTMLParser
from pathlib import Path

SITE = Path(__file__).resolve().parent / "site"
# Balises sans fermeture.
VOID = {"area", "base", "br", "col", "embed", "hr", "img", "input", "link", "meta", "source", "track", "wbr"}


class Page(HTMLParser):
    """Balises, liens et erreurs d'une page."""

    def __init__(self, content):
        super().__init__()
        self.open, self.errors, self.links, self.seen = [], [], [], set()
        self.lang = None
        self.feed(content)
        self.close()
        self.errors += [f"<{tag}> is not closed" for tag in self.open]

    def handle_starttag(self, tag, attrs):
        attributes = dict(attrs)
        self.seen.add(tag)
        if tag == "html":
            self.lang = attributes.get("lang")
        self.links += [attributes[name] for name in ("href", "src") if attributes.get(name)]
        if tag not in VOID:
            self.open.append(tag)

    def handle_endtag(self, tag):
        if self.open and self.open[-1] == tag:
            self.open.pop()
        else:
            self.errors.append(f"line {self.getpos()[0]}: unexpected </{tag}>")


def pages():
    return {path: Page(path.read_text(encoding="utf-8")) for path in sorted(SITE.rglob("*.html"))}


def errors():
    found = []
    for path, page in pages().items():
        problems = list(page.errors)
        if not page.lang:
            problems.append("<html> has no lang attribute")
        if "title" not in page.seen:
            problems.append("no <title>")
        found += [f"{path.relative_to(SITE)}: {problem}" for problem in problems]
    return found


if __name__ == "__main__":
    found = errors()
    print("\n".join(found), end="\n" if found else "")
    sys.exit(bool(found))
