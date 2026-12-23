# Wiki guides

One Markdown file per guide page on the website's wiki (`wiki.html#guide/<file name>`). `scripts/wiki_articles.py`
turns them into `launcher/site/wiki-articles.json`; run it after any change here and commit both. `--check` fails
when they are out of step.

Each file starts with these lines, then a blank line, then the text:

    title: Level scaling
    summary: One sentence for the list of guides.
    order: 20
    updated: 2026-12-23
    facts: where each fact comes from (settings, files), for whoever checks the page next; not published
    topics: Level scaling, Destiny Weaver

`topics` are the words that put a change from the Changes page into this guide's own change history.

The text is a small part of Markdown: `##` headings, paragraphs, `-` and `1.` lists, tables with a header row,
`**bold**`, `` `code` `` and `[links](how-to-play.html)`. Links inside the wiki are `[Manastorm](#guide/manastorm)`.
`{{build-rules}}` on its own line shows the live card and roll limits.

Rules: our own words, never the game's or Ascension's text. Write what a player sees and does, with numbers only
where the server settings back them, and nothing that is not live yet. Change `updated` when the facts change.
