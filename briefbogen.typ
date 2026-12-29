// briefbogen.typ - school letterhead template (DIN 5008)

// Lays a letter out according to DIN 5008:2020, with a letterhead (signet and
// wordmark) and a margin column for the school's contact details. The school
// itself is data: build it once with `schuldaten` and pass it as `schule:`.
//
// Form A is the default. Pass `form: "b"` for the 45 mm address field instead.

#import "schule.typ": bild, pruefe-schule

#let font-marginal = ("Verdana", "Liberation Sans")
#let font-text = ("Arial", "Liberation Sans")

// Type area: the wide right margin carries the
// margin column, so the writing line runs from 25 mm to 165 mm.
#let m-links = 25mm
#let m-rechts = 45mm
#let m-oben = 25mm
#let m-unten = 20mm

// DIN 5008:2020 zones, measured from the top edge of the sheet.
#let din = (
  a: (
    anschriftfeld: 27mm, // top of the address field
    anschriftzone: 44.7mm, // start of the recipient's address
    anschriftfeld-ende: 72mm,
    rueck: 38.5mm, // return address
    betreff: 97.4mm, // top of the subject line
    falz: (87mm, 192mm),
  ),
  b: (
    anschriftfeld: 45mm,
    anschriftzone: 62.7mm,
    anschriftfeld-ende: 90mm,
    rueck: 56.5mm, // as in form A, moved down by 18 mm
    betreff: 115.4mm,
    falz: (105mm, 210mm),
  ),
)

#let loch = 148.5mm // punch mark at half the sheet height, same in both forms

// Where the subject line starts when no recipient is set. Without an address
// field there is no window envelope to clear, so the letter may begin right
// below the letterhead - the signet ends at 25.1 mm. Saves some 60 mm, about
// twelve lines, on notices that are handed out rather than posted.
#let betreff-ohne-anschrift = 35mm

// Positions of the letterhead in sheet coordinates. Each `y` is the baseline
// of the first line, because `raster` puts that baseline exactly on the top
// edge of the block; the comment gives the resulting cap height.
#let pos = (
  signet: (x: 25mm, y: 7mm, groesse: 18.1mm),
  wortmarke: (x: 48mm, y: 16.4mm, zeilenabstand: 7.4mm, groesse: 15.5pt), // top 10.6 mm
  fensterzeile: (x: 25mm, groesse: 7pt), // height comes from din.<form>.rueck
  marginal-oben: (x: 169.4mm, y: 9.5mm, breite: 34.7mm), // top 7.3 mm
  marginal-unten: (x: 169.4mm, y: 243.4mm, breite: 32.3mm), // top 241.2 mm
  // The "Bus" block sits 5.6 mm below the last line of the block above it
  // rather than the usual 3.86 mm, to set it apart.
  marginal-unten-bus: (x: 169.4mm, y: 268.4mm), // top 266.2 mm
)

#let zeile-marginal = 11pt // exact line spacing of the margin column
#let zeile-text = 14pt // exact line spacing of the body text
#let zeile-anschrift = 12.9pt // six lines inside the 27.3 mm address zone
#let groesse-marginal = 8pt
#let groesse-text = 10.5pt

// Typst measures a line from cap height to baseline by default, so an exact
// line spacing needs the leading reduced by the cap height of Arial 10.5 pt.
#let versalhoehe-text = 7.51pt

// Places content in sheet coordinates; `place` starts at the corner of the
// type area, hence the shift.
#let bei(x, y, inhalt) = place(
  top + left,
  dx: x - m-links,
  dy: y - m-oben,
  inhalt,
)

// Puts text on an exact baseline grid. Setting both text edges to 0 pt makes
// the line height independent of the font, so the advance is exactly
// `abstand` and the first baseline lands on the top edge of the block.
#let raster(abstand, groesse, inhalt) = {
  set text(size: groesse, top-edge: 0pt, bottom-edge: 0pt)
  set par(leading: abstand, spacing: abstand, justify: false)
  inhalt
}

// A labelled field of the margin column. Without a value the label is
// dropped too - no empty line is left behind, the fields below move up.
#let feld(beschriftung, wert) = if wert == none {
  ()
} else {
  ((fett: beschriftung), wert)
}

// One margin column from a list of lines. An entry is either `none` for a
// blank line, a dictionary (fett: "...") for a bold line, or plain content.
#let marginal-block(zeilen) = {
  raster(zeile-marginal, groesse-marginal)[
    #set text(font: font-marginal, lang: "de")
    #for (i, z) in zeilen.enumerate() {
      if i > 0 { linebreak() }
      if z == none {
        // blank line
      } else if type(z) == dictionary {
        strong(z.fett)
      } else {
        z
      }
    }
  ]
}

// Signet and wordmark, shared with `dokument`. Without a signet the wordmark
// moves to the left margin; without a `traeger` it has a single line.
//
// - bei: places content in sheet coordinates, `(x, y, content) => ...`
#let kopfmarke(schule, bei) = {
  if schule.signet != none {
    bei(pos.signet.x, pos.signet.y, bild(schule.signet, width: pos.signet.groesse))
  }
  let x = if schule.signet != none { pos.wortmarke.x } else { pos.signet.x }
  bei(x, pos.wortmarke.y, {
    set text(font: schule.schrift-wortmarke, lang: "de")
    raster(
      pos.wortmarke.zeilenabstand,
      pos.wortmarke.groesse,
      (schule.traeger, schule.name).filter(z => z != none).join(linebreak()),
    )
  })
}

// Head and both margin columns - the fixed part of page one.
#let briefkopf(schule, datum: none, az: none, email: none) = {
  kopfmarke(schule, bei)

  bei(
    pos.marginal-oben.x,
    pos.marginal-oben.y,
    block(
      width: pos.marginal-oben.breite,
      marginal-block((
        ..if schule.traeger != none { ((fett: schule.traeger),) },
        ..schule.zusaetze,
        ..if schule.profile != none { (schule.profile,) },
        none,
        ..(schule.strasse, schule.ort).filter(z => z != none),
        none,
        ..feld("Telefon", schule.telefon),
        ..feld("Fax", schule.fax),
        ..feld("E-Mail", email),
        ..feld("Datum", datum),
        ..feld("AZ", az),
      )),
    ),
  )

  if schule.oeffnungszeiten.len() > 0 { bei(
    pos.marginal-unten.x,
    pos.marginal-unten.y,
    block(
      width: pos.marginal-unten.breite,
      marginal-block((
        (fett: "Öffnungszeiten"),
        (fett: "Sekretariat"),
        ..schule.oeffnungszeiten,
      )),
    ),
  ) }

  if schule.bus.len() > 0 { bei(
    pos.marginal-unten-bus.x,
    pos.marginal-unten-bus.y,
    block(
      width: pos.marginal-unten.breite,
      marginal-block(((fett: "Bus"), ..schule.bus)),
    ),
  ) }
}

// Fold marks and the punch mark at the left edge.
#let falzmarken(form) = {
  let strich(y, laenge) = bei(
    5mm,
    y,
    line(length: laenge, stroke: 0.3pt + luma(60%)),
  )
  for y in din.at(form).falz { strich(y, 4mm) }
  strich(loch, 6mm)
}

// Address field: the Zusatz- und Vermerkzone carries any handling note and
// the return address, the Anschriftzone below it the recipient.
#let anschriftfeld(schule, form, empfaenger, vermerk) = {
  let zone = din.at(form)

  // The note goes to the top of the zone so that it collides with neither
  // the return address nor the recipient.
  if vermerk != none {
    bei(m-links, zone.anschriftfeld + versalhoehe-text, {
      set text(font: font-text, size: groesse-text, lang: "de")
      raster(zeile-anschrift, groesse-text, vermerk)
    })
  }

  if schule.fensterzeile != none { bei(pos.fensterzeile.x, zone.rueck + 0.1mm, {
    set text(
      font: font-marginal,
      size: pos.fensterzeile.groesse,
      tracking: 0.1pt,
      lang: "de",
    )
    schule.fensterzeile
  }) }

  if empfaenger != none {
    bei(
      m-links,
      zone.anschriftzone + versalhoehe-text,
      block(
        width: 85mm,
        height: zone.anschriftfeld-ende - zone.anschriftzone,
        raster(zeile-anschrift, groesse-text)[
          #set text(font: font-text, lang: "de")
          #empfaenger
        ],
      ),
    )
  }
}

// Sets up a letter on the school letterhead.
//
// - schule: school data from `schuldaten` (required)
// - empfaenger: recipient's address, at most six lines separated by `\`
// - vermerk: handling note in the Vermerkzone, e.g. [Einschreiben]
// - datum: date in the margin column; today's date unless given
// - az: reference number in the margin column
// - email: e-mail address in the margin column
// - betreff: subject line, set bold without a "Betreff:" label
// - anrede: salutation
// - gruss: complimentary close
// - unterschrift: name and role below the space left for the signature
// - anlagen: list of enclosures
// - verteiler: list of further recipients
// - betreff-oben: height of the subject line; `auto` follows the form, or
//   `betreff-ohne-anschrift` when there is no recipient
// - form: DIN 5008 form, "a" (default) or "b"
// - marken: whether to draw the fold and punch marks
//
// Leaving `datum`, `az` or `email` at `none` drops their label as well.
// Without `empfaenger` the whole address field is omitted - return address and
// `vermerk` included, since both belong to the window envelope - and subject
// and body move up to `betreff-ohne-anschrift`.
#let briefbogen(
  schule: none,
  empfaenger: none,
  vermerk: none,
  datum: auto,
  az: none,
  email: none,
  betreff: none,
  betreff-oben: auto,
  anrede: [Sehr geehrte Damen und Herren,],
  gruss: [Mit freundlichen Grüßen],
  unterschrift: none,
  anlagen: (),
  verteiler: (),
  form: "a",
  marken: true,
  body,
) = {
  pruefe-schule(schule, "briefbogen")

  let datum = if datum == auto {
    datetime.today().display("[day].[month].[year]")
  } else { datum }

  set page(
    paper: "a4",
    margin: (left: m-links, right: m-rechts, top: m-oben, bottom: m-unten),
    // DIN 5008 numbers continuation pages; page one stays clear.
    footer: context {
      if counter(page).final().first() > 1 and here().page() > 1 {
        set align(right)
        set text(font: font-text, size: 9pt)
        [Seite #here().page() von #counter(page).final().first()]
      }
    },
  )

  set text(font: font-text, size: groesse-text, lang: "de", hyphenate: false)
  // Exactly 14 pt between lines, one blank line between paragraphs.
  set par(
    justify: false,
    leading: zeile-text - versalhoehe-text,
    spacing: 2 * zeile-text - versalhoehe-text,
  )

  briefkopf(schule, datum: datum, az: az, email: email)
  if empfaenger != none {
    anschriftfeld(schule, form, empfaenger, vermerk)
  }
  if marken { falzmarken(form) }

  // With a recipient the subject line starts at the height DIN 5008
  // prescribes, without one directly below the letterhead.
  let oben = if betreff-oben != auto {
    betreff-oben
  } else if empfaenger != none {
    din.at(form).betreff
  } else {
    betreff-ohne-anschrift
  }
  v(oben - m-oben, weak: false)

  if betreff != none {
    text(size: 14pt, weight: "bold", betreff)
    v(zeile-text, weak: false) // two blank lines down to the salutation
  }

  if anrede != none {
    anrede
    parbreak()
  }

  body

  // The close keeps one blank line above it. Signature space, enclosures and
  // distribution list are set with line breaks so that the text stays on the
  // baseline grid.
  if gruss != none or unterschrift != none or anlagen.len() > 0 or verteiler.len() > 0 {
    parbreak()
    if gruss != none { gruss }

    if unterschrift != none {
      for _ in range(4) { linebreak() } // three blank lines for the signature
      unterschrift
    }

    if anlagen.len() > 0 {
      for _ in range(3) { linebreak() }
      strong[Anlagen]
      linebreak()
      anlagen.join(linebreak())
    }

    if verteiler.len() > 0 {
      for _ in range(3) { linebreak() }
      strong[Verteiler]
      linebreak()
      verteiler.join(linebreak())
    }
  }
}
