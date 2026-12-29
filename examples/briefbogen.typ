#import "../lib.typ": *
#import "schule.typ": musterschule

#show: briefbogen.with(
  schule: musterschule,
  empfaenger: [
    Frau \
    Erika Musterfrau \
    Musterstraße 12 \
    12345 Musterstadt
  ],
  datum: "31.08.2026",
  az: "GM/2026-123",
  email: "info@schule.example",
  betreff: [Elternsprechtag am 12. November 2026],
  anrede: [Sehr geehrte Frau Musterfrau,],
  unterschrift: [
    Kim Beispiel \
    Lehrkraft für Mathematik und Informatik
  ],
  anlagen: ([Terminübersicht], [Anfahrtsskizze]),
)

am Donnerstag, dem 12. November 2026, findet von 15:00 bis 19:00 Uhr der
Elternsprechtag statt. Die Anmeldung zu den Einzelgesprächen erfolgt über das
Sekretariat oder über die Klassenleitung.

Bitte bringen Sie zu dem Gespräch die aktuellen Rückmeldungen Ihres Kindes mit.
Für ein Gespräch stehen jeweils zehn Minuten zur Verfügung; längere Anliegen
besprechen wir gern in einem gesonderten Termin.

Sollten Sie an diesem Termin verhindert sein, sprechen Sie uns bitte an — wir
finden eine Alternative.
