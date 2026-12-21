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

// Aufgewickelte Uhr: Die Zahlen 0, …, bis liegen auf einer Spirale, die Restklassen
// modulo n auf Strahlen. Hervorgehoben werden die Zahlen in `markiert` und die Strahlen
// ihrer Restklassen.
#let spiralbild(n: 12, bis: 47, markiert: (14, 23, 37)) = canvas(length: 0.85cm, {
  import draw: *
  let r0 = 0.9
  let dr = 0.9 / n
  let radius(t) = r0 + t * dr
  let punkt(t) = {
    let w = 90deg - t * 360deg / n
    (radius(t) * calc.cos(w), radius(t) * calc.sin(w))
  }
  let rmax = radius(bis) + 0.35
  let farbe = rgb("#3060c0")

  // Strahlen der Restklassen
  let markierteKlassen = markiert.map(k => calc.rem(k, n))
  for j in range(n) {
    let w = uhrwinkel(j, n)
    if j in markierteKlassen {
      line((w, 0.35), (w, rmax), stroke: 7pt + farbe.lighten(80%))
    } else {
      line((w, 0.35), (w, rmax), stroke: 0.4pt + luma(80%))
    }
    content((w, rmax + 0.35), text(size: 7pt, fill: luma(45%))[$[#j]$])
  }

  // Spirale
  let schritte = bis * 8
  line(..range(schritte + 1).map(i => punkt(i / 8)), stroke: 0.5pt + luma(60%))

  // Zahlen
  for k in range(bis + 1) {
    if k in markiert {
      circle(punkt(k), radius: 0.22, fill: farbe.lighten(60%), stroke: 0.8pt + farbe)
      content(punkt(k), text(size: 7.5pt, weight: "bold")[#k])
    } else {
      content(punkt(k), box(fill: white, inset: 0.5pt, text(size: 6.5pt)[#k]))
    }
  }
})
