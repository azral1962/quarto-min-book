$if(min-book-resolved.theme-file)$
#import "$min-book-resolved.theme-file$" as _min-book-custom-theme
$endif$
$if(lang)$
#let _min-book-lang = "$lang$".split("-")
#set text(
  lang: _min-book-lang.at(0),
  region: $if(region)$"$region$"$else$if _min-book-lang.len() > 1 { _min-book-lang.at(1) } else { none }$endif$,
)
$elseif(region)$
#set text(region: "$region$")
$endif$
$if(mainfont)$
#set text(font: ("$mainfont$",))
$elseif(brand.typography.base.family)$
#set text(font: $brand.typography.base.family$)
$endif$
$if(fontsize)$
#set text(size: $fontsize$)
$elseif(brand.typography.base.size)$
#set text(size: $brand.typography.base.size$)
$endif$
$if(codefont)$
#show raw: set text(font: ($for(codefont)$"$codefont$",$endfor$))
$elseif(brand.typography.monospace.family)$
#show raw: set text(font: $brand.typography.monospace.family$)
$endif$
$if(mathfont)$
#show math.equation: set text(font: ($for(mathfont)$"$mathfont$",$endfor$))
$endif$
$if(linestretch)$
#set par(leading: $linestretch$ * 0.65em)
$endif$
$if(toc-title)$
#set outline(title: [$toc-title$])
$endif$
$if(toc-depth)$
#set outline(depth: $toc-depth$)
$endif$
$if(toc-indent)$
#set outline(indent: $toc-indent$)
$endif$

#show: doc => quarto-min-book(
  title: $if(title)$[$title$]$else$""$endif$,
$if(subtitle)$
  subtitle: [$subtitle$],
$endif$
$if(by-author)$
  authors: ($for(by-author)$$if(it.name.literal)$"$it.name.literal$",$endif$$endfor$),
$endif$
$if(date)$
  date: "$date$",
$endif$
$if(min-book-resolved.edition)$
  edition: $min-book-resolved.edition$,
$endif$
$if(min-book-resolved.volume)$
  volume: $min-book-resolved.volume$,
$endif$
$if(min-book-resolved.cover-none)$
  cover: none,
$elseif(min-book-resolved.cover-image)$
  cover: image("$min-book-resolved.cover-image$"),
$endif$
$if(min-book-resolved.titlepage-none)$
  titlepage: none,
$elseif(min-book-resolved.titlepage-image)$
  titlepage: image("$min-book-resolved.titlepage-image$"),
$endif$
$if(min-book-resolved.catalog-yaml)$
  catalog: yaml("$min-book-resolved.catalog-yaml$"),
$elseif(min-book-resolved.catalog-toml)$
  catalog: toml("$min-book-resolved.catalog-toml$"),
$elseif(min-book-resolved.catalog-map)$
  catalog: (
$if(min-book-resolved.catalog-map.id)$
    id: [$min-book-resolved.catalog-map.id$],
$endif$
$if(min-book-resolved.catalog-map.place)$
    place: "$min-book-resolved.catalog-map.place$",
$endif$
$if(min-book-resolved.catalog-map.publisher)$
    publisher: "$min-book-resolved.catalog-map.publisher$",
$endif$
$if(min-book-resolved.catalog-map.isbn)$
    isbn: "$min-book-resolved.catalog-map.isbn$",
$endif$
$if(min-book-resolved.catalog-map.subjects)$
    subjects: ($for(min-book-resolved.catalog-map.subjects)$"$it$",$endfor$),
$endif$
$if(min-book-resolved.catalog-map.access)$
    access: ($for(min-book-resolved.catalog-map.access)$"$it$",$endfor$),
$endif$
$if(min-book-resolved.catalog-map.ddc)$
    ddc: [$min-book-resolved.catalog-map.ddc$],
$endif$
$if(min-book-resolved.catalog-map.udc)$
    udc: [$min-book-resolved.catalog-map.udc$],
$endif$
$if(min-book-resolved.catalog-map.before)$
    before: [$min-book-resolved.catalog-map.before$],
$endif$
$if(min-book-resolved.catalog-map.after)$
    after: [$min-book-resolved.catalog-map.after$],
$endif$
$if(min-book-resolved.catalog-map.bib-style)$
    bib-style: "$min-book-resolved.catalog-map.bib-style$",
$endif$
  ),
$endif$
$if(min-book.errata)$
  errata: [$min-book.errata$],
$endif$
$if(min-book.dedication)$
  dedication: [$min-book.dedication$],
$endif$
$if(min-book.acknowledgements)$
  acknowledgements: [$min-book.acknowledgements$],
$endif$
$if(min-book-resolved.epigraph-map)$
  epigraph: quote(block: true$if(min-book-resolved.epigraph-map.attribution)$, attribution: [$min-book-resolved.epigraph-map.attribution$]$endif$)[$min-book-resolved.epigraph-map.text$],
$elseif(min-book-resolved.epigraph-content)$
  epigraph: [$min-book-resolved.epigraph-content$],
$endif$
  toc: $if(toc)$true$else$false$endif$,
$if(min-book-resolved.part-none)$
  part: none,
$elseif(min-book-resolved.part-custom)$
  part: "$min-book-resolved.part-custom$",
$endif$
$if(min-book-resolved.chapter-none)$
  chapter: none,
$elseif(min-book-resolved.chapter-custom)$
  chapter: "$min-book-resolved.chapter-custom$",
$endif$
  cfg: (
$if(min-book-resolved.theme-file)$
    theme: _min-book-custom-theme,
$elseif(min-book-resolved.theme-builtin)$
    theme: "$min-book-resolved.theme-builtin$",
$endif$
$if(min-book-resolved.numbering-none)$
    numbering: none,
$elseif(min-book-resolved.numbering-list)$
    numbering: ($for(min-book-resolved.numbering-list)$"$it$",$endfor$),
$elseif(min-book-resolved.numbering-str)$
    numbering: "$min-book-resolved.numbering-str$",
$endif$
$if(min-book-resolved.transl-file)$
    transl: read("$min-book-resolved.transl-file$"),
$elseif(min-book-resolved.transl-map)$
    transl: ($for(min-book-resolved.transl-map/pairs)$"$it.key$": read("$it.value$"),$endfor$),
$endif$
$if(min-book-resolved.std-toc)$
    std-toc: $min-book-resolved.std-toc$,
$endif$
$if(min-book-resolved.chapter-continuous)$
    chapter-continuous: $min-book-resolved.chapter-continuous$,
$endif$
$if(min-book-resolved.two-sided)$
    two-sided: $min-book-resolved.two-sided$,
$endif$
$if(min-book-resolved.paper-friendly)$
    paper-friendly: $min-book-resolved.paper-friendly$,
$endif$
$if(min-book-resolved.notes-page)$
    notes-page: $min-book-resolved.notes-page$,
$endif$
$if(min-book-resolved.draft)$
    draft: $min-book-resolved.draft$,
$endif$
    cover: (
$if(min-book-resolved.cover-back)$
      back: $min-book-resolved.cover-back$,
$endif$
$if(min-book-resolved.cover-flavor)$
      flavor: "$min-book-resolved.cover-flavor$",
$endif$
$if(min-book-resolved.cover-opt-image)$
      image: image("$min-book-resolved.cover-opt-image$"),
$endif$
$if(min-book-resolved.cover-publisher-image)$
      publisher: image("$min-book-resolved.cover-publisher-image$"),
$elseif(min-book-resolved.cover-publisher-content)$
      publisher: [$min-book-resolved.cover-publisher-content$],
$endif$
$if(min-book-resolved.cover-page-expr)$
      page: $min-book-resolved.cover-page-expr$,
$elseif(min-book-resolved.cover-page-color)$
      page: _min-book-parse-color("$min-book-resolved.cover-page-color$"),
$endif$
$if(min-book-resolved.cover-title-expr)$
      title: $min-book-resolved.cover-title-expr$,
$elseif(min-book-resolved.cover-title-color)$
      title: _min-book-parse-color("$min-book-resolved.cover-title-color$"),
$endif$
$if(min-book-resolved.cover-text-expr)$
      text: $min-book-resolved.cover-text-expr$,
$elseif(min-book-resolved.cover-text-color)$
      text: _min-book-parse-color("$min-book-resolved.cover-text-color$"),
$endif$
    ),
    styling: (
$if(min-book-resolved.styling-reset)$
      reset: $min-book-resolved.styling-reset$,
$endif$
$if(min-book-resolved.styling-flavor)$
      flavor: "$min-book-resolved.styling-flavor$",
$endif$
$if(min-book-resolved.styling-divider-spacing)$
      divider-spacing: $min-book-resolved.styling-divider-spacing$,
$endif$
    ),
  ),
  doc,
)

$if(margin-geometry)$
// Configure marginalia page geometry for book context
#import "@preview/marginalia:0.3.1" as marginalia

#show: marginalia.setup.with(
  inner: (
    far: $margin-geometry.inner.far$,
    width: $margin-geometry.inner.width$,
    sep: $margin-geometry.inner.separation$,
  ),
  outer: (
    far: $margin-geometry.outer.far$,
    width: $margin-geometry.outer.width$,
    sep: $margin-geometry.outer.separation$,
  ),
  top: $if(margin.top)$$margin.top$$else$1.25in$endif$,
  bottom: $if(margin.bottom)$$margin.bottom$$else$1.25in$endif$,
  book: true,
  clearance: $margin-geometry.clearance$,
)
$endif$
