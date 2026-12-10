#set document(title: "Three incorrect signs in LMFDB special values of Dirichlet L-functions modulo 47", author: "Liju James")
#set page(
  paper: "a4",
  margin: (x: 22mm, top: 20mm, bottom: 20mm),
  footer: context [
    #set text(9pt, fill: rgb("#475569"))
    Dirichlet $L$-values modulo 47 #h(1fr) #counter(page).display("1")
  ],
)
#set text(font: "Libertinus Serif", size: 11pt, fill: rgb("#172338"), lang: "en")
#set par(justify: false, leading: 0.63em, spacing: 0.83em)
#set heading(numbering: "1.")
#show heading.where(level: 1): set text(size: 16pt, weight: "bold", fill: rgb("#17385a"))
#show heading.where(level: 2): set text(size: 12pt, weight: "bold", fill: rgb("#17385a"))
#show link: set text(fill: rgb("#1f5684"))
#let doi-link(body) = link("https://orcid.org/0009-0000-2122-305X", body)
#let dlmf(body) = link("https://dlmf.nist.gov/25.15.E3", body)
#let conrey(body) = link("https://flintlib.org/doc/dirichlet/index.html", body)
#let flint(body) = link("https://flintlib.org/doc/acb_dirichlet/index.html", body)
#let reliability(body) = link("https://www.lmfdb.org/L/1/5395/5395.554/r0/0/0/Reliability", body)
#let lrecord(label, body) = link("https://www.lmfdb.org/L/1/47/47." + label + "/r0/0/0", body)
#let report-table(columns, ..cells) = table(
  columns: columns,
  inset: (x: 6pt, y: 7pt),
  stroke: (x: none, y: 0.4pt + rgb("#cbd5e1")),
  fill: (_, y) => if y == 0 { rgb("#e8eff6") } else { white },
  ..cells,
)
#let smallcaps(body) = text(size: 9pt, weight: "bold", tracking: 0.08em, fill: rgb("#1f5684"), body)

#smallcaps[TECHNICAL REPORT  ·  VERSION 1.0.0  ·  9 DECEMBER 2026]
#v(0.5em)
#text(size: 27pt, weight: "bold", fill: rgb("#132c47"))[
  Three incorrect signs in LMFDB special values of Dirichlet $L$-functions modulo 47
]
#v(0.4em)
#strong[Liju James] #h(0.75em) #doi-link[ORCID 0009-0000-2122-305X]
#v(0.6em)
#line(length: 100%, stroke: 0.7pt + rgb("#9fb1c3"))
#v(0.35em)

#strong[Abstract.] A 9 December 2026 UTC snapshot of the L-functions and Modular Forms Database (LMFDB) contains three incorrect imaginary signs across two records of conductor 47. The discrepancies occur at $s = 1$ for Conrey labels $47.2$ and $47.42$, and at $s = 1/2$ for label $47.2$. The same signs appear in the public API and on the corresponding L-function pages. Rigorous interval evaluation places each designated imaginary component strictly below zero. At $s = 1$, the API returns identical complex-value strings for the two members of each conjugate pair, even though their exact Dirichlet coefficients distinguish the characters. The centre value is also duplicated in one pair. Selected response fields, capture provenance, and an offline replay accompany this report.

= Observed signs and corrected values

Let $chi_a$ denote the Dirichlet character with Conrey label $47.a$. The table gives the sign on both LMFDB surfaces, an approximate corrected complex value, and a rigorous enclosure of its imaginary part. Each enclosure lies wholly on the negative real axis.

#report-table(
  (0.65fr, 0.50fr, 0.65fr, 1.70fr, 2.10fr),
  table.header([*Label*], [*$s$*], [*LMFDB sign*], [*Corrected value (approx.)*], [*Certified interval for $op("Im") L$*]),
  [#lrecord("2", [47.2])], [$1$], [$+$],
  [1.508829270895
  \ − 0.016517393248$i$],
  [(−0.0165173932479530, \ −0.0165173932479529)],
  [#lrecord("2", [47.2])], [$1/2$], [$+$],
  [1.332652606711
  \ − 0.030045880991$i$],
  [(−0.030045880990935, \ −0.030045880990934)],
  [#lrecord("42", [47.42])], [$1$], [$+$],
  [0.367096256312
  \ − 0.004963282091$i$],
  [(−0.004963282090939, \ −0.004963282090938)],
)

At $s = 1$, each incorrect value agrees at page precision with the value of the conjugate character. The same pattern occurs at $s = 1/2$ for $47.2$. The corresponding API fields for $47.24$ and $47.28$ have the signs of their designated characters. At $s = 1/2$, $47.42$ has the correct negative sign. That centre provides a control within one of the affected records.

#pagebreak()

= Character identification and numerical verification

== Conrey labels and exact coefficients

The residue class of $5$ generates $(ZZ slash 47 ZZ)^times$. Define $ell(n)$ on the units by $5^(ell(n)) equiv n mod 47$, with $ell(n)$ taken modulo $46$. For $47$ not dividing $n$, the character convention is

$ chi_a(n) = exp(2 pi i (ell(a) ell(n)) / 46). $

For $47$ dividing $n$, set $chi_a(n)=0$. The conjugate of $chi_a$ is $chi_(a^(-1))$, where inversion is modulo $47$. In particular, $2 dot 24 equiv 42 dot 28 equiv 1 mod 47$. The discrete logarithms of $2,24,42,28$ are $18,28,24,22$, respectively. The character definition follows FLINT's documented Conrey convention. #conrey[FLINT character reference]

Each of the four API records supplies 100 exact coefficients. The coefficient lists encode powers of a specified primitive 23rd root of unity, with zeros at indices divisible by 47. All 400 coefficients agree with the reconstruction for their respective labels. In every row, at least one coefficient distinguishes the designated character from its conjugate. The origin and conjugate identifiers, conductor 47, even gamma factor, and root numbers also agree with the designated characters. The motivic weight and analytic normalization fields are both zero.

== Special-value evaluation

For a nonprincipal character modulo $47$, the Hurwitz-zeta decomposition gives
$ L(s, chi_a) = 47^(-s) sum_(n=1)^46 chi_a(n) zeta(s, n/47). $
At $s=1$, the common pole cancels because $sum_(n=1)^46 chi_a(n)=0$. Writing $psi$ for the digamma function gives
$ L(1, chi_a) = -1/47 sum_(n=1)^46 chi_a(n) psi(n/47). $
The evaluation at $s=1/2$ uses the Hurwitz-zeta expression directly. Since the weights at each real evaluation point are real, taking complex conjugates acts on the character values term by term. Thus $L(s, overline(chi_a)) = overline(L(s, chi_a))$ at both points. #dlmf[NIST DLMF §25.15, equation 25.15.3]

The offline replay calculates outward-rounded complex enclosures with FLINT/Arb at 256-bit working precision. A separate mpmath evaluation uses the explicit discrete logarithms and the two formulas above. The replay checks all eight values from the four API records at both arguments. The interval enclosures certify the signs. The independent point evaluations cross-check the character convention and value computation. #flint[FLINT Dirichlet L-function reference]

== Exact duplication in the public API

#report-table(
  (0.9fr, 1.4fr, 1.5fr, 2.2fr),
  table.header([*API IDs*], [*Conrey pair*], [*Endpoint field*], [*Centre field*]),
  [396, 401], [$47.2, 47.24$], [Identical strings in `values`], [Identical `leading_term` strings],
  [421, 405], [$47.42, 47.28$], [Identical strings in `values`], [Distinct values with correct conjugate signs],
)

The `values` entries at $s=1$ already contain the erroneous signs in the captured public API. The API’s `leading_term` field also contains the erroneous sign at the centre of record 396, whose analytic rank is zero. The observations place the earliest demonstrated discrepancy at the public API boundary. The upstream computation, storage, or ingestion step responsible for the payload is unresolved.

#pagebreak()

= Precision, scope, and reproducibility

== Display precision and API precision

The sign errors are independent of rounding. For the endpoint pair $47.42,47.28$, the shared API string has an imaginary magnitude that differs from the certified magnitude by approximately $1.925 times 10^(-31)$, or roughly 19 final places in the API decimal string. The two magnitudes agree at page precision. API magnitude comparisons allow two units in the last quoted place of each component, with an absolute floor of $2 times 10^(-30)$. The replay checks the sign of the certified interval separately. The additional magnitude residual is reproduced explicitly. The LMFDB describes the precision of its displayed values in its reliability documentation. #reliability[LMFDB reliability documentation]

== Computational coverage and live evidence

The endpoint computation covers all 45 nonprincipal characters modulo 47. Of their imaginary parts, 22 are strictly positive, 22 are strictly negative, and the quadratic character has imaginary part exactly zero. The principal character has a pole at $s=1$ with residue $46/47$. The quadratic endpoint is the classical $5 pi / sqrt(47)$. The class number of discriminant $-47$ is 5, with reduced forms $(1,1,12)$, $(2,plus.minus 1,6)$, and $(3,plus.minus 1,4)$. The companion Lean formalization verifies the finite sum $sum_(n=1)^46 n chi_46(n) = -235$ and a separate $p$-series tail bound.

The computational study also evaluated 30 nonprincipal characters from moduli $43,45,48,49,53$. The live comparison is supported by four accessible API rows and three accessible L-function pages at modulus 47. Other attempted samples returned challenge pages, leaving the prevalence of the defect and its occurrence outside this set undetermined. The verified database result concerns the captured snapshot. For downstream work using the phase or imaginary part of these special values, either sign discrepancy at the endpoint is materially relevant to the input.

== Reproduce the comparison

The companion archive supplies #raw("evidence.json"), containing the exact API field excerpts, page transcriptions, public source URLs, UTC capture times, and SHA-256 fingerprints of the original response bodies. The included pages and API records were retrieved between 18:45 and 18:49 UTC on 9 December 2026. The fingerprints identify the original captured bodies. The included excerpts supply the input used by the offline verifier.

With Python 3.12, install the pinned dependencies and run the verifier from the release directory.

#raw("python -m pip install -r requirements.txt\npython reproduce.py", lang: "sh", block: true)

The verifier checks the exact coefficients, compares two numerical implementations, verifies the three negative enclosures, checks the duplicated strings and control values, and repeats the endpoint sign census. The archive also includes the Lean formalization in #raw("lean/"). Run #raw("lake build") from that directory with Elan. The Lean files prove finite character identities and the p-series majorant. The separate Arb replay certifies the signs of the special values and compares them with the recorded fields.

#line(length: 100%, stroke: 0.5pt + rgb("#bcc9d6"))
#text(size: 9.5pt, fill: rgb("#475569"))[
  *Attribution.* Liju James formulated the verification questions and directed preparation of the public release. The computations and report preparation were AI-assisted. Field excerpts are credited to the LMFDB. Copyright © 2026 Liju James, to the extent applicable. All rights reserved in original protectable material.
]
