# Quarto `min-book` Format Extension

A Quarto Typst format extension implementing the [`@preview/min-book:1.5.1`](https://typst.app/universe/package/min-book) template for both standalone `.qmd` documents and multi-chapter Quarto Book projects (`project: type: book`).

## Installing

To install the extension and create an example document:

```bash
quarto use template azral1962/quarto-min-book
```

Or add the extension to an existing Quarto project:

```bash
quarto add azral1962/quarto-min-book
```

## Quick Start

### Standalone Document

```yaml
---
title: "My Book"
subtitle: "A short subtitle"
author: "Jane Doe"
date: "2026-12-25"
lang: en
format:
  quarto-min-book-typst: default
min-book:
  theme: stylish
---

# Part One

## Chapter One

Your book content here.
```

### Quarto Book Project

In `_quarto.yml`:

```yaml
project:
  type: book

book:
  title: "My Book"
  subtitle: "A short subtitle"
  author: "Jane Doe"
  date: "2026-12-25"
  chapters:
    - index.qmd
    - part: "Part One"
      chapters:
        - intro.qmd
        - chapter2.qmd
  appendices:
    - appendix.qmd

format:
  quarto-min-book-typst: default

min-book:
  theme: stylish
```

When rendering a Quarto Book project:

- **With parts:** part headings remain level 1 (numbered by `min-book`) and chapter headings are shifted to level 2.
- **Without parts:** `part: none` is automatically set so level-1 chapter headings are formatted directly as chapters.
- **Appendices:** automatically wrapped in `#show: min-book.appendices` without emitting a duplicate "Appendices" heading.

## Configuration

### Standard Quarto Fields

| Option | Description |
| --- | --- |
| `title`, `subtitle` | Book title and subtitle. |
| `author` | Single author string or list of authors. |
| `date` | Parsed into a Typst `datetime` (`YYYY-MM-DD`, `YYYY-MM`, `YYYY`, `MM/DD/YYYY`, English month names, or `today`). |
| `lang`, `region` | Language and region (BCP-47 values like `pt-BR` are automatically split into `lang` and `region` for Typst and `min-book` localization). |
| `toc` | Defaults to `true` (matching `min-book`). Set `toc: false` to disable. |
| `toc-title`, `toc-depth`, `toc-indent` | Applied to `#outline` before `min-book` runs. |
| `papersize`, `margin`, `columns` | Only emitted when explicitly set so `min-book`'s A5 book defaults remain intact otherwise. |
| `mainfont`, `fontsize`, `codefont`, `mathfont`, `linestretch` | Passed as pre-`book` `#set` rules so they override theme defaults. |
| `cover-image` | Used as the cover image when `min-book.cover` is not explicitly set. |

### `min-book:` Options

All template-specific options are nested under `min-book:`:

| Option | Values / Type | Description |
| --- | --- | --- |
| `theme` | `stylish` (default), `coffee`, `elegance`, or path to a `.typ` module | Selects a built-in or custom `min-book` theme. |
| `edition` | integer | Edition number (default `1`). |
| `volume` | integer | Series volume number (default `0`, hidden when `0`). |
| `cover` | `auto` (default), `false`/`none`, or image path | Override or disable the front cover page. |
| `titlepage` | `auto` (default), `false`/`none`, or image path | Override or disable the title page. |
| `part` | `auto` (default), `false`/`none`, or string | Custom label for parts, or `false`/`none` to disable parts. |
| `chapter` | `auto` (default), `false`/`none`, or string | Custom label for chapters, or `false`/`none` to disable chapter labels. |
| `catalog` | `.yaml`/`.toml` file path, or inline map | Cataloging-in-publication board (`id`, `place`, `publisher`, `isbn`, `subjects`, `access`, `ddc`, `udc`, `before`, `after`, `bib-style`). |
| `errata` | content/string | Errata page content. |
| `dedication` | content/string | Dedication page content. |
| `acknowledgements` | content/string | Acknowledgements page content. |
| `epigraph` | content/string, or `{ text, attribution }` | Epigraph page quotation. |
| `numbering` | `auto`, `false`/`none`, string, or list | Heading numbering pattern (uses `numbly`). |
| `transl` | `.ftl` file path, or map `{ lang: path.ftl }` | Custom Fluent translation file(s), loaded via `read(...)`. |
| `std-toc` | boolean | Restore default Typst `#outline` appearance. |
| `chapter-continuous` | boolean | Continue chapter numbering across parts. |
| `two-sided` | boolean | Optimize page breaks for two-sided printing. |
| `paper-friendly` | boolean | Render link URLs as footnotes. |
| `notes-page` | boolean | Force `#note` endnotes onto a separate page. |
| `draft` | boolean | Enable draft mode (comments, marks, event timeline, scenes). |
| `cover-options` | map | Passed to `cfg.cover` (`back`, `flavor`, `image`, `publisher`, `page`, `title`, `text`). Color values accept hex strings or standard Typst color names; `page`/`title`/`text` also accept option maps (e.g. `{ fill: "#ffffff", size: 22pt }`). |
| `styling` | map | Passed to `cfg.styling` (`reset`, `flavor`, `divider-spacing`). |

### Example Full Configuration

```yaml
min-book:
  theme: coffee
  edition: 2
  volume: 1
  two-sided: true
  paper-friendly: false
  dedication: "To everyone who reads slowly."
  epigraph:
    text: "Words are all we have."
    attribution: "Samuel Beckett"
  cover-options:
    back: true
    flavor: latte
    page: "#1e293b"
    title:
      fill: "#f8fafc"
      size: 24pt
  styling:
    flavor: latte
    divider-spacing: 1.5em
```

## Markdown Helpers & Raw Typst Commands

- **Themed horizontal rule:** Standard Markdown `---` uses Typst 0.15's `divider()`, styled by the active `min-book` theme.
- **Appendices div:**
  ```markdown
  ::: {.appendices}
  # First Appendix
  Content here.
  :::
  ```
- **Annexes div:**
  ```markdown
  ::: {.annexes}
  # First Annex
  Content here.
  :::
  ```
- **Inline endnote span:** `[Endnote text here.]{.endnote}` compiles to `#min-book.note[...]`.
- **Direct raw Typst commands:** `appendices`, `annexes`, `blockquote`, `comment`, `mark`, `event`, `scene`, and `note` (when `margin-geometry` is not enabled) are re-exported directly in the template.

## Recommended Fonts

Each built-in `min-book` theme targets specific fonts (Typst falls back to available system fonts if they are not installed). See the upstream [`min-book` themes documentation](https://github.com/mayconfmelo/min-book/blob/1.5.1/docs/themes.md) for the exact font list per theme:

- **Stylish:** TeX Gyre Pagella (or Book Antiqua), Asana Math, Inconsolata, Cinzel, Alice
- **Coffee:** Nunito, Jellee, Source Code Pro (or Fira Mono)
- **Elegance:** TeX Gyre Heros, TeX Gyre Adventor, Source Code Pro (or Fira Mono), TeX Gyre Pagella Math (or Asana Math)

## Requirements

- Quarto >= 1.11.0
- Typst 0.15.1 (bundled with Quarto 1.11.9)
