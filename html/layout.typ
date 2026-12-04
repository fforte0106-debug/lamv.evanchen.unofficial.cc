#let site-title = "Linear Algebra and Multivariable Calculus"
#let pdf-url = "https://web.evanchen.cc/textbooks/lamv.pdf"
#let source-url = "https://github.com/vEnhance/lamv.evanchen.cc"

#let _a(href, body, ..attrs) = html.elem("a", attrs: (href: href, ..attrs.named()), body)

#let _pagenav(prev, next) = html.elem("nav", attrs: (class: "pagenav"), {
  if prev != none { _a(prev.at(0), [← #prev.at(1)], rel: "prev", class: "prev") }
  if next != none { _a(next.at(0), [#next.at(1) →], rel: "next", class: "next") }
})

// NOTE: Typst 0.15 doesn't support footnotes with a custom <html>/<head>/<body>,
// so we let Typst generate those and put the stylesheet link at the top of <body>
#let _shell(title, prev, next, body) = {
  // de-nest nested headings
  show outline.entry: it => {
    show link: l => if l.dest == it.element.location() { l } else { l.body }
    it
  }
  {
    html.link(rel: "stylesheet", href: "style.css")
    html.link(rel: "icon", href: "https://web.evanchen.cc/favicon.ico")
    // Fetch the math font early, so it's usually there before the first layout.
    html.elem("link", attrs: (
      rel: "preload",
      href: "fonts/LibertinusMath-Regular.woff2",
      "as": "font",
      type: "font/woff2",
      crossorigin: "anonymous",
    ))
    html.elem("input", attrs: (type: "checkbox", id: "toc-toggle", class: "toc-toggle"))
    html.elem("label", attrs: ("for": "toc-toggle", class: "toc-button"))[☰ Contents]
    html.elem("nav", attrs: (class: "sidebar"), {
      html.elem("p", attrs: (class: "sidebar-title"), _a("index.html", site-title))
      html.elem("div", attrs: (class: "warning-box sidebar-warning"))[
        *Warning:* Experimental auto-generated HTML!
      ]
      html.elem("p", attrs: (class: "sidebar-pdf-link"), _a(pdf-url)[Open full PDF])
      html.elem("p", attrs: (class: "sidebar-toc-link"), _a("toc.html")[Full table of contents])
      outline(title: none, depth: 1)
    })
    html.elem("main", {
      _pagenav(prev, next)
      body
      _pagenav(prev, next)
    })
  }
}

#let site-page(file, title: none, prev: none, next: none, body) = document(
  file,
  title: if title == none { site-title } else { title + " — " + site-title },
  _shell(title, prev, next, body),
)

#let index-page(prev: none, next: none) = document(
  "index.html",
  title: site-title,
  _shell(none, prev, next, {
    html.elem("header", attrs: (class: "titleblock"), {
      html.elem("h1", site-title)
      html.elem("p", attrs: (class: "subtitle"))[Notes from MIT's 18.02 course in fall 2024]
      html.elem("p", attrs: (class: "author"))[Evan Chen]
    })
    html.elem("div", attrs: (class: "buttons"), {
      _a(pdf-url, class: "button")[PDF]
      _a("toc.html", class: "button")[HTML]
      _a(source-url, class: "button")[Git]
    })
    html.elem("img", attrs: (src: "cover.jpg", alt: "Cover art", class: "cover"))
  }),
)

#let toc-page(prev: none, next: none) = document(
  "toc.html",
  title: "Table of contents — " + site-title,
  _shell(none, prev, next, {
    html.elem("h2")[Warning!]
    html.elem("p")[
      This is an ad-hoc web build made using
      #link("https://typst.app/docs/reference/html/")[experimental HTML export in Typst 0.15],
      then monkey-patched together with duct tape and prayers.
      It is rough. Some content and layout are likely to be lost in translation.
    ]
    html.elem("p")[
      If possible, *consider using the actual PDF* instead: #link(pdf-url).
    ]
    html.elem("h2")[Table of contents]
    outline(title: none, indent: 2em)
  }),
)

/// Typst stores image sizes as `relative` (e.g. `60% + 0pt`, `0% + 311.81pt`);
/// convert to CSS, or none for `auto`.
#let _css-size(v) = {
  if type(v) == relative {
    if v.length == 0pt { repr(v.ratio) } else if v.ratio == 0% { repr(v.length) } else {
      "calc(" + repr(v.ratio) + " + " + repr(v.length) + ")"
    }
  } else if type(v) in (ratio, length) { repr(v) } else { none }
}

/// Render chapter images as <img src="figures/..."> pointing at bundle assets
#let external-images(body) = {
  show image: it => {
    if type(it.source) == str and (it.source.starts-with("figures/") or it.source.starts-with("media/")) {
      let attrs = (src: it.source, alt: if it.alt == none { "" } else { it.alt }, loading: "lazy")
      let css = ()
      let w = _css-size(it.width)
      let h = _css-size(it.height)
      if w != none { css.push("width: " + w) }
      if h != none { css.push("height: " + h) }
      if css.len() > 0 { attrs.insert("style", css.join("; ")) }
      html.elem("img", attrs: attrs)
    } else { it }
  }
  body
}

/// ctheorems renders a theorem reference as `link(thm.loc, thm.number)` using values read
/// back from a `state`, so the link's content keeps changing for several layout passes.
/// Each change gives the link a fresh location whose page isn't known yet, and across the
/// whole bundle this doesn't settle within Typst's five passes; bundle export then fails
/// with "failed to resolve cross-link". Wrapping the whole reference in one outer link
/// (and dropping ctheorems' inner link) avoids this.
#let stable-thm-links(body) = {
  show ref: it => {
    let el = it.element
    if el == none or el.func() != figure or el.kind != "thm-env" { return it }
    let target = el.location()
    link(target, { show link: l => l.body; it })
  }
  body
}

/// Typst's HTML export flattens `grid` into a bare <div> with no columns, so every cell
/// stacks vertically. Emit a CSS grid instead, keeping the column count, per-column
/// horizontal alignment, and gutters. Column gutters can vary per column (e.g. pairing
/// each image with its caption), which CSS `column-gap` can't express, so each one
/// becomes right padding on the cells before it.
#let css-grids(body) = {
  show grid: it => {
    let n = if type(it.columns) == int { it.columns } else { it.columns.len() }
    let pick(v, i) = if type(v) == array { if v.len() == 0 { none } else { v.at(calc.rem(i, v.len())) } } else { v }
    let gap(v) = { let c = _css-size(v); if c == none { "0pt" } else { c } }
    let justify(a) = if a == none or type(a) == function { "center" } else {
      let x = if type(a) == alignment and a.axis() == "vertical" { none } else { a.x }
      if x == left or x == start { "start" } else if x == right or x == end { "end" } else { "center" }
    }
    let style = (
      "display: grid",
      "grid-template-columns: repeat(" + str(n) + ", auto)",
      "justify-content: safe center",
      "overflow-x: auto",
      "align-items: center",
      "row-gap: " + gap(pick(it.row-gutter, 0)),
    ).join("; ")
    html.elem("div", attrs: (class: "grid", style: style), {
      for (i, c) in it.children.enumerate() {
        let body = if c.func() == grid.cell { c.body } else { c }
        let col = calc.rem(i, n)
        let cell-style = "justify-self: " + justify(pick(it.align, col))
        if col < n - 1 { cell-style += "; padding-right: " + gap(pick(it.column-gutter, col)) }
        html.elem("div", attrs: (style: cell-style), body)
      }
    })
  }
  body
}
