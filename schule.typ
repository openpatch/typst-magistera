// schule.typ - the school as data: name, address, logo, letterhead details

// Builds the school data that `briefbogen`, `dokument`, `schulkopf` and
// `klausur(schule: ...)` expect. Only `name` is required; what is left out is
// left out of the document, too.
//
// Images are passed as bytes, because a package cannot read files of your
// project: `logo: read("logo.svg", encoding: none)`.
//
// - name: name of the school
// - stadt: town, second line of the exam header
// - logo: school logo for the exam header (bytes)
// - signet: crest or signet at the top left of the letterhead (bytes)
// - traeger: school authority, first line of the wordmark
// - zusaetze: further lines of the margin column (array)
// - profile: profile of the school, one paragraph in the margin column
// - strasse / ort / telefon / fax: contact details in the margin column
// - fensterzeile: return address inside the address field, one short line
// - oeffnungszeiten: lines below "Öffnungszeiten Sekretariat" (array)
// - bus: lines below "Bus" (array)
// - schrift-wortmarke: font or fonts of the wordmark
#let schuldaten(
  name: none,
  stadt: none,
  logo: none,
  signet: none,
  traeger: none,
  zusaetze: (),
  profile: none,
  strasse: none,
  ort: none,
  telefon: none,
  fax: none,
  fensterzeile: none,
  oeffnungszeiten: (),
  bus: (),
  schrift-wortmarke: "Libertinus Serif",
) = {
  assert(name != none, message: "schuldaten: `name` is required")
  (
    name: name,
    stadt: stadt,
    logo: logo,
    signet: signet,
    traeger: traeger,
    zusaetze: zusaetze,
    profile: profile,
    strasse: strasse,
    ort: ort,
    telefon: telefon,
    fax: fax,
    fensterzeile: fensterzeile,
    oeffnungszeiten: oeffnungszeiten,
    bus: bus,
    schrift-wortmarke: schrift-wortmarke,
  )
}

// Fails with a readable message when a template needs a school and got none.
#let pruefe-schule(schule, vorlage) = assert(
  type(schule) == dictionary and "schrift-wortmarke" in schule,
  message: vorlage + ": pass the school as `schule: schuldaten(name: \"...\", ...)`",
)

// An image of the school data.
#let bild(quelle, ..args) = {
  assert(
    type(quelle) == bytes,
    message: "schuldaten: pass images as bytes, e.g. read(\"logo.svg\", encoding: none)",
  )
  image(quelle, ..args)
}
