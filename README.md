# LMFDB special-value discrepancies for Dirichlet characters modulo 47

Liju James · [ORCID 0009-0000-2122-305X](https://orcid.org/0009-0000-2122-305X)

**Finding.** The 9 December 2026 UTC LMFDB snapshot contains three incorrect imaginary signs across two Dirichlet L-function records of conductor 47. The discrepancies occur at `s = 1` for Conrey labels 47.2 and 47.42, and at `s = 1/2` for label 47.2. The same signs appear on the public pages and in the API. Rigorous interval evaluation gives negative imaginary parts in all three cases.

[Download the report (PDF)](https://github.com/lijujames311/lmfdb-mod47-data-audit/releases/download/v1.0.0/report.pdf) · [Download the verified release ZIP](https://github.com/lijujames311/lmfdb-mod47-data-audit/releases/download/v1.0.0/lmfdb-mod47-data-audit-v1.0.0.zip)

This release contains a mathematical data-audit report about the LMFDB snapshot collected on 9 December 2026 UTC. It includes the typeset report, its Typst source, selected fields extracted from the archived public responses, and an offline numerical replay.

| File | Contents |
| --- | --- |
| `report.pdf` | Publication manuscript |
| `report.typ` | Editable Typst source |
| `evidence.json` | API field excerpts, page transcriptions, capture URLs, UTC timestamps, and SHA-256 fingerprints of the original response bodies |
| `reproduce.py` | Character identification, interval evaluation, and archived-value comparisons |
| `requirements.txt` | Numerical dependencies |
| `lean/` | Lean proofs, pinned toolchain, Lake configuration, and dependency manifest |
| `NOTICE` | Rights and attribution notice |

Use Python 3.12 in a virtual environment. Run the following commands from this directory.

```sh
python -m pip install -r requirements.txt
python reproduce.py
```

The replay works offline once dependencies are installed. The source URLs in the evidence record identify the original public requests. Live responses can change. The SHA-256 fingerprints identify the original responses from which the included excerpts were derived.

## Check the Lean proofs

With Elan installed, run these commands from the release directory.

```sh
cd lean
lake build
```

The toolchain and dependency manifest pin Lean 4.19.0 and Mathlib v4.19.0. The first Lake build may fetch dependencies. `Finite47.lean` verifies finite character arithmetic modulo 47. `DirichletTailBound.lean` proves the p-series tail estimate and its scaled majorant. The offline numerical replay independently checks the signs of the L-values and compares them with the captured records.
