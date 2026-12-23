// modulo.typ
// Bilder für das Kapitel über Modulorechnung.

#import "@preview/cetz:0.4.2": canvas, draw

// Winkel der Position k auf einer Uhr mit n Positionen (0 oben, im Uhrzeigersinn).
#let uhrwinkel(k, n) = 90deg - k * 360deg / n

// Zifferblatt mit den Zahlen 0, …, n-1. Ein Pfeil zeigt `schritte` Schritte ab `start`.
#let uhrbild(n: 12, start: 9, schritte: 5) = canvas(length: 1cm, {
  import draw: *
  let r = 1.6
  circle((0, 0), radius: r, stroke: 0.8pt)
  for k in range(n) {
    let w = uhrwinkel(k, n)
    line((w, r), (w, r - 0.15), stroke: 0.6pt)
    content((w, r - 0.42), text(size: 9pt)[#k])
  }
  let farbe = rgb("#3060c0")
  arc((0, 0), anchor: "origin", radius: r + 0.3,
    start: uhrwinkel(start, n), delta: -schritte * 360deg / n,
    stroke: 1pt + farbe, mark: (end: ">", fill: farbe))
  let ziel = calc.rem(start + schritte, n)
  content((uhrwinkel(start, n), r + 0.65), text(size: 9pt, fill: farbe)[$#start$])
  content((uhrwinkel(ziel, n), r + 0.65), text(size: 9pt, fill: farbe)[$#ziel$])
})

// Aufgewickelte Uhr: Die ganzen Zahlen liegen auf einer Spirale, die Restklassen
// modulo n auf Strahlen. Außen wächst der Radius pro Umlauf um `abstand`, nach innen
// schrumpft er pro Umlauf um den Faktor `faktor`, sodass die negativen Zahlen
// unendlich oft um den Mittelpunkt kreisen. Hervorgehoben werden die Zahlen in
// `markiert` und die Strahlen der Restklassen in `strahlen` (bei `auto` die
// Restklassen der markierten Zahlen). Ist `streifen` ein Paar (a, b), so markiert ein
// roter Streifen entlang der Spirale die Zahlen a, …, b. Bei `gedreht: true` zeigt die
// Oberkante jeder Zahl nach außen.
#let spiralbild(n: 12, bis: 47, markiert: (14, 23, 37), strahlen: auto, streifen: none,
  abstand: 0.85, faktor: auto, rnull: 1.6, schrift: 10pt, gedreht: true) = canvas(length: 1cm, {
  import draw: *
  let faktor = if faktor == auto { if gedreht { 1.45 } else { 1.7 } } else { faktor }
  // Radius als geglättetes Maximum von 0 und einer Geraden („softplus“):
  // außen linear (archimedische Spirale), innen exponentiell gegen 0.
  let s = abstand / calc.ln(faktor)
  let sp(x) = if x > 30 { x } else { calc.ln(1 + calc.exp(x)) }
  let c = calc.ln(calc.exp(rnull / s) - 1)
  let radius(t) = s * sp(t * abstand / (n * s) + c)
  let punkt(t) = {
    let w = 90deg - t * 360deg / n
    (radius(t) * calc.cos(w), radius(t) * calc.sin(w))
  }
  // Schriftgröße: außen fest, innen begrenzt durch den Abstand der Windungen
  // (radial) und den Abstand benachbarter Zahlen (entlang der Spirale)
  let windung = if gedreht { 30 } else { 14 }
  let groesse(t) = calc.min(schrift / 1pt,
    windung * (radius(t + n / 2) - radius(t - n / 2)), 6 * radius(t)) * 1pt
  let drehung(t) = if gedreht { -t * 360deg / n } else { 0deg }
  let zahl(k) = if k < 0 [−#(-k)] else [#k]
  let rmax = radius(bis) + 0.4
  let farbe = rgb("#3060c0")
  let markierteKlassen = if strahlen == auto { markiert } else { strahlen }
    .map(k => calc.rem-euclid(k, n))

  // Gezeichnete Zahlen mit Schriftgröße (in cm) und den Lücken (in cm), die Spirale
  // und Strahl für sie lassen: halbe Breite entlang der Spirale, halbe Höhe radial.
  let tmin = -12 * n
  let zahlen = range(tmin, bis + 1).map(k => (k, groesse(k) / 1cm))
    .filter(((k, g)) => g >= 1.5pt / 1cm)
  let halbeBreite(k, g) = (0.24 * str(calc.abs(k)).len() + if k < 0 { 0.25 } else { 0 }) * g + 0.03
  let halbeHoehe(k, g) = 0.38 * g + 0.04
  let luecke(k, g) = if gedreht { (halbeBreite(k, g), halbeHoehe(k, g)) } else {
    let m = calc.max(halbeBreite(k, g), halbeHoehe(k, g))
    (m, m)
  }

  // Strahlen der Restklassen; graue Strahlen werden an den Zahlen unterbrochen
  for j in range(n) {
    let w = uhrwinkel(j, n)
    if j in markierteKlassen {
      let b = 8deg
      line((0, 0), (w - b, rmax), (w + b, rmax), close: true, stroke: none,
        fill: farbe.lighten(80%))
    } else {
      let von = 0
      for (k, g) in zahlen.filter(((k, g)) => calc.rem-euclid(k, n) == j) {
        let h = luecke(k, g).at(1)
        if radius(k) - h > von { line((w, von), (w, radius(k) - h), stroke: 0.4pt + luma(80%)) }
        von = radius(k) + h
      }
      line((w, von), (w, rmax), stroke: 0.4pt + luma(80%))
    }
    content((w, rmax + 0.4), angle: drehung(j), text(size: 9pt, fill: luma(45%))[\[#zahl(j)\]])
  }

  // Spirale, an den Zahlen unterbrochen. Die Lücke wird von Bogenlänge in den
  // Parameter t umgerechnet.
  let tempo(t) = {
    let (p, q) = (punkt(t - 0.01), punkt(t + 0.01))
    calc.sqrt(calc.pow(q.at(0) - p.at(0), 2) + calc.pow(q.at(1) - p.at(1), 2)) / 0.02
  }
  let stuecke = ()
  let von = tmin
  for (k, g) in zahlen {
    let d = luecke(k, g).at(0) / tempo(k)
    stuecke.push((von, k - d))
    von = k + d
  }
  stuecke.push((von, bis))
  for (a, e) in stuecke.filter(((a, e)) => e > a) {
    let ts = (a,) + range(calc.ceil(a * 8), calc.floor(e * 8) + 1).map(i => i / 8) + (e,)
    line(..ts.map(punkt), stroke: 0.5pt + luma(60%))
  }

  // Streifen entlang der Spirale, durchscheinend über Strahlen und Spirale
  if streifen != none {
    let (a, b) = streifen
    let ts = range(calc.floor((a - 0.45) * 8), calc.ceil((b + 0.45) * 8) + 1).map(i => i / 8)
    line(..ts.map(punkt), stroke: (thickness: 2.2 * halbeHoehe(a, groesse(a) / 1cm) * 1cm,
      paint: rgb("#d03030").transparentize(70%), cap: "round", join: "round"))
  }

  // Zahlen
  for (k, g) in zahlen {
    let z = zahl(k)
    if k in markiert {
      circle(punkt(k), radius: g * 0.85, fill: farbe.lighten(60%), stroke: 0.8pt + farbe)
      content(punkt(k), angle: drehung(k), text(size: g * 1cm, weight: "bold", z))
    } else {
      content(punkt(k), angle: drehung(k), text(size: g * 1cm, z))
    }
  }
})
