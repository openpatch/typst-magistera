// praesentation.typ - slide deck template built on Polylux + metropolis-polylux

#import "@preview/polylux:0.4.0": slide, toolbox
#import "@preview/metropolis-polylux:0.1.0" as metropolis
#import "common.typ": dezimalkomma

// Re-exported so a single import of `magistera` is enough to build a deck.
#let new-section = metropolis.new-section

// presentation-16-9 page dimensions (297mm x 167mm).
#let slide-w = 297mm
#let slide-h = 167mm

// Wraps metropolis.focus: when the A4 panel is active (page wider than
// slide-w), constrains the page to slide-w so the dark fill and centered
// content cover only the slide area, not the A4 panel. Inlined rather
// than nested because two separate context blocks would each trigger
// their own page break instead of merging into one page.
#let focus(body) = context {
  let page-args = if page.width > slide-w {
    (width: slide-w,)
  } else {
    (:)
  }
  set page(header: none, footer: none, fill: text.fill, margin: 2em, ..page-args)
  set text(fill: page.fill, size: 1.5em)
  set align(center)
  body
}

// Renders a title slide: title, optional subtitle and version line, and the
// metropolis divider.
//
// - a4-panel: when not false, constrains the slide to the original 16:9
//   width so the divider does not extend into the A4 area.
#let titelfolie(titel, untertitel: none, version: none, a4-panel: false) = {
  let page-args = if a4-panel != false { (width: slide-w,) } else { (:) }
  slide[
    #set page(header: none, footer: none, margin: 3em, ..page-args)

    #text(size: 1.3em, weight: "bold")[#titel]
    #if untertitel != none [
      #linebreak()
      #untertitel
    ]

    #metropolis.divider

    #if version != none {
      set text(size: .8em, weight: "light")
      version
    }
  ]
}

// Renders an agenda slide from the metropolis section outline.
#let agendafolie() = {
  slide[
    = Ablauf

    #metropolis.outline
  ]
}

// Draws a paper pattern in the A4 panel area, directly on the page
// background. No border, no fill — the pattern alone defines the area.
//
// - typ: "grid"/"lineatur-22" (5mm squares), "dots"/"lineatur-gr"
//   (5mm dot grid), "lines"/"lineatur-21" (9mm horizontal lines);
//   non-string values draw nothing
// - x: x-offset from the page left edge
// - w: panel width
// - h: panel height
#let a4-pattern(typ, x, w, h) = {
  if type(typ) != str { return }
  let g = luma(78%)
  let cell = 5mm
  let cols = int(w / cell) + 1
  let rows = int(h / cell) + 1
  if typ == "grid" or typ == "lineatur-22" {
    for i in range(0, cols) {
      place(left + top, dx: x + i * cell, dy: 0pt,
        line(start: (0pt, 0pt), end: (0pt, h), stroke: 0.3pt + g))
    }
    for j in range(0, rows) {
      place(left + top, dx: x, dy: j * cell,
        line(length: w, stroke: 0.3pt + g))
    }
  } else if typ == "dots" or typ == "lineatur-gr" {
    place(left + top, dx: x, dy: 0pt,
      line(start: (0pt, 0pt), end: (0pt, h), stroke: 0.5pt + g))
    for i in range(0, cols) {
      for j in range(0, rows) {
        place(left + top, dx: x + i * cell, dy: j * cell,
          circle(radius: 1pt, fill: g, stroke: none))
      }
    }
  } else if typ == "lines" or typ == "lineatur-21" {
    place(left + top, dx: x, dy: 0pt,
      line(start: (0pt, 0pt), end: (0pt, h), stroke: 0.5pt + g))
    let lrows = int(h / 9mm) + 1
    for j in range(0, lrows) {
      place(left + top, dx: x, dy: j * 9mm,
        line(length: w, stroke: 0.3pt + g))
    }
  }
}

// Sets up a slide deck: applies the metropolis theme and, unless disabled,
// renders a title slide (when `titel` is given) and an agenda slide from the
// section outline, followed by the rest of the deck.
//
// - titel/untertitel/version: shown on the title slide (skipped if `titel`
//   is `none`)
// - agenda: whether to render the agenda slide before the rest of the deck
// - a4-panel: false (no panel), true (blank panel), or a string for a
//   paper pattern: "grid"/"lineatur-22" (5mm squares), "dots"/"lineatur-gr"
//   (dot grid), "lines"/"lineatur-21" (9mm lines). The slides stay untouched
//   at 16:9; the A4-proportioned area to the right is for live annotation.
#let praesentation(
  titel: none,
  untertitel: none,
  version: none,
  agenda: true,
  a4-panel: false,
  body,
) = {
  let a4-args = if a4-panel != false {
    let a4-w = slide-h * (210 / 297)
    // Constrained header: same look as metropolis.slide-title-header but
    // width capped at slide-w so the teal bar does not extend into the A4
    // area. full-width-block would read page.margin and span the full page.
    let constrained-header = toolbox.next-heading(h => {
      show: move.with(dx: -1em)
      block(
        width: slide-w,
        fill: text.fill,
        inset: 1em,
        {
          set align(horizon)
          set text(fill: page.fill, size: 1.2em)
          strong(h)
        },
      )
    })
    (
      width: slide-w + a4-w,
      margin: (top: 3em, left: 1em, right: a4-w + 1em, bottom: 1em),
      header: constrained-header,
      background: {
        a4-pattern(a4-panel, slide-w, a4-w, slide-h)
      },
    )
  } else {
    (:)
  }

  show: metropolis.setup
  show: dezimalkomma
  show: it => {
    set page(..a4-args)
    it
  }

  if titel != none {
    titelfolie(titel, untertitel: untertitel, version: version, a4-panel: a4-panel)
  }

  if agenda {
    agendafolie()
  }

  body
}
