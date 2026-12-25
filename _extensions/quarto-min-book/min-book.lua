-- min-book.lua
-- Quarto Lua filter for the @preview/min-book:1.5.1 Typst book format.
-- Runs in two passes:
--   1. Scan book file metadata to detect book mode and whether parts exist.
--   2. Resolve `min-book:` YAML metadata into `min-book-resolved` for Pandoc
--      templates, transform book parts/chapters/appendices, and handle
--      convenience divs/spans (.appendices, .annexes, .endnote).

if not quarto.doc.is_format("typst") then
  return {}
end

local is_book = false
local has_parts = false
local appendix_started = false

local function str(v)
  if v == nil then
    return ""
  end
  return pandoc.utils.stringify(v)
end

local function is_false_or_none(v)
  if v == false then
    return true
  end
  if v == nil then
    return false
  end
  local s = str(v)
  return s == "none" or s == "false"
end

local function set_bool_str(resolved, key, v)
  if v == true then
    resolved[key] = pandoc.MetaString("true")
  elseif v == false then
    resolved[key] = pandoc.MetaString("false")
  end
end

local function is_image_path(s)
  local lower = s:lower()
  return lower:match("%.png$") ~= nil
    or lower:match("%.jpg$") ~= nil
    or lower:match("%.jpeg$") ~= nil
    or lower:match("%.svg$") ~= nil
    or lower:match("%.webp$") ~= nil
    or lower:match("%.gif$") ~= nil
    or lower:match("%.pdf$") ~= nil
end

local function typst_escape(s)
  return (s:gsub("\\", "\\\\"):gsub('"', '\\"'))
end

local string_dict_keys = {
  font = true,
  weight = true,
  style = true,
  paper = true,
  numbering = true,
}

local color_dict_keys = {
  fill = true,
  stroke = true,
}

local function is_map(v)
  return v ~= nil and pandoc.utils.type(v) == "table"
end

local function format_typst_dict_val(k, v)
  if is_map(v) then
    local parts = {}
    for mk, mv in pairs(v) do
      table.insert(parts, mk .. ": " .. format_typst_dict_val(mk, mv))
    end
    return "(" .. table.concat(parts, ", ") .. ",)"
  elseif v == true or v == false then
    return tostring(v)
  elseif color_dict_keys[k] then
    return '_min-book-parse-color("' .. typst_escape(str(v)) .. '")'
  elseif string_dict_keys[k] then
    return '"' .. typst_escape(str(v)) .. '"'
  else
    return str(v)
  end
end

-- Pass 1: Scan document headers with file metadata to detect book mode & parts.
local scan_filter = {
  Header = function(_)
    local fs = quarto.doc.file_metadata()
    if fs ~= nil and fs.file ~= nil then
      is_book = true
      if fs.file.bookItemType == "part" then
        has_parts = true
      end
    end
    return nil
  end,
}

-- Pass 2: Resolve metadata and transform headings, divs, and spans.
local transform_filter = {
  Meta = function(meta)
    local resolved = {}
    local mb = meta["min-book"]
    local has_mb = is_map(mb)

    if has_mb then
      -- Boolean options
      set_bool_str(resolved, "two-sided", mb["two-sided"])
      set_bool_str(resolved, "paper-friendly", mb["paper-friendly"])
      set_bool_str(resolved, "chapter-continuous", mb["chapter-continuous"])
      set_bool_str(resolved, "std-toc", mb["std-toc"])
      set_bool_str(resolved, "notes-page", mb["notes-page"])
      set_bool_str(resolved, "draft", mb["draft"])

      -- Scalar options
      if mb.edition ~= nil then
        resolved["edition"] = pandoc.MetaString(str(mb.edition))
      end
      if mb.volume ~= nil then
        resolved["volume"] = pandoc.MetaString(str(mb.volume))
      end

      -- Theme (built-in name vs custom .typ module path)
      if mb.theme ~= nil then
        local t = str(mb.theme)
        if t == "stylish" or t == "coffee" or t == "elegance" or t == "default" then
          resolved["theme-builtin"] = pandoc.MetaString(t)
        elseif t ~= "" and t ~= "auto" then
          resolved["theme-file"] = pandoc.MetaString(t)
        end
      end

      -- Part label
      if mb.part ~= nil then
        if is_false_or_none(mb.part) then
          resolved["part-none"] = true
        elseif str(mb.part) ~= "auto" then
          resolved["part-custom"] = pandoc.MetaString(str(mb.part))
        end
      elseif is_book and not has_parts then
        resolved["part-none"] = true
      end

      -- Chapter label
      if mb.chapter ~= nil then
        if is_false_or_none(mb.chapter) then
          resolved["chapter-none"] = true
        elseif str(mb.chapter) ~= "auto" then
          resolved["chapter-custom"] = pandoc.MetaString(str(mb.chapter))
        end
      end

      -- Cover
      if mb.cover ~= nil then
        if is_false_or_none(mb.cover) then
          resolved["cover-none"] = true
        elseif str(mb.cover) ~= "auto" then
          resolved["cover-image"] = pandoc.MetaString(str(mb.cover))
        end
      elseif meta["cover-image"] ~= nil then
        resolved["cover-image"] = pandoc.MetaString(str(meta["cover-image"]))
      end

      -- Title page
      if mb.titlepage ~= nil then
        if is_false_or_none(mb.titlepage) then
          resolved["titlepage-none"] = true
        elseif str(mb.titlepage) ~= "auto" then
          resolved["titlepage-image"] = pandoc.MetaString(str(mb.titlepage))
        end
      end

      -- Heading numbering
      if mb.numbering ~= nil then
        if is_false_or_none(mb.numbering) then
          resolved["numbering-none"] = true
        elseif pandoc.utils.type(mb.numbering) == "List" then
          resolved["numbering-list"] = mb.numbering
        elseif str(mb.numbering) ~= "auto" then
          resolved["numbering-str"] = pandoc.MetaString(str(mb.numbering))
        end
      end

      -- Translations (Fluent file path or map of lang -> file path)
      if mb.transl ~= nil then
        if is_map(mb.transl) then
          resolved["transl-map"] = mb.transl
        elseif str(mb.transl) ~= "auto" then
          resolved["transl-file"] = pandoc.MetaString(str(mb.transl))
        end
      end

      -- Cataloging-in-publication (inline map, .toml path, or .yaml path)
      if mb.catalog ~= nil then
        if is_map(mb.catalog) then
          resolved["catalog-map"] = mb.catalog
        else
          local p = str(mb.catalog)
          if p:lower():match("%.toml$") then
            resolved["catalog-toml"] = pandoc.MetaString(p)
          elseif p ~= "" and p ~= "none" then
            resolved["catalog-yaml"] = pandoc.MetaString(p)
          end
        end
      end

      -- Epigraph (map with text/attribution or plain content/string)
      if mb.epigraph ~= nil then
        if is_map(mb.epigraph) then
          resolved["epigraph-map"] = mb.epigraph
        else
          resolved["epigraph-content"] = mb.epigraph
        end
      end

      -- Cover options (`cfg.cover`)
      if is_map(mb["cover-options"]) then
        local co = mb["cover-options"]
        set_bool_str(resolved, "cover-back", co.back)
        if co.flavor ~= nil then
          resolved["cover-flavor"] = pandoc.MetaString(str(co.flavor))
        end
        if co.image ~= nil then
          resolved["cover-opt-image"] = pandoc.MetaString(str(co.image))
        end
        if co.publisher ~= nil then
          local pub = str(co.publisher)
          if is_image_path(pub) then
            resolved["cover-publisher-image"] = pandoc.MetaString(pub)
          else
            resolved["cover-publisher-content"] = co.publisher
          end
        end
        for _, k in ipairs({ "page", "title", "text" }) do
          if co[k] ~= nil then
            if is_map(co[k]) then
              resolved["cover-" .. k .. "-expr"] = pandoc.MetaInlines({
                pandoc.RawInline("typst", format_typst_dict_val(k, co[k])),
              })
            else
              resolved["cover-" .. k .. "-color"] = pandoc.MetaString(str(co[k]))
            end
          end
        end
      end

      -- Styling options (`cfg.styling`)
      if is_map(mb.styling) then
        local st = mb.styling
        set_bool_str(resolved, "styling-reset", st.reset)
        if st.flavor ~= nil then
          resolved["styling-flavor"] = pandoc.MetaString(str(st.flavor))
        end
        if st["divider-spacing"] ~= nil then
          resolved["styling-divider-spacing"] = pandoc.MetaString(str(st["divider-spacing"]))
        end
      end
    else
      -- Even without `min-book:` block, apply Quarto book / cover-image defaults
      if is_book and not has_parts then
        resolved["part-none"] = true
      end
      if meta["cover-image"] ~= nil then
        resolved["cover-image"] = pandoc.MetaString(str(meta["cover-image"]))
      end
    end

    meta["min-book-resolved"] = pandoc.MetaMap(resolved)
    return meta
  end,

  Header = function(el)
    if not is_book then
      return nil
    end

    local fs = quarto.doc.file_metadata()
    if fs == nil or fs.file == nil or fs.file.bookItemType == nil then
      return nil
    end

    local bookItemType = fs.file.bookItemType

    -- Parts: remove Quarto's auto-added `unnumbered` class so min-book numbers them
    if bookItemType == "part" and el.level == 1 then
      local new_classes = pandoc.List()
      for _, c in ipairs(el.classes) do
        if c ~= "unnumbered" then
          new_classes:insert(c)
        end
      end
      el.classes = new_classes
      return el
    end

    -- Appendices: activate min-book's appendices ambient once
    if bookItemType == "appendix" then
      if not appendix_started then
        appendix_started = true
        local appendixStart = pandoc.RawBlock("typst", "#show: min-book.appendices")
        if el.level == 1 and el.classes:includes("unnumbered") and fs.file.bookItemNumber == nil then
          return appendixStart
        end
        return { appendixStart, el }
      end
      return nil
    end

    -- Chapters in a book with parts: shift heading level by +1 so chapters are level 2
    if bookItemType == "chapter" and has_parts and not appendix_started then
      el.level = math.min(el.level + 1, 6)
      return el
    end

    return nil
  end,

  Div = function(el)
    if el.classes:includes("appendices") then
      el.content:insert(1, pandoc.RawBlock("typst", "#min-book.appendices["))
      el.content:insert(pandoc.RawBlock("typst", "]"))
      return el.content
    end
    if el.classes:includes("annexes") then
      el.content:insert(1, pandoc.RawBlock("typst", "#min-book.annexes["))
      el.content:insert(pandoc.RawBlock("typst", "]"))
      return el.content
    end
    return nil
  end,

  Span = function(el)
    if el.classes:includes("endnote") then
      el.content:insert(1, pandoc.RawInline("typst", "#min-book.note["))
      el.content:insert(pandoc.RawInline("typst", "]"))
      return el.content
    end
    return nil
  end,
}

return {
  Pandoc = function(doc)
    if not quarto.doc.is_format("typst") then
      return nil
    end

    -- Reset per-document state
    is_book = false
    has_parts = false
    appendix_started = false

    -- Pass 1: Scan document headers to detect book mode & whether parts exist
    doc:walk(quarto.utils.combineFilters({
      quarto.utils.file_metadata_filter(),
      scan_filter,
    }))

    -- Resolve `min-book:` metadata into `min-book-resolved`
    doc.meta = transform_filter.Meta(doc.meta)

    -- Pass 2: Transform headings, divs, and spans
    local block_filter = {
      Header = transform_filter.Header,
      Div = transform_filter.Div,
      Span = transform_filter.Span,
    }
    return doc:walk(quarto.utils.combineFilters({
      quarto.utils.file_metadata_filter(),
      block_filter,
    }))
  end,
}
