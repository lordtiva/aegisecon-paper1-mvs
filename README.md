<p align="center">
  <img src="assets/banner.jpg" alt="AegisEcon Paper 1 — Sharpened Bellman Barriers, Asymptotic Equivalence, and Certified Stochastic Survival" width="100%"/>
</p>

<h1 align="center">Sharpened Bellman Barriers, Asymptotic Equivalence, and Certified Stochastic Survival under Increasing Returns</h1>
<p align="center">
  <b>AegisEcon Research Series — Paper 1 / 4</b><br/>
  One-Step Analytical Bounds, Second-Order Scaling Law, Doob Completeness, and Deterministic CEGIS-LP Synthesis on the MVS Model<br/>
  <a href="README.md">English</a> · <a href="README.es.md">Español</a>
</p>

---

## AegisEcon Research Series

| # | Repository | Focus | Status |
|---|---|---|---|
| **1** | **[`aegisecon-paper1-mvs`](https://github.com/lordtiva/aegisecon-paper1-mvs)** | **Sharpened Bellman Barriers, Asymptotic Equivalence & Stochastic MVS** | **This Repository** |
| 2 | [`aegisecon-paper2-institutional`](https://github.com/lordtiva/aegisecon-paper2-institutional) | Institutional U-Curve, Firm Fragmentation & Red Queen Dynamics | Public Audit Layer |
| 3 | [`aegisecon-paper3-open2d`](https://github.com/lordtiva/aegisecon-paper3-open2d) | 2D Open-Economy MVS with Sovereign Debt | Public Audit Layer |
| 4 | [`aegisecon-paper4-sovereign`](https://github.com/lordtiva/aegisecon-paper4-sovereign) | Multi-Regime Sovereign Survival (`AegisEcon`) | Public Audit Layer |

---

## Overview

This repository contains the **zero-trust public verification layer** for Paper 1 of the AegisEcon Research Series. Proprietary CEGIS-LP synthesis and VFI solvers remain private in AegisEcon; every theorem, frozen certificate (Cases 1–6), figure, and bilingual manuscript (`paper/main_en.pdf`, `paper/main_es.pdf`) is independently verifiable from scratch:

- **Pure-Stdlib Standalone Auditor** (`auditor/audit_standalone.py`): zero non-stdlib Python imports (`non_std == []`) and `--pure-python` 50-digit `Decimal` mode.
- **Zero-`libm` Rust TCB** (`rust_verifier/`): pure-Rust IEEE-754 directed-rounding Branch-and-Bound verifier (`mvs_verifier`) with automated PE/ELF import inspection (`build.py --check-only`).
- **Lean 4.36.0 Formalization** (`lean/`): 13 modules in `MVS/` (`0 sorry`, `[propext, Classical.choice, Quot.sound]` only via `CheckAxioms.lean`).

---

## Quick Verification

```bash
# 1. Build & verify the libm-free Rust TCB
python rust_verifier/build.py

# 2. Run the full end-to-end verification pipeline
python verify_all.py
```

---

## Citation

```bibtex
@misc{segura2026mvs,
  author       = {Segura, Marcelo},
  title        = {Sharpened Bellman Barriers, Asymptotic Equivalence, and Certified Stochastic Survival under Increasing Returns},
  year         = {2026},
  howpublished = {AegisEcon Research Series, Paper 1/4},
  url          = {https://github.com/lordtiva/aegisecon-paper1-mvs}
}
```
