#import "@preview/min-book:1.5.1" as min-book

// Re-export min-book commands for direct use in raw Typst blocks
#let appendices = min-book.appendices
#let annexes = min-book.annexes
#let blockquote = min-book.blockquote
#let comment = min-book.comment
#let mark = min-book.mark
#let event = min-book.event
#let scene = min-book.scene
$if(margin-geometry)$
$else$
#let note = min-book.note
$endif$

// Use Typst 0.15 divider() so Markdown horizontal rules (---) use min-book's themed divider
#let horizontalrule = divider()

// Parse a color from a color value, hex string, or standard Typst color name
#let _min-book-parse-color(val) = {
  if type(val) == color {
    return val
  }
  if type(val) != str {
    return val
  }
  let s = val.trim()
  if s.starts-with("\\#") {
    s = s.slice(1)
  }
  if s.starts-with("#") {
    return rgb(s)
  }
  let named = (
    black: black,
    gray: gray,
    grey: gray,
    silver: silver,
    white: white,
    navy: navy,
    blue: blue,
    aqua: aqua,
    teal: teal,
    eastern: eastern,
    purple: purple,
    fuchsia: fuchsia,
    maroon: maroon,
    red: red,
    orange: orange,
    yellow: yellow,
    olive: olive,
    green: green,
    lime: lime,
  )
  named.at(lower(s), default: val)
}

// Normalize authors so single authors stay a string (avoiding "et al." in themes/catalog)
#let _min-book-parse-authors(authors) = {
  if authors == none {
    return ""
  }
  if type(authors) == str {
    return authors
  }
  if type(authors) == array {
    let filtered = authors.filter(a => a != "")
    if filtered.len() == 0 {
      return ""
    } else if filtered.len() == 1 {
      return filtered.first()
    } else {
      return filtered
    }
  }
  authors
}

// Parse common Quarto date representations into a Typst datetime
#let _min-book-parse-date(val) = {
  if val == none or val == "" {
    return datetime.today()
  }
  if type(val) == datetime {
    return val
  }
  if type(val) == int {
    return datetime(year: val, month: 1, day: 1)
  }
  if type(val) != str {
    return datetime.today()
  }

  let s = val.trim()
  if s == "" or lower(s) == "today" {
    return datetime.today()
  }

  // 1. ISO YYYY-MM-DD
  let m = s.match(regex("^(\\d{4})-(\\d{1,2})-(\\d{1,2})$$"))
  if m != none {
    let y = int(m.captures.at(0))
    let mo = int(m.captures.at(1))
    let d = int(m.captures.at(2))
    if mo >= 1 and mo <= 12 and d >= 1 and d <= 31 {
      return datetime(year: y, month: mo, day: d)
    }
  }

  // 2. ISO YYYY-MM
  let m = s.match(regex("^(\\d{4})-(\\d{1,2})$$"))
  if m != none {
    let y = int(m.captures.at(0))
    let mo = int(m.captures.at(1))
    if mo >= 1 and mo <= 12 {
      return datetime(year: y, month: mo, day: 1)
    }
  }

  // 3. Year only YYYY
  let m = s.match(regex("^(\\d{4})$$"))
  if m != none {
    return datetime(year: int(m.captures.at(0)), month: 1, day: 1)
  }

  // 4. Slash date MM/DD/YYYY or DD/MM/YYYY
  let m = s.match(regex("^(\\d{1,2})/(\\d{1,2})/(\\d{4})$$"))
  if m != none {
    let a = int(m.captures.at(0))
    let b = int(m.captures.at(1))
    let y = int(m.captures.at(2))
    let (mo, d) = if a <= 12 { (a, b) } else { (b, a) }
    if mo >= 1 and mo <= 12 and d >= 1 and d <= 31 {
      return datetime(year: y, month: mo, day: d)
    }
  }

  // 5. English month names
  let months = (
    jan: 1, january: 1,
    feb: 2, february: 2,
    mar: 3, march: 3,
    apr: 4, april: 4,
    may: 5,
    jun: 6, june: 6,
    jul: 7, july: 7,
    aug: 8, august: 8,
    sep: 9, sept: 9, september: 9,
    oct: 10, october: 10,
    nov: 11, november: 11,
    dec: 12, december: 12,
  )

  // "Month DD, YYYY"
  let m = s.match(regex("^([A-Za-z]+)\\.?\\s+(\\d{1,2}),?\\s+(\\d{4})$$"))
  if m != none {
    let mo = months.at(lower(m.captures.at(0)), default: none)
    let d = int(m.captures.at(1))
    let y = int(m.captures.at(2))
    if mo != none and d >= 1 and d <= 31 {
      return datetime(year: y, month: mo, day: d)
    }
  }

  // "DD Month YYYY"
  let m = s.match(regex("^(\\d{1,2})\\s+([A-Za-z]+)\\.?,?\\s+(\\d{4})$$"))
  if m != none {
    let d = int(m.captures.at(0))
    let mo = months.at(lower(m.captures.at(1)), default: none)
    let y = int(m.captures.at(2))
    if mo != none and d >= 1 and d <= 31 {
      return datetime(year: y, month: mo, day: d)
    }
  }

  // "Month YYYY"
  let m = s.match(regex("^([A-Za-z]+)\\.?\\s+(\\d{4})$$"))
  if m != none {
    let mo = months.at(lower(m.captures.at(0)), default: none)
    let y = int(m.captures.at(1))
    if mo != none {
      return datetime(year: y, month: mo, day: 1)
    }
  }

  // 6. Fallback: first 4-digit year in string
  let m = s.match(regex("\\b(\\d{4})\\b"))
  if m != none {
    return datetime(year: int(m.captures.at(0)), month: 1, day: 1)
  }

  // 7. Ultimate fallback
  datetime.today()
}

// Resolve a theme module from a built-in name or imported module
#let _min-book-resolve-theme(theme) = {
  if type(theme) == module {
    return theme
  }
  if theme == "coffee" {
    min-book.themes.coffee
  } else if theme == "elegance" {
    min-book.themes.elegance
  } else {
    min-book.themes.stylish
  }
}

// Wrapper around @preview/min-book:1.5.1's book() template function
#let quarto-min-book(
  title: "",
  subtitle: none,
  edition: 1,
  volume: 0,
  authors: none,
  date: none,
  cover: auto,
  titlepage: auto,
  catalog: none,
  errata: none,
  dedication: none,
  acknowledgements: none,
  epigraph: none,
  toc: true,
  part: auto,
  chapter: auto,
  cfg: (:),
  doc,
) = {
  let safe-title = if title == none { "" } else { title }
  let safe-authors = _min-book-parse-authors(authors)
  let safe-date = _min-book-parse-date(date)
  let resolved-cfg = if cfg == auto or cfg == none { (:) } else { cfg }

  if "theme" in resolved-cfg {
    resolved-cfg.insert("theme", _min-book-resolve-theme(resolved-cfg.theme))
  }
  if "cover" in resolved-cfg and type(resolved-cfg.cover) != dictionary {
    resolved-cfg.insert("cover", (:))
  }
  if "styling" in resolved-cfg and type(resolved-cfg.styling) != dictionary {
    resolved-cfg.insert("styling", (:))
  }

  // Work around upstream min-book 1.5.1 elegance theme bug where `no-part: "1."`
  // is a string passed to `numbly(..pattern)` when `part == none` and `numbering == auto`.
  if (
    resolved-cfg.at("theme", default: none) == min-book.themes.elegance
    and part == none
    and resolved-cfg.at("numbering", default: auto) == auto
  ) {
    resolved-cfg.insert("numbering", (
      "{1:1}.",
      "{1:1}.{2:1}.",
      "{1:1}.{2:1}.{3:1}.",
      "{1:1}.{2:1}.{3:1}.{4:1}.",
      "{1:1}.{2:1}.{3:1}.{4:1}.{5:1}.",
      "{1:1}.{2:1}.{3:1}.{4:1}.{5:1}.{6:1}.",
    ))
  }

  min-book.book(
    title: safe-title,
    subtitle: subtitle,
    edition: edition,
    volume: volume,
    authors: safe-authors,
    date: safe-date,
    cover: cover,
    titlepage: titlepage,
    catalog: catalog,
    errata: errata,
    dedication: dedication,
    acknowledgements: acknowledgements,
    epigraph: epigraph,
    toc: toc,
    part: part,
    chapter: chapter,
    cfg: resolved-cfg,
    doc,
  )
}
