// Page chrome for the HTML bundle: <head>, sidebar table of contents, prev/next links.

#let site-title = "Linear Algebra and Multivariable Calculus"
#let pdf-url = "https://web.evanchen.cc/textbooks/lamv.pdf"

#let _a(href, body, ..attrs) = html.elem("a", attrs: (href: href, ..attrs.named()), body)

#let _pagenav(prev, next) = html.elem("nav", attrs: (class: "pagenav"), {
  if prev != none { _a(prev.at(0), [← #prev.at(1)], rel: "prev", class: "prev") }
  if next != none { _a(next.at(0), [#next.at(1) →], rel: "next", class: "next") }
})

// NOTE: Typst 0.15 doesn't support footnotes with a custom <html>/<head>/<body>,
// so we let Typst generate those (it fills in <title> from the document title)
// and put the stylesheet link at the top of <body>, which HTML5 permits.
#let _shell(title, prev, next, body) = {
  // Headings can contain references (e.g. "Application 1: @eqn-magnitudes gives ..."),
  // which would become links nested inside the outline entry's own link (invalid HTML,
  // which browsers split apart). Keep only the entry's link to its heading.
  show outline.entry: it => {
    show link: l => if l.dest == it.element.location() { l } else { l.body }
    it
  }
  {
    html.link(rel: "stylesheet", href: "style.css")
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
        May be broken. #link(pdf-url)[Read actual PDF]
      ]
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

/// One chapter (or part intro) page.
#let site-page(file, title: none, prev: none, next: none, body) = document(
  file,
  title: if title == none { site-title } else { title + " — " + site-title },
  _shell(title, prev, next, body),
)

/// Landing page: title, warning, cover art.
#let index-page(prev: none, next: none) = document(
  "index.html",
  title: site-title,
  _shell(none, prev, next, {
    html.elem("header", attrs: (class: "titleblock"), {
      html.elem("h1", site-title)
      html.elem("p", attrs: (class: "subtitle"))[Notes from MIT's 18.02 course in fall 2024]
      html.elem("p", attrs: (class: "author"))[Evan Chen]
    })
    html.elem("div", attrs: (class: "warning-box"))[
      *Warning!*
      This is an ad-hoc web build made using
      #link("https://typst.app/docs/reference/html/")[experimental HTML export in Typst 0.15]
      together with duct tape and prayers.
      It is likely very rough; some content and layout is likely to be lost in translation.
      If possible, *consider using the actual PDF* instead: #link(pdf-url).
    ]
    html.elem("img", attrs: (src: "cover.jpg", alt: "Cover art", class: "cover"))
  }),
)

/// Full table of contents, on its own page.
#let toc-page(prev: none, next: none) = document(
  "toc.html",
  title: "Table of contents — " + site-title,
  _shell(none, prev, next, {
    html.elem("h2")[Table of contents]
    outline(title: none, indent: 2em)
  }),
)

/// Render chapter images as <img src="figures/..."> pointing at bundle assets
/// (emitted by gen.py) rather than inlining them as data URIs.
#let external-images(body) = {
  show image: it => {
    if type(it.source) == str and (it.source.starts-with("figures/") or it.source.starts-with("media/")) {
      let attrs = (src: it.source, alt: if it.alt == none { "" } else { it.alt }, loading: "lazy")
      if type(it.width) == ratio { attrs.insert("style", "width: " + repr(it.width)) }
      html.elem("img", attrs: attrs)
    } else { it }
  }
  body
}
