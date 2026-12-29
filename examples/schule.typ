// A fictional school, used by the examples.
#import "../lib.typ": schuldaten

#let musterschule = schuldaten(
  name: "Gesamtschule Musterstadt",
  stadt: "Musterstadt",
  traeger: "Stadt Musterstadt",
  zusaetze: ("Städtische Gesamtschule", "Sek I und II"),
  strasse: "Musterstraße 1",
  ort: "12345 Musterstadt",
  telefon: "01234 567-0",
  fensterzeile: "Gesamtschule Musterstadt • Musterstr. 1 • 12345 Musterstadt",
  oeffnungszeiten: ("Mo-Fr", "07:30 bis 14:00 Uhr"),
  logo: read("logo.svg", encoding: none),
  signet: read("logo.svg", encoding: none),
)
