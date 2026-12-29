// dokument.typ - plain document under the school letterhead's head

// Same head as `briefbogen` - signet and wordmark of the school - but nothing
// else of the letter form: no margin column, no address field, no fold marks.
// For anything that is handed out rather than posted: notices, handouts,
// minutes, forms. The head comes from `briefbogen.typ`, so
// both heads stay in sync.

#import "briefbogen.typ": font-text, groesse-text, kopfmarke, versalhoehe-text, zeile-text
#import "schule.typ": pruefe-schule

// Type area. The left and top margins are those of the letterhead, because
// the head is placed against them; without a margin column the right margin
// matches the left one, which widens the writing line to 160 mm.
#let m-links = 25mm
#let m-rechts = 25mm
#let m-oben = 25mm
#let m-unten = 20mm

// Where the text starts, measured from the top edge of the sheet. The signet
// ends at 25.1 mm, so this leaves it just under 10 mm of air - the same value
// `briefbogen` uses for a letter without an address field.
#let text-oben = 35mm

// Places content in sheet coordinates; `place` starts at the corner of the
// type area, hence the shift.
#let bei(x, y, inhalt) = place(
  top + left,
  dx: x - m-links,
  dy: y - m-oben,
  inhalt,
)

// Sets up a document on the school's head.
//
// - schule: school data from `schuldaten` (required)
// - titel: title set bold above the body
// - oben: height of the first line, measured from the top edge of the sheet
// - seitenzahlen: whether to number continuation pages; page one stays clear
#let dokument(
  schule: none,
  titel: none,
  oben: text-oben,
  margin: (left: m-links, right: m-rechts, top: m-oben, bottom: m-unten),
  seitenzahlen: true,
  body,
) = {
  pruefe-schule(schule, "dokument")

  set page(
    paper: "a4",
    margin: margin,
    footer: context {
      if seitenzahlen and counter(page).final().first() > 1 and here().page() > 1 {
        set align(right)
        set text(font: font-text, size: 9pt)
        [Seite #here().page() von #counter(page).final().first()]
      }
    },
  )

  set text(font: font-text, size: groesse-text, lang: "de", hyphenate: false)
  // Exactly 14 pt between lines, one blank line between paragraphs - the
  // baseline grid of the letterhead.
  set par(
    justify: false,
    leading: zeile-text - versalhoehe-text,
    spacing: 2 * zeile-text - versalhoehe-text,
  )

  kopfmarke(schule, bei)

  v(oben - m-oben, weak: false)

  if titel != none {
    text(size: 14pt, weight: "bold", titel)
    v(zeile-text, weak: false) // two blank lines down to the body
  }

  body
}
