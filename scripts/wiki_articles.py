"""Writes launcher/site/wiki-articles.json, the guide pages of the website's wiki (wiki.html), from the Markdown files
in docs/wiki/ (layout and writing rules in docs/wiki/README.md). The page builds its elements from this data, so no
HTML passes through: a file can only make headings, paragraphs, lists, tables, bold, code and links.

Run from the repository root after changing a guide: python3 -I scripts/wiki_articles.py
--check fails if the JSON is out of date or a guide breaks the layout.
"""
import argparse
import json
import re
import sys
from datetime import date
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SOURCE = ROOT / 'docs' / 'wiki'
SITE = ROOT / 'launcher' / 'site'
OUT = SITE / 'wiki-articles.json'
FIELDS = ('title', 'summary', 'order', 'updated', 'facts', 'topics')
WIKI_LISTS = ('abilities', 'talents', 'enchants', 'races', 'pets', 'guides')
BLOCKS = ('build-rules',)  # {{name}}: a block wiki.html fills from the server's own data
INLINE = re.compile(r'\*\*(?P<bold>.+?)\*\*|`(?P<code>[^`]+)`|\[(?P<text>[^\]]+)\]\((?P<href>[^)\s]+)\)')


def inline(text):
    """Text as a list of strings, {"b": [...]}, {"code": ...} and {"href": ..., "text": [...]}."""
    out, at = [], 0
    for match in INLINE.finditer(text):
        if match.start() > at:
            out.append(text[at:match.start()])
        if match['bold']:
            out.append({'b': inline(match['bold'])})
        elif match['code']:
            out.append({'code': match['code']})
        else:
            out.append({'href': match['href'], 'text': inline(match['text'])})
        at = match.end()
    if at < len(text):
        out.append(text[at:])
    return out


def blocks(text):
    out = []
    for chunk in re.split(r'\n[ \t]*\n', text.strip()):
        lines = chunk.split('\n')
        placeholder = re.fullmatch(r'\{\{([\w-]+)\}\}', chunk.strip())
        if placeholder:
            if placeholder[1] not in BLOCKS:
                raise ValueError(f'unknown block {chunk.strip()}')
            out.append({'block': placeholder[1]})
        elif lines[0].startswith('## '):
            if len(lines) > 1:
                raise ValueError(f'leave a blank line after the heading "{lines[0]}"')
            out.append({'h2': lines[0][3:].strip()})
        elif lines[0].startswith('|'):
            rows = [[inline(cell.strip()) for cell in line.strip().strip('|').split('|')] for line in lines]
            if len(rows) < 3 or not re.fullmatch(r'[|\s:-]+', lines[1]) or any(len(r) != len(rows[0]) for r in rows):
                raise ValueError(f'a table needs a header, a | --- | line and rows of the same width: {lines[0]}')
            out.append({'table': [rows[0]] + rows[2:]})
        elif re.match(r'(-|\d+\.) ', lines[0]):
            items = []
            for line in lines:
                if re.match(r'(-|\d+\.) ', line):
                    items.append(line.split(' ', 1)[1].strip())
                else:
                    items[-1] += ' ' + line.strip()
            out.append({'ol' if lines[0][0].isdigit() else 'ul': [inline(item) for item in items]})
        elif lines[0][0] in '#>*<':
            raise ValueError(f'not part of the layout: {lines[0]}')
        else:
            out.append({'p': inline(' '.join(line.strip() for line in lines))})
    return out


def links(value):
    if isinstance(value, dict):
        if 'href' in value:
            yield value['href']
        value = list(value.values())
    if isinstance(value, list):
        for item in value:
            yield from links(item)


def parse(path):
    head, _, body = path.read_text(encoding='utf-8').partition('\n\n')
    fields = dict(line.split(': ', 1) for line in head.split('\n'))
    if tuple(fields) != FIELDS:
        raise ValueError(f'the first lines must be {", ".join(FIELDS)}, in that order')
    date.fromisoformat(fields['updated'])
    return {'slug': path.stem, 'title': fields['title'], 'summary': fields['summary'], 'order': int(fields['order']),
            'updated': fields['updated'], 'topics': [t.strip() for t in fields['topics'].split(',')], 'body': blocks(body)}


def build():
    articles, problems = [], []
    for path in sorted(SOURCE.glob('*.md')):
        if path.name == 'README.md':
            continue
        try:
            articles.append(parse(path))
        except ValueError as error:
            problems.append(f'{path.name}: {error}')
    slugs = {a['slug'] for a in articles}
    for article in articles:
        for href in links(article['body']):
            page, _, anchor = href.partition('#')
            if href.startswith('https://') or page in ('', './') and not anchor:
                continue
            if page and not (SITE / page).is_file():
                problems.append(f"{article['slug']}: no page {page}")
            if not page and anchor not in WIKI_LISTS and not (anchor.startswith('guide/') and anchor[6:] in slugs):
                problems.append(f"{article['slug']}: no wiki page #{anchor}")
    return sorted(articles, key=lambda a: a['order']), problems


def main():
    parser = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    parser.add_argument('--check', action='store_true', help='check only; fail if the JSON is out of date')
    args = parser.parse_args()
    articles, problems = build()
    if problems:
        sys.exit('\n'.join(problems))
    text = json.dumps({'articles': articles}, ensure_ascii=False, indent=1) + '\n'
    if args.check:
        if not OUT.is_file() or OUT.read_text(encoding='utf-8') != text:
            sys.exit(f'{OUT.relative_to(ROOT)} is out of date: run python3 -I scripts/wiki_articles.py')
    else:
        OUT.write_text(text, encoding='utf-8')
    print(f'{len(articles)} guides:', ', '.join(a['slug'] for a in articles))


if __name__ == '__main__':
    main()
