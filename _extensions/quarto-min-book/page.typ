$if(papersize)$
#set page(paper: "$papersize$")
$endif$
$if(margin-geometry)$
// Margins handled by marginalia.setup in typst-show.typ AFTER min-book
$elseif(margin)$
#set page(margin: ($for(margin/pairs)$$margin.key$: $margin.value$,$endfor$))
$endif$
$if(columns)$
#set page(columns: $columns$)
$endif$
