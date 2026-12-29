// common.typ - shared building blocks for the magistera document templates

// Header used by `arbeitsblatt` and `klausur`: an optional name field on the
// left, and a "Fach Kurs"-style label on the right.
#let kopfzeile(fach: none, kurs: none, namensfeld: true) = {
  set text(size: 9pt)
  if namensfeld [
    Name: #box(width: 6cm, stroke: (bottom: 0.5pt), inset: (bottom: 2pt))[#h(1fr)]
  ]
  h(1fr)
  let label = (fach, kurs).filter(part => part != none).join(" ")
  if label != "" [
    #label
  ]
}

// Footer used by `arbeitsblatt`: free content on the left (e.g. a date or
// version string) and on the right (e.g. a license symbol), mirroring the
// ifoot/ofoot pattern of the LaTeX `schule` package.
#let fusszeile(links: none, rechts: none) = {
  set text(size: 8pt)
  links
  h(1fr)
  rechts
}

// Renders decimal numbers in math mode with a German decimal comma instead
// of a decimal point (e.g. `3.14` -> `3,14`), without touching numbering
// dots elsewhere.
#let dezimalkomma(body) = {
  show math.equation: it => {
    show regex("\d+\.\d+"): it => {
      show ".": { "," + h(0pt) }
      it
    }
    it
  }
  body
}

// Karierte-Papier placeholder (n x n squares of side length zellgroesse), for
// worksheets/slides that leave room for handwritten work.
#let karopapier(zellgroesse: 0.4cm, n: 16) = table(
  columns: (zellgroesse,) * n,
  rows: (zellgroesse,) * n,
  stroke: 0.3pt + gray,
  ..range(n * n).map(_ => []),
)

// Liniertes-Papier placeholder (n lines spaced abstand apart).
#let linienpapier(abstand: 1cm, n: 3) = {
  for _ in range(n) {
    v(abstand)
    line(length: 100%, stroke: 0.4pt + gray)
  }
}
