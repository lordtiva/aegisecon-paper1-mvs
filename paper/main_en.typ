#import "style.typ": aegisecon_paper, thm_box as s_thm, prop_box as s_prop, obs_box as s_obs, alg_box as s_alg, cert_box as s_cert, proof_box as s_proof

#let thm_box(kind, num, title, body) = {
  let hdr = if title != "" and title != [] [ #kind #num (#title) ] else [ #kind #num ]
  if kind == "Proposición" or kind == "Proposition" { s_prop(hdr, body) } else { s_thm(hdr, body) }
}
#let obs_box(num, title, body) = s_obs(if title != "" and title != [] [Observation #num (#title)] else [Observation #num], body)
#let cert_box(title: "Certification and Verified Inequalities", body) = s_cert(title, body)
#let alg_box(num, title, body) = s_alg([Algorithm #num: #title], body)
#let proof_block(title: "Proof", body) = s_proof(body, label: title + ".")

#show: aegisecon_paper.with(
  title: "Sharpened Bellman Barriers, Asymptotic Equivalence, and Certified Stochastic Survival under Increasing Returns",
  subtitle: [Adaptive CEGIS-LP Synthesis, CES Asymptotic Analysis, and Interval Certificates on Minimum Viable Scale],
  short_title: [Sharpened Bellman Barriers and Stochastic Survival (MVS)],
  paper_num: 1,
  lang: "en",
  date_str: "December 2026",
  repo_slug: "aegisecon-paper1-mvs",
  abstract: [
    The *First Passage Bellman Barriers* (FPBB) framework of Milei and Reidel (2026) certifies global finite-time bounds on poverty traps without resorting to neural networks or unverified discrete grids. Building on their canonical *Minimum Viable Scale* (MVS) specification with harmonic CES increasing-returns production ($theta = 3\/2, rho = -1$) and elastic labor, we deliver four main contributions: (i) we analytically sharpen the staying bound on $M = [0.10, 0.28)$ via a one-step affine barrier $B_1 (K)$, cutting the certified maximum horizon exactly in half ($tau_H <= 46 -> 23$), extending the uniform proof to $M_0 = [0.05, 0.10)$ with $tau_(.1) <= 9$ (under $c < 1 - L$), and closing adverse exits via the continuous Wronskian $Q_X < 0$ in $50$-digit `Decimal` arithmetic; (ii) we prove that under $A -> oo$ scaling with weak patience $beta theta > 1$ both thresholds converge to the physical limit $(delta\/c_K)^(1\/r)$ ($A^2 S_A -> 0.000800$), prove analytically that $S_A^"fix" (1) < S_A$ via $T_M (A) = O(log log A)$, and derive the second-order ultraslow law; (iii) we introduce a deterministic *CEGIS-LP* (`log-PWL`) engine verified by `libm`-free IEEE-754 Rust intervals that compresses the horizon on $M$ down to $T_"full" = 5$ (and $T_"ns" (theta_0) = 4 = tau_H^"VFI"$), extends the cascade to $b_"ext" = 0.0030$ ($T_"total" <= 52$, closing $99.5\%$ down to $S_A$), and scales to hybrid CES--AK models and $10 times$ wide boxes; and (iv) we prove a stochastic Doob converse theorem coupled to optimal selection, certifying `60` exogenous ruin bands ($Pr("surv") >= 90.39\%$ at $p = 2\%$), coupled Markov $(G, B)$ pairs ($E[tau] <= 35.2"–"38.8$, $1 thin 054$ $H_(1,B)$ leaves), and endogenous ruin $p(K) = p bold(1)_(K<0.28)$. All analytical machinery and certificates are backed by a complete Lean 4.36.0 formalization (`13` modules, `0 sorry`) and a zero-trust public layer.
  ],
  jel: [`O11`, `O41`, `C61`, `C63`, `E22`.],
  keywords: [Bellman barriers, Skiba points, poverty traps, CEGIS-LP, Doob optional stopping, interval arithmetic, Lean 4.],
)

// SECTION 1: INTRODUCTION AND EPISTEMOLOGICAL MAP
// ============================================================================
= Introduction and Epistemological Map

Development and industrialization models with increasing returns to scale exhibit poverty traps and critical capital thresholds known as Skiba or Dechert--Nishimura points (Skiba, 1978; Dechert & Nishimura, 1983). In the monograph _Minimum Viable Scale: Bellman Barriers and the Economics of Survival_, Milei and Reidel (2026) —henceforth MR— replace heuristic fixed-grid computation with the _First Passage Bellman Barriers_ (FPBB) framework: analytical barriers bound the optimal value function $V(K)$ from below by feasible witnesses $W(K)$ and from above by Bellman ceilings $Psi(K)$, extracting rigorous finite-time guarantees on the escape horizon from the transition corridor $M = [0.10, 0.28)$ toward the productive threshold $h = 0.28$ and on extinction below the minimum viable scale $b = 0.10$.

This paper develops a general, self-contained methodology for the entire class of non-convex dynamic programming problems with Skiba points —combining deterministic adaptive _CEGIS-LP_ synthesis, a stochastic Doob converse theorem coupled to optimal selection, second-order asymptotic analysis, and formal verification in Lean 4— and uses the MVS model as a canonical testbed. Beyond refining the baseline bounds, the work delivers four structural contributions:

1. *Deterministic sharpening, cascade down to $b_"ext" = 0.0030$, and scalable CEGIS-LP architecture:* We prove in Section 3 that MR's original bound $tau_H <= 46$ suffers an artificial loss from two-step algebraic blocking. A one-step affine barrier $B_1 (K)$ cuts the maximum horizon exactly in half ($tau_H <= 23$, *Theorem 1*), the analysis on $M_0 = [0.05, 0.10)$ fixes the exact condition $c < 1 - L = 0.25$ and certifies $tau_(.1) <= 9$ (*Proposition 1*), and the Wronskian continuously closes adverse exits (*Proposition 2*). In Section 5, the decoupled _Proposer--Verifier_ architecture synthesizes continuous `log-PWL` triples $(B_theta, Psi, W)$ achieving $T_theta = 9$ and $T_"full" = 5$, decomposes the gap against the grid optimum via non-stationary chains ($T_"ns" (cal(P)) = 5 -> T_"ns" (theta_0) = 4 = tau_H^"VFI"$, *Proposition 3*), closes $99.5\%$ of the gap $[0.0025, 0.10)$ down to the Skiba threshold via a $5$-stage cascade from $b_"ext" = 0.0030$ ($T_"total" <= 52$, *Proposition 4*), and demonstrates transferability to the hybrid CES--AK regime (*Proposition 5*) and $10 times$ wide parameter boxes (*Proposition 6*).

2. *Pure analytical resolution of $S_A^"fix" (1) < S_A$ ($A -> oo$) and quantitative second-order law:* In Section 4 we resolve the open question comparing elastic labor against fixed labor as total factor productivity $A -> oo$. *Theorem 2* (Part 1) proves uniform convergence to the common limit $(delta\/c_K)^(1\/r) = 0.000800$, *Corollary 1* extends uniqueness to the weak-patience regime $beta theta > 1$ via the Milgrom--Segal envelope, and Part 2 elevates the finite inequality $S_A^"fix" (1) < S_A$ to a pure analytical theorem for all large $A$ via $T_"esc" (A) <= T_M (A) = O(log log A)$. Furthermore, *Observation 1* (and its proof sketch in Appendix A.5) formulates the exact second-order law $Delta_k (A) asymp ([log log A]\/[(log A)^(1-kappa)])^(1\/mu_K)$ —mechanized in Lean 4 alongside the upper bound on the relative gap—, quantitatively explaining why even at $A = 10^8$ a $+3.9\%$ deviation from the asymptotic limit persists and why the envelope ratio decays smoothly from $29.35$ to $22.36$ (Table 3).

3. *Stochastic Doob converse theorem coupled to optimal selection and VFI economic dichotomy:* In Section 6 we prove *Theorem 3*, the stochastic analogue of MR's completeness theorem: under compactness, almost-sure escape in uniformly bounded expected time is equivalent to the existence of supermartingale staying barriers (restricted Bellman supersolutions) with strict gap $epsilon.alt_0 > 0$. Unlike classical Foster--Lyapunov converse theorems (Kushner, 1967; Meyn & Tweedie, 2009) and stochastic certificates for closed systems under fixed dynamics (Prajna et al., 2007), our result couples the supermartingale directly to *endogenous selection of optimal policies* via $inf (V - V_M^"stay") > 0$, certifying every optimal stationary policy $pi^*$ without knowing it explicitly. Computationally, continuous stochastic VFI reveals a sharp *economic dichotomy* (Table 6): under exogenous ruin saving collapses and the Skiba threshold nearly triples, whereas under recoverable Markovian recession or endogenous ruin $p(K) = p bold(1)_(K < 0.28)$ the planner executes a *precautionary flight to safety* (raising investment and labor; under endogenous ruin $tau_"VFI"$ drops from $4$ to $3$). Via CEGIS-LP we certify $60$ continuous exogenous ruin bands with exact invariance to $V_"ruin"$ (*Proposition 7*), coupled Markov pairs $(B_(G,theta), B_(B,theta))$ compressing $E[tau]$ down to $35.2"–"38.8$ periods against the VFI optimum $approx 5.81"–"5.92$ (*Proposition 8*), and the endogenous ruin regime (*Proposition 9*).

4. *Full formalization in Lean 4 and `libm`-free terminal audit:* Far from stopping at ad hoc numerical scripts, the entire mathematical architecture of the manuscript is mechanized in **Lean 4** (`v4.36.0` + Mathlib4, `13` modules, `0` `sorry`, zero additional axioms beyond `[propext, Classical.choice, Quot.sound]`), while the massive certificate tables in `cegis_certificates.json.xz` are re-audited with an independent minimalist verifier (`auditor/audit_standalone.py`, zero external dependencies) and `libm`-free logarithms in Rust/`Decimal` (Section 7).

#v(0.4em)
#figure(
  table(
    columns: (1.5fr, 1.35fr, 1.85fr, 1.7fr),
    inset: 5.5pt,
    align: left,
    stroke: 0.45pt + luma(160),
    fill: (x, y) => if y == 0 { rgb("#0b2c4d") } else if calc.even(y) { rgb("#f6f9fc") } else { white },
    table.header(
      text(fill: white, weight: "bold", size: 8.6pt)[Result (Section)],
      text(fill: white, weight: "bold", size: 8.6pt)[Object / Domain],
      text(fill: white, weight: "bold", size: 8.6pt)[Proved Bound or Property],
      text(fill: white, weight: "bold", size: 8.6pt)[Proof Method],
    ),
    [#text(size: 8.4pt)[*Lemma 1 & Theorem 1* (3.2)]], [#text(size: 8.4pt)[Affine barrier $B_1 (K)$ on $M$]], [#text(size: 8.4pt)[$B_1 >= -43.356$; $tau_H <= 23$]], [#text(size: 8.4pt)[Closed analytical + Lean 4]],
    [#text(size: 8.4pt)[*Proposition 1* (3.3)]], [#text(size: 8.4pt)[Sharpened witness on $M_0$]], [#text(size: 8.4pt)[$c < 0.25$; $tau_(.1) <= 9$ ($+0.5253$)]], [#text(size: 8.4pt)[Analytical + LP ceiling $Psi' >= 91.23$]],
    [#text(size: 8.4pt)[*Proposition 2* (3.4)]], [#text(size: 8.4pt)[Exits $E^+(K, a; l_0)$ on $M, H_1$]], [#text(size: 8.4pt)[$Delta'' < 0$; $Q <= -0.04375$]], [#text(size: 8.4pt)[Wronskian + 50-digit `Decimal`]],
    [#text(size: 8.4pt)[*Thm. 2, Cor. 1, Obs. 1* (4)]], [#text(size: 8.4pt)[Scaling $A -> oo$, $beta theta > 1$]], [#text(size: 8.4pt)[$S_A^"fix" (1) < S_A$; $T_"esc" = O(log log A)$]], [#text(size: 8.4pt)[Pure asymptotics + Lean 4 + VFI]],
    [#text(size: 8.4pt)[*Prop. 3* (Case 1A/1C, 5.2)]], [#text(size: 8.4pt)[Deterministic LP + chain $\{J_k\}$]], [#text(size: 8.4pt)[$T_theta = 9$; $T_"full" = 5$; $T_"ns" = 5\/4$]], [#text(size: 8.4pt)[HiGHS-LP + 3D B&B + Lean 4]],
    [#text(size: 8.4pt)[*Prop. 4* (Case 1B, 5.2)]], [#text(size: 8.4pt)[Cascade $[0.003, 0.28)$ ($16$ boxes)]], [#text(size: 8.4pt)[$T_"total" <= 52$; exit $>= +0.1326$]], [#text(size: 8.4pt)[5 contiguous LP stages + MR Lemma 11]],
    [#text(size: 8.4pt)[*Prop. 5* (Case 4 AK, 5.3)]], [#text(size: 8.4pt)[Hybrid CES--AK regime]], [#text(size: 8.4pt)[$Psi_"AK" (0.28) = +243.46$; $T_"AK" = 4$]], [#text(size: 8.4pt)[CEGIS-LP + 50-dig. homogeneous ray]],
    [#text(size: 8.4pt)[*Prop. 6* (Case 6, 5.3)]], [#text(size: 8.4pt)[Wide boxes $10 times$ ($8 + 128$ bx)]], [#text(size: 8.4pt)[$T_"full" = 6$; $M >= +0.5569$]], [#text(size: 8.4pt)[Partitioned LP + B&B audit]],
    [#text(size: 8.4pt)[*Theorem 3* (Converse, 6.1)]], [#text(size: 8.4pt)[Stochastic Doob FPBB]], [#text(size: 8.4pt)[A.s. escape + $sup E[tau] < oo <==>$ FPBB]], [#text(size: 8.4pt)[Stochastic theory + Lean 4]],
    [#text(size: 8.4pt)[*Lemma 2, Cor. 2, Prop. 7* (Case 2, 6.1/6.3)]], [#text(size: 8.4pt)[Exog. ruin $p in [0, 2\%]$ ($60$ b.)]], [#text(size: 8.4pt)[$V_"ruin"$-invariant; $T^*_"CEGIS" = 5$]], [#text(size: 8.4pt)[Doob + CEGIS-LP + `libm`-free interv.]],
    [#text(size: 8.4pt)[*Prop. 8* (Case 3, 6.3)]], [#text(size: 8.4pt)[Markov $(G, B)$ up to $p = 12\%$]], [#text(size: 8.4pt)[$E[tau] <= 35.2"–"38.8$; $1 thin 054$ $H_(1,B)$ leaves]], [#text(size: 8.4pt)[Coupled $(B_(G,theta), B_(B,theta))$ + 3D B&B]],
    [#text(size: 8.4pt)[*Prop. 9* (Case 5, 6.3)]], [#text(size: 8.4pt)[Endogenous ruin $p(K) = p bold(1)_(K<0.28)$]], [#text(size: 8.4pt)[Endog. flight; $T^* = 5$; surv. $>= 90.39\%$ ($p=2\%$)]], [#text(size: 8.4pt)[Comparative VFI + CEGIS-LP]],
  ),
  caption: [Epistemological map of results by section, domain, and certification method.],
)

The remainder of the manuscript is structured as follows: Section 2 situates the work in the literature; Section 3 establishes the closed-form analytical bounds and continuous Wronskian; Section 4 proves the $A -> oo$ asymptotic equivalence and second-order law; Section 5 formalizes the CEGIS-LP architecture alongside deterministic certification, transferability, and scalability (Cases 1, 4, and 6); Section 6 develops the stochastic Doob converse theory, VFI dichotomy, and Cases 2, 3, and 5; Section 7 details Lean 4 formalization, reproducibility, and limitations; and Section 8 summarizes the conclusions.

// ============================================================================
// SECTION 2: RELATED LITERATURE
// ============================================================================
= Related Literature

== Skiba Points, Poverty Traps, and Non-Convex Dynamics

Since the seminal works of Skiba (1978), Majumdar and Mitra (1982), and Dechert and Nishimura (1983), locally convex production functions or fixed adoption costs have been known to generate non-concave value functions, discontinuous optimal policies, and a critical indifference set (Skiba point) separating basins of attraction toward extinction or a prosperous steady state. Kamihigashi and Roy (2007), Akao, Kamihigashi, and Nishimura (2011), and Akao, Ishii, Kamihigashi, and Nishimura (2022) characterized existence, continuity, and monotonicity of critical capital in non-concave, non-smooth settings; Wagener (2003) classified heteroclinic and global bifurcations of the indifference threshold in dynamical models with inflection points; and Kraay and McKenzie (2014) contrasted empirical predictions of poverty traps against slow convergence dynamics. Unlike these studies focused on existence or local comparative statics, Milei and Reidel (2026) propose certifying global finite-time bounds over $M_0$, $M$, and $H$ within compact parameter uncertainty boxes. Our paper analytically sharpens those bounds and proves their rigorous asymptotic and stochastic properties.

== CES Technologies and Endogenous Labor in Growth

The sensitivity of trap thresholds to the capital--labor elasticity of substitution ($sigma = 1\/(1 - rho) > 1$ or gross complementarity $rho < 0$, with $rho = -1$, $sigma = 1\/2$ in the baseline harmonic CES parameterization) and elastic labor supply has a rich tradition in macroeconomics (Acemoglu, 2009). Classical literature typically fixes labor input $L = overline(L)$ to preserve analytical tractability in low-scale asymptotic regimes. A fundamental open question is to what extent allowing endogenous labor choice alters trap thresholds as total factor productivity $A$ grows without bound. In Section 4 we show how the $A -> oo$ asymptotic theorem collapses the intramarginal advantage of elastic labor at a polylogarithmic rate while preserving strict ordering for all finite $A$.

== Bellman Barriers, LP Duality, Doob Stopping, and Certified CEGIS Synthesis

The formal backing of regional barriers rests on three classical mathematical pillars: variational inequalities and envelope theorems without two-sided differentiability due to Milgrom and Segal (2002) (essential to close the $beta theta > 1$ regime), viability theory and barrier/Lyapunov functions in discrete systems (Aubin, 1991), and dual formulation via continuous linear programming of Bellman subsolution functions (Hernández-Lerma & Lasserre, 1996). To extend these deterministic guarantees to environments with ruin risk or Markov transitions, we employ Doob's optional stopping theorem for stopped supermartingales (Doob, 1953; Williams, 1991).

Algorithmically, our engine belongs to the modern literature on *certified synthesis of Lyapunov and barrier functions via _CEGIS_ (_Counterexample-Guided Inductive Synthesis_)* under a decoupled _Proposer--Verifier_ architecture (Solar-Lezama, 2008; Ravanbakhsh & Sankaranarayanan, 2019; Abate et al., 2021). Unlike neural control approaches (_neural Lyapunov_) that rely on non-convex optimization or probabilistic sampling, we employ a _Proposer_ based on sparse linear programming (HiGHS; Huangfu & Hall, 2018) with adaptive knot insertion at worst counterexamples over piecewise-linear splines in logarithmic scale (_log-PWL_), while $100\%$ of mathematical validity rests on a deterministic 3D and 1D continuous-space Branch-and-Bound _Verifier_ with terminal directed-rounding interval arithmetic (Moore et al., 2009; Tucker, 2011). This separation renders the search complexity of the _Proposer_ harmless: a synthetic barrier is a pure, self-contained certificate whose correctness can be re-audited in seconds.

// ============================================================================
// SECTION 3: DETERMINISTIC ANALYTICAL SHARPENING
// ============================================================================
= One-Step Affine Barriers and Deterministic Analytical Sharpening

== Parametric Framework and Self-Contained Preliminaries

We adopt MR's (2026) canonical MVS specification: CES production $F_A (K, L) = A [w K^rho + (1 - w) L^rho]^(theta\/rho)$ with symmetric weight $w = 1\/2$, increasing returns $theta = 3\/2$, and gross complementarity $rho = -1$ ($sigma = 1\/2$), admitting the closed harmonic form $F_A (K, L) = A (2 K L \/ (K + L))^(3\/2)$; depreciation $delta = 0.08$ ($q = 1 - delta = 0.92$); and instantaneous utility $u(c, L) = eta log c + (1 - eta) log(1 - L)$. The compact reference parameter box is:
$ cal(P) &= [A_-, A_+] times [q_-, q_+] times [beta_-, beta_+] times [eta_-, eta_+] \ &= [0.749, 0.751] times [0.9199, 0.9201] times [0.9699, 0.9701] times [0.6999, 0.7001]. $
For the transition region $M = [b, h) = [0.10, 0.28)$ with productive threshold $h = 0.28$, we define maximum instantaneous staying consumption in $M$, $C_"max"^+ = q_+ h + F_(A_+) (h, 1) - b = 0.37495167$, and the upper utility bound on $M$, $hat(R) = -0.996$. The optimal value function $V(K)$ satisfies for all $(K, theta_"par") in M times cal(P)$ and every feasible pair $(K', L) in M times [0, 1)$ the staying inequality $V(K) >= u(q K + F_A (K, L) - K', L) + beta V(K')$.

To ensure complete self-containment of the paper, we explicitly fix four structural objects appearing in the proofs of Sections 3 and 4:
1. *Physical replacement threshold $kappa_A$:* for each $A > 0$, $kappa_A > 0$ is the unique positive root of the net maintenance equation $F_A (K, 1) = delta K$ (in the harmonic parameterization with $A = 0.75$, $kappa_(0.75) approx 0.001425$, the physical limit below which all capital contracts even at full labor $L = 1$ and zero consumption).
2. *Reference feasible witness $W_M (K)$:* on $M = [0.10, 0.28)$, the fixed policy $(K'_M, L_M) = (0.135, 0.68)$ with worst-case consumption $c_M (K) = q_- K + F_(A_-) (K, 0.68) - 0.135 > 0$ and continuation value $-33.103$ induces the analytical floor:
   $ W_M (K) := min_(eta in {eta_-, eta_+}) { eta log c_M (K) + (1 - eta) log(1 - 0.68) } + beta_+ (-33.103), $
   reaching $W_M (0.10) = -35.579855 > -35.58$ at the left endpoint.
3. *Analytical Bellman ceiling $Psi^sharp (x)$:* on $(0, oo)$, the shifted closed-form analytical supersolution of MR (2026) takes the form:
   $ Psi^sharp (x) = 0.4 x - 5 x^(-1\/2) - 18.5 - 10 / 301, $
   verifying $Psi^sharp (0.28) < -27.83$ at the exit threshold (and $Psi(0.28) < -27.83 - 10\/301$ for the unshifted version, globally certified across all $131$ rational segments in the Lean 4 module `MVS/Lemma12Cert.lean`).
4. *Auxiliary variational objects (for Corollary 1 in Section 4):* in the canonical model, the technological bound $F_A (K, 1) < A (1 - w)^(theta\/rho)$ confines every feasible trajectory from $K_0 > 0$ to a compact set $[0, K_"max" (K_0, A)]$, ensuring existence of optima and continuity of $V_A (K)$. We denote by $u_"red" (K, s) := max_(L in [0, 1)) u(q K + F_A (K, L) - s, L)$ the reduced transition utility $K -> s$, by $r_("red", K s) := partial^2 u_"red" \/ (partial K partial s)$ its cross derivative (strictly positive in the local supermodularity region), and by $G_A (K)$ the compact correspondence of optimal successors.

In their original two-step bound on $M$, MR imposed a block-constant barrier $B_0 = hat(R)\/(1 - beta_-) - Delta_2\/(1 - beta_-^2) = -38.144176$ with $Delta_2 = 0.2997$, leaving a margin of barely $2.564$ against $W_M (0.10)$ and requiring $T = 46$ staying periods to contradict the ceiling $Psi^sharp (0.28)$.

== Lemma 1, Theorem 1, and Analytical Halving ($46 -> 23$)

We show that a simple affine function with exact analytical slope $m_omega$ captures step-by-step the full minimum gradient available on $M$ without requiring numerical search.

#thm_box("Lemma", "1", [Affine lower bound on the staying gain in $M$])[
  Let $m_omega = (eta_- q_-) \/ C_"max"^+ = 1.717123$. For all $K in M = [0.10, 0.28)$, all $theta_"par" in cal(P)$, and every feasible staying policy $(K', L) in M times [0, 1)$ with consumption $c = q K + F_A (K, L) - K' > 0$:
  1. Bounding consumption relative to $C_"max"^+ = q_+ h + F_(A_+) (h, 1) - b = 0.37495167$ via $c <= (q_+ h + F_(A_+) (h, L) - b) - q_- (h - K) - (K' - b)$ and using concavity of $eta log c$ on $(0, C_"max"^+]$, instantaneous return satisfies $u(c, L) <= hat(R) - m_omega (h - K) - (eta_- \/ C_"max"^+) (K' - b)$. Consequently, the state-dependent affine function $B_1 (K) = B_* - m_omega (h - K)$ with $B_* = (hat(R) - Delta_2) \/ (1 - beta)$ satisfies the one-step Bellman inequality $u(c, L) + beta B_1 (K') <= B_1 (K)$ on all of $M times M$.
  2. The slack from distance to the upper boundary $h$ relative to the global maximum $hat(R) = -0.996$ satisfies the exact bound $Delta_2^"exact" = eta_- beta_- q_- (h - b) \/ C_"max"^+ = 0.2997787 > Delta_2 = 0.2997$, yielding uniformly on $cal(P)$:
     $ B_1 (K) <= B_* = -43.0465116, #h(12pt) B_1 (b) <= -43.355594, $
     with state-by-state margin $W_M (K) - B_1 (K) >= W_M (b) - B_1 (b) > 7.775594$ (and uniform $W_M (K) - B_* > 7.4665$).
]

#proof_block(title: "Proof of Lemma 1")[
  For any transition $(K, K') in M times M$, let $L in [0, 1)$ be labor effort with consumption $c_0 = q K + F_A (K, L) - K' > 0$, and let $c_1 = q_+ h + F_(A_+) (h, L) - b <= C_"max"^+$. Since $(h, b, L)$ is feasible at $(h, b)$ with $u(c_1, L) <= hat(R)$ and the leisure term $(1 - eta) log(1 - L)$ cancels identically between both evaluations, concavity of the logarithm ($log(c_1 \/ c_0) >= (c_1 - c_0) \/ c_1$) together with $F_(A_+) (h, L) >= F_A (K, L)$ implies:
  $ hat(R) - u(c_0, L) >= u(c_1, L) - u(c_0, L) = eta log(c_1 \/ c_0) >= eta (c_1 - c_0) / c_1 >= (eta_-) / C_"max"^+ [q_- (h - K) + (K' - b)], $
  directly yielding the first inequality of the statement. Substituting now $B_1 (K') = B_* - m_omega (h - K')$:
  $ u(c_0, L) + beta B_1 (K') <= hat(R) + beta B_* - m_omega (h - K) - (eta_-) / C_"max"^+ [(K' - b) + beta q_- (h - K')]. $
  Since $K' in [b, h)$ and $beta q_- < 1$, the linear combination in $K'$ satisfies $(K' - b) + beta q_- (h - K') = (1 - beta q_-)(K' - b) + beta q_- (h - b) >= beta_- q_- (h - b)$, so the last bracket is bounded below by $Delta_2^"exact" = 0.2997787 > Delta_2 = 0.2997$. By definition $hat(R) - Delta_2 + beta B_* = B_*$, concluding $u(c_0, L) + beta B_1 (K') <= B_1 (K)$ for all $(K, K') in M^2$. On box $cal(P)$, $hat(R) - Delta_2 = -1.2957 < 0$ and $beta >= beta_- = 0.9699$ give $B_* <= -1.2957 \/ 0.0301 = -43.0465116$, while $m_omega = (0.6999 times 0.9199) \/ 0.37495167 = 1.717123$ yields $B_1 (b) <= -43.0465116 - 1.717123(0.18) = -43.355594$. Finally, since first-step witness consumption $c_M (K) = q_- K + F_(A_-) (K, 0.68) - 0.135$ satisfies $0 < c_M (K) < min{1 - 0.68, C_"max"^+}$, the active minimum branch in $eta$ takes $eta_+$ (with $eta_- <= eta_+$ a valid lower bound) and $partial F_(A_-) \/ partial K > 0$, so the witness floor derivative satisfies $W'_M (K) >= eta_- [q_- + partial F_(A_-) \/ partial K (K, 0.68)] \/ c_M (K) > m_omega = B'_1 (K)$ on all of $M$. Therefore, $W_M (K) - B_1 (K)$ is strictly increasing and attains its infimum at $K = b = 0.10$: $inf_M (W_M - B_1) = W_M (0.10) - B_1 (0.10) = -35.57985494 - (-43.355594) > 7.775594$.
]

#thm_box("Theorem", "1", [One-step analytical sharpening: reducing $tau_H <= 46$ to $tau_H <= 23$])[
  Let the one-step affine barrier on $M = [0.10, 0.28)$ be given by:
  $ B_1 (K) = B_* - m_omega (h - K), #h(12pt) B_* = -43.0465116, #h(12pt) m_omega = (eta_- q_-) / C_"max"^+ = 1.717123. $
  Then $B_1 (K)$ is a certified global staying barrier (restricted Bellman supersolution) for every trajectory remaining in $M$ under any parameter in $cal(P)$, with endpoints $B_1 (0.10) = -43.355594$ and $B_1 (0.28) = -43.046512$. Compared against the witness $W_M (0.10) = -35.57985494$ and analytical ceiling $Psi^sharp (0.28)$:
  - The lower-edge margin increases from $2.564$ to $W_M (0.10) - B_1 (0.10) >= 7.775594$ state-by-state (exact value $7.775739$; or $7.4665$ uniform against $B_*$).
  - The maximum consecutive staying horizon in $M$ before reaching or exceeding $h = 0.28$ drops exactly in half: from *$tau_H <= 46$* to *$tau_H <= 23$* (with verified positive slack at $T = 23$ equal to $+0.205614$, and $tau_H <= 24$ under a uniform bound independent of $K_0$). If $K_0 in [0.10, 0.105]$, $3 <= tau_H <= 23$ also holds.
]

#proof_block(title: "Proof of Theorem 1")[
  Consider any feasible trajectory $x_0 -> x_1 -> dots -> x_T$ remaining in $M$ for $T >= 1$ consecutive transitions ($x_t in M$ for $0 <= t <= T$), followed by an optimal continuation from $x_T$. Iterating the one-step inequality of Lemma 1 ($u(c_t, L_t) <= B_1 (x_t) - beta B_1 (x_(t+1))$) over $t = 0, dots, T - 1$ and bounding the continuation at $t = T$ by $V(x_T) <= Psi^sharp (x_T)$, total welfare $J_(x_0) (pi)$ satisfies:
  $ J_(x_0) (pi) <= B_1 (x_0) + beta^T [Psi^sharp (x_T) - B_1 (x_T)]. $
  On $x in [0.10, 0.28)$, the derivative $(Psi^sharp)'(x) = 0.4 + 2.5 x^(-3\/2) >= 0.4 + 2.5 (0.28)^(-3\/2) = 17.272 > 2 > m_omega = B'_1 (x)$. Hence $Psi^sharp (x_T) - B_1 (x_T)$ is strictly increasing on $x_T in [b, h)$ and attains its supremum as $x_T -> h^-$, bounded by $Psi^sharp (h) - B_* (beta) < -27.83 - B_* (beta)$. Let $B_*^max := B_* (beta_-) = -43.0465116$; since $hat(R) - Delta_2 < 0$, $B_* (beta) <= B_*^max$ and hence $(1 - beta) B_*^max >= (1 - beta) B_* (beta) = hat(R) - Delta_2$ for all $beta in [beta_-, beta_+]$, so $B_1 (K)$ with fixed constant $B_*^max$ is equally a valid staying barrier across all of $cal(P)$. Regrouping with $1 - beta^T > 0$ and $-27.83 - B_*^max > 0$:
  $ J_(x_0) (pi) <= (1 - beta^T) B_* (beta) - m_omega (h - x_0) + beta^T (-27.83) <= B_*^max - m_omega (h - x_0) + beta_+^T (-27.83 - B_*^max). $
  In the _uniform bound_ ($T = 24$, bounding $-m_omega (h - x_0) <= 0$), we get $J_(x_0) (pi) <= -43.0465116 + (0.9701)^24 (15.2165116) = -35.70287 < -35.58 <= W_M (x_0)$. In the _state-by-state bound_ ($T = 23$), since $W_M (x_0) - [B_*^max - m_omega (h - x_0)]$ is strictly increasing on $x_0 in [b, h)$ by Lemma 1, its minimum is attained at $x_0 = b = 0.10$:
  $ W_M (x_0) - J_(x_0) (pi) &>= [W_M (0.10) - B_1 (0.10)] - beta_+^23 (-27.83 - B_*^max) \
  &>= 7.775594 - (0.9701)^23 (15.2165116) = +0.205614 > 0. $
  Consequently, no optimum can stay in $M$ for $23$ consecutive periods ($tau_H <= 23$). Finally, the lower bound $tau_H >= 3$ on $[0.10, 0.105]$ remains intact from the productive technology since two steps remain below $0.28$.
]

== Proposition 1 and Uniform Proof on $M_0 = [0.05, 0.10)$

We now examine the prior startup region $M_0 = [0.05, 0.10)$. To close the uniform horizon up to $b = 0.10$, we couple the witness path on $M_0$ with the global certified ceiling $Psi(0.10) = -35.166686$ (whose LP synthesis and continuous 3D B&B audit are developed in Section 5.2, Proposition 3).

#thm_box("Proposition", "1", [Analytical condition on $M_0$ and sharpened witness with horizon $tau_(.1) <= 9$])[
  1. *(Exact monotonicity condition in $eta$ and baseline bound $tau_(.1) <= 10$):* On $M_0 = [0.05, 0.10)$ with positive leisure $L$, the partial derivative of instantaneous utility with respect to $eta$ is $(partial u)/(partial eta) = log(c \/ (1 - L))$, so adverse evaluation at $(A_-, q_-, eta_+)$ strictly requires *$c < 1 - L = 0.25$*. Across the three steps of the baseline witness on $M_0$ ($0.05 -> 0.065 -> 0.0845 -> 0.100$ with $L = 0.75$), the resulting consumptions $[0.002495, 0.006286, 0.022068]$ all satisfy $c < 0.25$, yielding $tau_(.1) <= 10$ ($J(10; 0.05) = -43.899678 < -43.844826 = W_(M_0) (0.05)$).
  2. *(Sharpened witness and uniform extension to all of $M_0$ with $tau_(.1) <= 9$):* Replacing the previous path with the smoothed three-step trajectory $(K_0 -> 0.0595 -> 0.0755 -> 0.100)$ with effort $(0.45, 0.50, 0.60)$, whose stage utilities at $(A_-, q_-, eta_+)$ are $[-3.681867, -3.888538, -3.828711]$ and whose floor equals $W_(M_0)^"sharp" (0.05) = -43.540132$, and coupling it to the continuation ceiling $Psi(0.10) = -35.166686$ certified in Section 5.2, the $T = 9$-step prefix satisfies $J(9; 0.05) = -44.065405$, delivering strictly positive slack of $+0.525273$ (against the reference tail $W_M (0.10)$) and $+0.559826$ (against the CEGIS witness $W(0.10)$) uniformly for all $K_0 in [0.05, 0.10)$. Consequently, *$tau_(.1) <= 9$* is certified on all of $M_0$.
]

#proof_block(title: "Proof of Proposition 1")[
  Applying Lemma 1 to $M_0 = [b_0, h_0) = [0.05, 0.10)$, maximizing over $L in [0, 1)$ gives $C_"max,0"^+ = q_+ (0.10) + F_(A_+) (0.10, 1) - 0.05 = 0.100233$, $Delta_0^"exact" = (eta_- beta_- q_- dot 0.05) \/ C_"max,0"^+ = 0.311503 > Delta_0 = 0.3115$, $hat(R)_0 = -1.827$, and $B_*^((0), max) = (-1.827 - 0.3115) \/ (1 - beta_-) = -71.046512$ (with $B^((0)) (K_0) = B_*^((0)) - (eta_- q_-) \/ C_"max,0"^+ dot (0.10 - K_0)$ and constant slope $(B^((0)))'(K_0) = 6.4234$). For part (1), combining the uniform bound $B_*^((0), max) = -71.046512$ with MR's analytical ceiling $Psi(0.10) = -34.271388$, the $T = 10$-step prefix gives $J(10; 0.05) = B_*^((0), max) + beta_+^10 [Psi(0.10) - B_*^((0), max)] = -43.899678 < -43.844826 = W_(M_0) (0.05)$ (evaluated on the 3-step baseline witness with $L = 0.75$, where every step satisfies $c < 1 - L = 0.25$, certifying $tau_(.1) <= 10$). For part (2), consider the sharpened witness $W_(M_0)^"sharp" (K_0)$ with one-step temporary liquidation ($K_0 -> 0.0595$): first-stage consumption $c_0^"sharp" (K_0) = q_- K_0 + F_(A_-) (K_0, 0.45) - 0.0595$ satisfies $c_0^"sharp" (K_0) <= c_0^"sharp" (0.10^-) = 0.0822 < 1 - 0.45 = 0.55$ and $c_0^"sharp" (K_0) < C_"max,0"^+ = 0.100233$. Since $c_0^"sharp" < 1 - L$, the active branch takes $eta_+$, so $eta_-$ provides the derivative lower bound:
  $ (W_(M_0)^"sharp")'(K_0) >= eta_- (q_- + F_(A,K)^(-) (K_0, 0.45)) / (c_0^"sharp" (K_0)) > (eta_- q_-) / C_"max,0"^+ = (B^((0)))'(K_0) = 6.4234 #h(8pt) forall K_0 in [0.05, 0.10), $
  where $F_(A,K)^(-)$ denotes $(partial F_(A_-)) / (partial K)$. Likewise, on the ceiling $Psi$ certified in Section 5.2, exact $50$-digit `Decimal` interval auditing over $[0.05, 0.10]$ certifies $inf_(x in [0.05, 0.10)) Psi'(x) >= 91.23 > 6.4234 = (B^((0)))'(x)$, so $Psi(x_9) - B^((0)) (x_9)$ is also strictly increasing on all of $M_0$ and attains its supremum at $x_9 -> 0.10^-$. Consequently, $W_(M_0)^"sharp" (K_0) - B^((0)) (K_0; beta_-)$ is strictly increasing on $[0.05, 0.10)$ and attains its infimum at $K_0 = 0.05$. Regrouping as in Theorem 1 with $Psi(0.10) = -35.166686$:
  $ W_(M_0)^"sharp" (K_0) - J(9; K_0) &>= [W_(M_0)^"sharp" (0.05) - B^((0)) (0.05)] - beta_+^9 [Psi(0.10) - B_*^((0), max)] \ &= +0.525273 > 0, $
  guaranteeing $tau_(.1) <= 9$ uniformly over all of $M_0 = [0.05, 0.10)$ (combined with the absence of adverse exits below $0.05$, established in Theorem 8 of MR (2026) and continuously re-certified down to $b_"ext" = 0.0030$ in Section 5.2, Proposition 4).
]

Subsequent compression from the analytical bound $tau_H <= 23$ down to the grid limit $tau_H^"VFI" = 4$ via the deterministic CEGIS-LP architecture is presented in Section 5.2 (Proposition 3 and Figure 3).

== Proposition 2 and Continuous Certification of Adverse Exits (Table 2)

To complete the deterministic analytical certificate without discrete sampling, we verify the global upper exit bounds $E^+(K, a; l_0)$ that arise when the chosen state $K'$ leaves a subregion below $a$ ($a = b = 0.10$ on $M$, $a = h = 0.28$ on $H_1 = [0.28, 0.80)$). We denote the majorizing virtual resource by $cal(S)(K)$ to avoid any notational collision with the Skiba threshold $S_A$.

#thm_box("Proposition", "2", [Wronskian monotonicity and interval certification of adverse exits])[
  For any threshold pair $(a, l_0)$ with surplus consumption $c_"sup" (K; a, l_0) = cal(S)(K) - a$, where $cal(S)(K) = q_+ K + F_(A_+) (K, l_0) + (1 - l_0) t(K)$ and $t(K) = partial F_(A_+) \/ partial L (K, l_0) = 1.5 A_+ dot 2^(3\/2) K^(5\/2) l_0^(1\/2) (K + l_0)^(-5\/2)$, the exact immediate-utility envelope conditioned on not exceeding $a$ admits the self-contained closed form:
  $ E^+(K, a; l_0) = max_(eta in {eta_-, eta_+}) { eta log (c_"sup" (K; a, l_0) - t(K) omega^*(K, eta)) + (1 - eta) log omega^*(K, eta) }, $
  where $omega^*(K, eta) = min{1, (1 - eta) c_"sup" (K; a, l_0) \/ t(K)}$ is optimal leisure demand capped at unity. On every interval where $omega^* < 1$, the envelope identity gives exactly:
  $ (d E^+) / (d K) = (cal(S)'(K)) / (cal(S)(K) - a) - (1 - eta) (5 l_0) / (2 K (K + l_0)). $
  Defining the pointwise witness advantage $Delta_X (K) := W_X (K) - [E^+(K, a; l_0) + beta_- Psi^sharp (a)]$ (note $beta_-$ since $Psi^sharp (a) < 0$) and the ratio $R_X (K) := (cal(S)(K) - a) \/ c_X (K)$, evaluating the continuous Wronskian $Q_X (K) = cal(S)'(K) c_X (K) - c'_X (K)(cal(S)(K) - a)$ in $50$-digit `Decimal` interval arithmetic over $M$ ($l_0 = 0.44$) and $H_1$ ($l_0 = 0.60, l_0 = 0.57$) certifies $sup_M Q_M <= -0.04375 < 0$ (subinterval upper bounds in $[-0.06341, -0.04375]$), $sup_(H_1) Q_(H_1) <= -0.13124 < 0$ (subinterval upper bounds in $[-0.18976, -0.13124]$), $Delta'_M >= +0.0723 > 0$, $Delta'_(H_1) >= +0.0095 > 0$, and global concavity $Delta''_M <= -2.5107 < 0$, $Delta''_(H_1) <= -0.1889 < 0$, attaining the minimum at the left endpoint with margins $+0.094717$ at $K = 0.10$ and $+0.057148$ at $K = 0.28$.
]

#proof_block(title: "Proof of Proposition 2")[
  Let $X in {M, H_1}$ with witness $W_X (K) = u_"worst" (c_X (K), l_X) + beta_+ T_X$, consumption $c_X (K) = q_- K + F_(A_-) (K, l_X) - s_X > 0$, and tangent parameter $l_0 >= sup(X)\/2$ ($0.44 >= 0.14$ on $M$ and $0.57 >= 0.40$ on $H_1$), a sufficient condition for global dominance of the tangent on $L in [0, 1)$. Using $50$-digit `Decimal` intervals we first verify strict interiority of optimal envelope leisure across the entire region ($omega^*(K) in [0.5662, 0.6808] < 1$ on $M$ and $omega^*(K) in [0.4301, 0.5427] < 1$ on $H_1$), as well as strict dominance on the lower exit branch $s = 0$ ($W_X (K) - [E^+(K, 0; l_0) + beta_- Psi^sharp (0.05)] > 0$ uniformly on $M$ and $H_1$). Since $t'(K) \/ t(K) = 5 l_0 \/ (2 K (K + l_0)) > 0$ and $(t'\/t)'(K) = -5 l_0 (2 K + l_0) \/ (2 K^2 (K + l_0)^2) < 0$, differentiating each branch of $W_X$ and $E^+$ via the envelope at $omega^*(K) < 1$ gives at every smooth point (and for both one-sided derivatives at any kink):
  $ Delta'_X (K) >= (eta_- c'_X (K) R_X (K) - cal(S)'(K)) / (cal(S)(K) - a) + (1 - eta_+) (5 l_0) / (2 K (K + l_0)), #h(10pt) R_X (K) := (cal(S)(K) - a) / (c_X (K)) > 1. $
  The quotient derivative satisfies $R'_X (K) = Q_X (K) \/ c_X (K)^2$ with Wronskian $Q_X (K) := cal(S)'(K) c_X (K) - c'_X (K)(cal(S)(K) - a)$, whose derivative $Q'_X (K) = cal(S)''(K) c_X (K) - c''_X (K)(cal(S)(K) - a)$ cancels the term $cal(S)' c'_X$. Bounding $|Q'_X|$ on each subinterval $[k_L, k_R]$ via endpoints and unique peaks of $|F_(A, K thin K)|$ and $|t''|$, centered form yields $Q_M <= -0.04375 < 0$ across the $4$ subintervals of $M$ and $Q_(H_1) <= -0.13124 < 0$ across the $6$ subintervals of $H_1$. Thus $R_X (K)$ is strictly decreasing on all of $X$, yielding $inf_M Delta'_M >= +0.0723 > 0$ and $inf_(H_1) Delta'_(H_1) >= +0.0095 > 0$ (no interior minima). Moreover, on smooth regions:
  $ Delta''_X (K) <= ((cal(S)')^2 - eta_- (c'_X R_X)^2) / ((cal(S) - a)^2) + (eta_plus.minus c''_X) / c_X - (cal(S)'') / (cal(S) - a) + (1 - eta_+) (t' / t)'(K), $
  evaluating $eta c''_X \/ c_X$ at $eta_+$ when $c''_X > 0$ (on $[0.10, l_M\/4 = 0.17)$) and at $eta_-$ when $c''_X <= 0$. Partitioning $M$ into $8$ subintervals and $H_1$ into $10$ certifies $Delta''_M <= -2.5107 < 0$ and $Delta''_(H_1) <= -0.1889 < 0$. The only two kinks on $H_1$ —at $k_W = 0.406819$ where $c_(H_1) (K) = 1 - l_H$ ($W'_(H_1)$ drops from $3.954006$ to $3.952877$) and at $k_E = 0.573570$ where $(-E^+)'$ drops from $-1.652310$ to $-1.652744$— are both downward kinks preserving global concavity of $Delta_X$. Hence $Delta'_X$ attains its infimum at the right boundary ($Delta'_M (0.28^-) = +0.502666$, $Delta'_(H_1) (0.80^-) = +0.100489$) and $Delta_X$ attains its minimum at the left boundary: $+0.094717$ at $K = 0.10$ ($+0.062495$ against MR's unshifted analytical ceiling $Psi$) and $+0.057148$ at $K = 0.28$ with $l_0 = 0.57$ ($+0.024926$ against unshifted $Psi$).
]

Table 2 summarizes the quantitative interval audit of Proposition 2 at the regional endpoints against $Psi^sharp$ and the unshifted analytical ceiling $Psi$ (against the CEGIS-LP super-barrier $Psi$ of Section 5.2 at $p = 0\%$, the margins rise to $+0.787$ on $M$ and $+0.236$ on $H_1$).

#figure(
  table(
    columns: (1.10fr, 0.80fr, 1.10fr, 1.10fr, 1.95fr),
    inset: 6pt,
    align: center,
    stroke: 0.45pt + luma(160),
    fill: (x, y) => if y == 0 { rgb("#0b2c4d") } else if calc.even(y) { rgb("#f6f9fc") } else { white },
    table.header(
      text(fill: white, weight: "bold", size: 8.6pt)[Region],
      text(fill: white, weight: "bold", size: 8.6pt)[Policy $l_0$],
      text(fill: white, weight: "bold", size: 8.6pt)[Wronskian $sup Q$],
      text(fill: white, weight: "bold", size: 8.6pt)[Bound $inf Delta'$],
      text(fill: white, weight: "bold", size: 8.6pt)[Margin ($W - E^+ - beta_- Psi$)],
    ),
    [$M = [0.10, 0.28)$], [$0.44$], [$-0.04375 < 0$], [$+0.0723 > 0$], [$+0.0947$ ($Psi^sharp$) / $+0.0625$ ($Psi$)],
    [$H_1 = [0.28, 0.80)$], [$0.60$], [$-0.12362 < 0$], [$+0.0118 > 0$], [$+0.0561$ ($Psi^sharp$)],
    [$H_1 = [0.28, 0.80)$], [$0.57$], [$-0.13124 < 0$], [$+0.0095 > 0$], [$+0.0571$ ($Psi^sharp$) / $+0.0249$ ($Psi$)],
  ),
  caption: [Interval audit (50 digits) of Wronskian conditions and adverse-exit margins against analytical ceilings $Psi^sharp$ and $Psi$.],
)

// ============================================================================
// SECTION 4: ASYMPTOTIC EQUIVALENCE (A -> INFINITY) AND SECOND-ORDER LAW
// ============================================================================
= Asymptotic Equivalence under Scaling ($A -> oo$) and Second-Order Law

We now address the asymptotic problem of determining whether the full model with endogenous labor $L_t in [0, 1)$ exhibits the same power law as the simplified model with fixed labor $overline(L) = 1$ as $A -> oo$. Let $S_A$ denote the Skiba threshold under endogenous labor (unique under $beta theta > 1$), and $S_A^"fix" (overline(L))$ the analogous threshold under fixed supply $L_t equiv overline(L)$. We define $d = -rho > 0$, the excess homogeneity (increasing-returns exponent) $r = theta - 1 in (0, 1)$ (with $theta = 3\/2$, $r = 1\/2$ in the harmonic CES parameterization $d = 1$), $c_K = w^(theta\/rho) = 2^(3\/2) approx 2.828427$, $c_w = (1 - w)\/w = 1$, $nu = (1 - eta)\/eta$, and the reference steady-state capital $K_"ss" (A)$ where $F_(A,K) (K_"ss", 1) = D = 1\/beta - q$. It is useful to distinguish two scale regimes: the $L_t -> 0$ behavior of Theorem 2 (Part 1) governs exclusively the rescaled bottleneck regime $K_t = Theta(A^(-1\/r))$ around the trap threshold, whereas once the high steady state on the macroscopic plateau ($K_t = Theta(A^(1\/r))$) is reached, labor supply converges to the interior limit $L_"ss" = theta eta \/ (theta eta + 1 - eta) = 7\/9$ (Table 3).

== Theorem 2 (Part 1) and Corollary 1 ($beta theta > 1$)

#thm_box("Theorem", "2", [Part 1: Uniform convergence toward the asymptotic power law])[
  Fix the primitive parameters other than $A$ in the patient region with $d = -rho > 0$, $r = theta - 1 in (0, 1)$, and $beta theta > 1$. Let $c_K = lim_(k -> 0^+) F_1 (k, 1)\/k^theta = w^(theta\/rho) = 2^(3\/2)$. Rescaling $K_t = A^(-1\/r) k_t$ and $C_t = A^(-1\/r) c_t$ with $k_t, c_t = Theta(1)$, along every interior optimal action labor supply and the capital--labor ratio obey:
  $ L_t = Theta(A^(-d\/(r(1+d)))) -> 0, #h(12pt) K_t / L_t = Theta(A^(-1\/(r(1+d)))) -> 0 #h(8pt) (A -> oo). $
  Consequently, leisure disutility vanishes as $(1 - eta)|log(1 - L_t)| = O(A^(-d\/(r(1+d)))) -> 0$ and both normalized critical thresholds converge to the common physical replacement limit $(delta\/c_K)^(1\/r)$ for all $overline(L) in (0, 1]$:
  $ lim_(A -> oo) A^(1\/r) S_A^"fix" (overline(L)) = lim_(A -> oo) A^(1\/r) S_A = (delta / c_K)^(1\/r), #h(12pt) lim_(A -> oo) (S_A) / (S_A^"fix" (overline(L))) = 1. $
  In the standard calibration ($theta = 3\/2$, $r = 1\/2$, $delta = 0.08$, $c_K = 2^(3\/2)$), this limit is exactly $(delta\/c_K)^2 = 0.000800$.
]

#proof_block(title: "Proof of Theorem 2, Part 1")[
  With $K = A^(-1\/r) k$ and $C = A^(-1\/r) c$ ($r = theta - 1$, $rho = -d < 0$), normalized output equals:
  $ f_A (k, L) := A^(1\/r) F_A (A^(-1\/r) k, L) = c_K k^theta [1 + c_w (k / (A^(1\/r) L))^d]^(-theta\/d), #h(10pt) c_w = (1 - w) / w. $
  Under fixed labor $L equiv overline(L) in (0, 1]$, $(A^(1\/r) overline(L))^(-d) = O(A^(-d\/r)) -> 0$ and $f_A (k, overline(L)) -> c_K k^theta$. Under endogenous labor, multiplying the first-order condition $F_(A,L) (K, L) = nu C \/ (1 - L)$ by $A^(1\/r)$ yields:
  $ theta c_K c_w k^(theta + d) A^(-d\/r) L^(-1 - d) [1 + c_w ((A^(1\/r) L) / k)^(-d)]^(-1 - theta\/d) = (nu c) / (1 - L), $
  which forces $L = [theta c_K c_w k^(theta + d) \/ (nu c)]^(1\/(1+d)) A^(-d\/(r(1+d))) (1 + o(1)) -> 0$ and $K\/L = Theta(A^(-1\/(r(1+d)))) -> 0$. To prove convergence of the thresholds themselves, fix any $k_0 > (delta\/c_K)^(1\/r)$, let $K_0 = A^(-1\/r) k_0$, and construct a feasible three-phase expansion holding labor constant at $L_0$ ($L_0 = 3\/4$ in the endogenous problem; $L_0 = 1$ or $overline(L)$ under fixed labor):
  - _Phase I (bottleneck escape):_ Choosing $epsilon.alt_1 in (0, 1)$ with $c_K (1 - epsilon.alt_1) k_0^r > delta$ and a fixed macroscopic threshold $K_"esc" > 0$ sufficiently small so that $f_A (k, L_0) >= c_K (1 - epsilon.alt_1\/2) k^theta$ on $K_t <= K_"esc"$, consuming half the net surplus over $k_t$ reaches in $T_1 (k_0) < oo$ steps (independent of $A$) a level $k_(T_1) >= k_1 := max{2, (2\/[c_K (1 - epsilon.alt_1\/2)])^(1\/(theta - tilde(theta)))}$ where $tilde(theta) in (beta^(-1), theta)$ exists by $beta theta > 1$.
  - _Phase II (superexponential growth):_ Indexing by $j >= 0$ from $T_1$ and saving $K_(T_1+j+1) = [q K_(T_1+j) + F_A (K_(T_1+j), L_0)]\/2$, by induction $k_(T_1+j) >= 2^(tilde(theta)^j)$ and $k_(T_1+j+1) >= k_(T_1+j)^(tilde(theta)) >= 2^(tilde(theta)^(j+1))$, surpassing $K_"esc"$ in at most $J(A) <= (log log A)\/(log tilde(theta)) + O(1)$ steps (on the final jump we save exactly $K_(T_1+J+1) = K_"esc"$).
  - _Phase III (macroscopic plateau):_ Maintaining $K_"esc"$ yields consumption $A F_1 (K_"esc", L_0) - delta K_"esc" = Omega(A)$ and discounted utility at least $beta^(T_1+J+1) eta\/(1 - beta) dot log A - O(1)$.
  Since during Phases I--II consumption $C_t = Omega(A^(-1\/r))$ contributes cumulative utility at least $-(1 - beta^(T_1+J+1)) eta\/(r(1 - beta)) dot log A - O(1)$, whereas by resource bounds any path confined to $(0, K_0]$ (including any extinguishing optimum) has value bounded by $-eta\/(r(1 - beta)) dot log A + O(1)$, the dominant term $-eta\/(r(1 - beta)) dot log A$ cancels identically and the net surplus scales at least as:
  $ beta^(T_1 + J(A) + 1) (theta eta) / (r(1 - beta)) log A - O(1) >= c_1 (log A)^(1 - abs(log beta) \/ log tilde(theta)) - O(1) -> +oo, $
  since $beta tilde(theta) > 1 ==> 1 - abs(log beta) \/ log tilde(theta) > 0$. By contradiction, no optimum can extinguish from $K_0 = A^(-1\/r) k_0$ for large $A$, proving $limsup_(A -> oo) A^(1\/r) S_A <= (delta\/c_K)^(1\/r)$; combining with the physical lower bound $A^(1\/r) kappa_A -> (delta\/c_K)^(1\/r)$ establishes the common limit.
]

#thm_box("Corollary", "1", [Extension and uniqueness in the weak-patience regime $beta theta > 1$])[
  Assume only $beta in (0, 1)$ and *$beta theta > 1$*, without requiring the stronger local patience condition $beta [q + theta delta] > 1$. Defining the general thresholds $S_A^- := inf{K_0 > 0 : "some optimum from " K_0 " survives"}$ and $S_A^+ := sup{K_0 > 0 : "some optimum from " K_0 " extinguishes"}$, we have $kappa_A <= S_A^- <= S_A^+$, both converge to the same physical limit $(delta\/c_K)^(1\/r)$ as $A -> oo$, and for all sufficiently large $A$ there exists a unique Skiba point $S_A^- = S_A^+ = S_A$. We numerically verify the Corollary at $beta = 0.90$ ($beta theta = 1.35 > 1$, Euler root $(D\/(theta c_K))^2 = 0.002029$): between $A = 1.5$ and $A = 10^8$, the ratio $S_A \/ S_A^"fix" (1)$ falls monotonically from $1.05629$ to $1.00191$ ($A^2 S_A^"fix" (1) = 0.001714 < A^2 S_A = 0.001717 < 0.002029$).
]

#proof_block(title: "Proof of Corollary 1")[
  For all $beta in (0, 1)$, confinement to the compact set $[0, K_"max" (K_0, A)]$ ensures existence of optima and continuity of $V_A (K)$. To transfer the single-crossing argument to the $beta theta > 1$ regime we verify three explicit links on the objects defined in Section 3.1:
  1. *(Productive anchor at $b_A$ and local supermodularity on $(0, b_A]$):* Setting $b_A := (delta\/c_K + 1)^(1\/r) A^(-1\/r)$ (of order $Theta(A^(-1\/r))$), for all sufficiently large $A$ the local crossing bounds $L\/K > c$ hold on $(0, b_A]$, guaranteeing both sub-optimality of zero labor and positivity of the cross derivative $r_("red", K s) > 0$. Simultaneously, the three-phase expansion of Theorem 2 (Part 1) from $b_A$ delivers a productive payoff $Omega((log A)^(1 - tilde(kappa)))$ above the reference $-eta\/(r(1-beta)) log A$, establishing $S_A^+ <= b_A$. Moreover, no optimal path extinguishing from $K_0 <= b_A$ can exit to $[b_A, oo)$ and return: if it did, at the last time $T := sup{t >= 0 : K_t >= b_A}$ it would have $K_(T+1) < b_A$ and an extinguished continuation bounded by $O(1)$ above $-eta\/(r(1-beta)) log A$, losing $Omega((log A)^(1 - tilde(kappa)))$ compared to executing the expansion from $K_T >= b_A$; by monotonicity, every extinguished trajectory from $K_0 <= b_A$ remains confined to $(0, K_0]$.
  2. *(Exclusion of stationary optima when $E = D - theta delta >= 0$):* When $E < 0$, the margin $D < theta delta$ rules out interior stationary roots in $(0, b_A]$; when $E >= 0$ (as at $beta = 0.90$, where $D = 1\/0.90 - 0.92 = 0.1911$ and $E = D - theta delta = +0.0711 > 0$), the Euler equation does admit an interior stationary candidate $K_"stat" (A) = (D \/ (theta c_K))^(1\/r) A^(-1\/r) (1 + o(1))$. We distinguish two subcases:
     - If $E = D - theta delta > 0$, then $D\/theta > delta$, so $(D\/(theta c_K))^(1\/r) > (delta\/c_K)^(1\/r)$ and there exists $epsilon.alt_2 > 0$ independent of $A$ such that $K_"stat" (A) > [(delta\/c_K)^(1\/r) + epsilon.alt_2] A^(-1\/r)$ for all sufficiently large $A$; applying the three-phase construction of Theorem 2 (Part 1) from $K_0 = K_"stat" (A)$, the escape gain over the stationary path diverges to $+oo$ above the base term $-eta\/(r(1 - beta)) log A + O(1)$.
     - In the boundary case $E = 0$ ($D = theta delta$), although $A^(1\/r) K_"stat" (A) = (delta\/c_K)^(1\/r) + Theta(A^(-d\/r))$, combining the stationary conditions $F_(A, K) = theta delta$ and $F_(A, L) = nu C\/(1 - L)$ yields $L_"stat" = theta eta \/ (theta eta + 1 - eta) = Theta(1)$ and $C_"stat" \/ K_"stat" = delta c_w (K_"stat" \/ L_"stat")^d = Theta(A^(-d\/r)) -> 0$ (and analogously under fixed labor $overline(L)$). Consequently, the stationary trajectory yields utility $-eta(1 + d)\/(r(1 - beta)) log A + O(1)$, strictly dominated by pure _cake-eating_ $-eta\/(r(1 - beta)) log A + O(1)$ for all large $A$.
     In both cases $K_"stat" (A) in.not G_A (K_"stat" (A))$, proving that every optimum on $(0, S_A^+]$ converges asymptotically to $0$ or escapes $(0, b_A]$.
  3. *(Local regularity, Milgrom--Segal envelope, and uniqueness $S_A^- = S_A^+$):* Let $V_"surv" (K)$ (resp. $V_"ext" (K)$) be the supremum of the problem restricted to paths with $liminf_(t -> oo) K_t > 0$ (resp. $K_t -> 0$). In any neighborhood of an indifference point $K in [S_A^-, S_A^+] subset (kappa_A, b_A]$, every extinguished successor $s in G^-(K)$ and every survival successor $s' in G^+(K)$ satisfy $s' > K >= s$ (by monotonicity and absence of stationary optima), with compact correspondences and continuous value functions. Applying the directional envelope theorem of Milgrom and Segal (2002), the left-hand derivative of $V_"surv"$ and right-hand derivative of $V_"ext"$ satisfy the exact identity:
     $ V'_("surv") (K^-) = min_(s in G^+(K)) partial_K u_"red" (K, s) > max_(s in G^-(K)) partial_K u_"red" (K, s) = V'_("ext") (K^+), $
     where the strict inequality follows from strict increasing differences $r_("red", K s) > 0$, preventing a second downward crossing of $V_"surv" - V_"ext"$ and forcing $S_A^- = S_A^+ = S_A$ for all sufficiently large $A$.
]

== Finite Isomorphism, Pure Analytical Proof of $S_A^"fix" (1) < S_A$, and Second-Order Law

The next step relates both problems for arbitrary _finite_ productivity $A$ via an exact scaling isomorphism and analytically closes $S_A^"fix" (1) < S_A$ without relying on numerical verification.

#thm_box("Theorem", "2", [Part 2: Finite isomorphism and pure analytical proof of $S_A^"fix" (1) < S_A$])[
  1. *(Arbitrary fixed-supply isomorphism):* For all $A > 0$ and any constant labor level $overline(L) in (0, 1]$, degree-$theta = 1 + r$ homogeneity of $F_A (K, L)$ together with rescaling $tilde(K)_t = K_t \/ overline(L)$ induces the exact isomorphism with the full-capacity economy ($overline(L) = 1$) at productivity $A overline(L)^r$:
     $ S_A^"fix" (overline(L)) = overline(L) thin S_(A overline(L)^r)^"fix" (1), #h(12pt) kappa_A^"fix" (overline(L)) = overline(L) thin kappa_(A overline(L)^r) >= kappa_A^"fix" (1) = kappa_A. $
  2. *(Variational criterion and strict analytical inequality $S_A^"fix" (1) < S_A$):* Evaluating both problems at the endogenous Skiba point $S_A$, let the full-capacity welfare premium over the endogenous optimum be:
     $ Delta W_A^+ := V_A^"fix" (S_A; 1) - V_A^"endo" (S_A) >= Delta W_A^(pi^+) := J_A^"fix" (S_A; pi^+ |_(L=1)) - V_A^"endo" (S_A) > 0, $
     where $pi^+ = (K_t^+, L_t^+)$ denotes a productive optimum escaping from $K_0^+ = S_A$, and let $Delta W_A^- := sup_(pi^- in cal(O)_-^"fix") [J_A^"fix" (pi^-) - V_A^"endo" (S_A)] = O(A^(-d\/(r(1+d))))$ be the bound on paths confined to $(0, S_A]$. Fixing any $tilde(theta) in (beta^(-1), theta)$ as in Part 1, with $tilde(kappa) := (abs(log beta)) / (log tilde(theta)) in (kappa, 1)$ and $M = 2(1 + tilde(kappa))(1 + d)\/d$, for all sufficiently large $A$ the time to reach $k_t^+ >= (log A)^M$ along $pi^+$ satisfies the pure log-logarithmic bound:
     $ T_M (A) <= (1 + tilde(kappa)) / (abs(log beta)) log log A + O(1), #h(12pt) tilde(kappa) = (abs(log beta)) / (log tilde(theta)) in (kappa, 1). $
     At time $t^* = T_M (A)$, the intramarginal gain at $L = 1$ satisfies $Delta W_A^(pi^+) >= beta^(T_M) g_(T_M) >= c_(10) A^(-d\/(r(1+d))) (log A)^(1 + tilde(kappa)) >> O(A^(-d\/(r(1+d)))) = Delta W_A^-$. Consequently, there exists an explicit threshold $A_0$ such that for *all* $A >= A_0$ the strict inequality *$S_A^"fix" (1) < S_A$* holds by pure analytical proof.
]

#proof_block(title: "Proof of Theorem 2, Part 2")[
  Homogeneity of degree $theta = 1 + r$ gives $F_A (overline(L) tilde(K), overline(L)) = overline(L) F_(A overline(L)^r) (tilde(K), 1)$ and $eta log(overline(L) tilde(C)_t) = eta log tilde(C)_t + eta log overline(L)$, establishing the finite isomorphism. At $K_0 = S_A$, both a productive optimum $pi^+$ and an extinguishing optimum exist attaining $V_A^"endo" (S_A)$. For confined paths $pi^- in cal(O)_-^"fix"$ under $K_t^"f" <= S_A <= c_+ A^(-1\/r)$, comparing $V_A^"fix" (K_t^"f"; 1)$ against the _cake-eating_ floor yields $C_t^"f" \/ K_t^"f" >= chi_p^"fix" = Omega(1) > 0$; equipping $(K_t^"f")$ with labor $tilde(L)_t = c_0 A^(-d\/(r(1+d)))$, the CES loss and leisure cost yield $(F_A (K_t^"f", 1) - F_A (K_t^"f", tilde(L)_t)) \/ C_t^"f" = O(A^(-d\/(r(1+d))))$ and $Delta W_A^- = O(A^(-d\/(r(1+d))))$. Subtracting the normalized value $v_A (k) := V_A (A^(-1\/r) k) + eta\/(r(1-beta)) log A$, it suffices to prove $Delta W_A^(pi^+) >> A^(-d\/(r(1+d)))$ in four pure analytical steps:
  1. *(Invariance of $[0, k_*]$ and exit $T_epsilon.alt (A) <= abs(log beta)^(-1) log log A + O(1)$):* Since $k_0^+ = A^(1\/r) S_A > (delta\/c_K)^(1\/r) =: k_*$ for large $A$ and any path on $[0, k_*]$ with $k_(t+1) <= k_*$ is non-increasing in $K_t$ (bounding its normalized value by $v^"cake" (k_*) + O(1)$), the productive optimum $pi^+$ satisfies $k_t^+ > k_*$ for all $t >= 0$. Fix $epsilon.alt > 0$ sufficiently small so that on $k in (k_*, k_* + epsilon.alt]$ the maximum consumption compatible with staying in $(k_*, k_* + epsilon.alt]$ satisfies $eta log macron(c)(epsilon.alt) <= (1 - beta) v^"cake" (k_*) - 1$. If $pi^+$ takes $T_epsilon.alt (A) := inf{t >= 0 : k_t^+ > k_* + epsilon.alt}$ steps inside $(k_*, k_* + epsilon.alt]$, iterating Bellman up to $T_epsilon.alt$ gives $v^"cake" (k_*) <= v_A^"endo" (k_0^+) <= (1 - beta^(T_epsilon.alt))(v^"cake" (k_*) - 1\/(1-beta)) + beta^(T_epsilon.alt) v_A^"endo" (k_(T_epsilon.alt)^+)$. Since $v_A^"endo" (k_(T_epsilon.alt)^+) <= C_0 log A + O(1)$, we get $beta^(T_epsilon.alt (A)) [C_0 log A + O(1)] >= 1$, implying $T_epsilon.alt (A) <= abs(log beta)^(-1) log log A + O(1)$.
  2. *(Welfare floor at $k_* + epsilon.alt$ via doubly-exponential growth):* From any state $k >= k_* + epsilon.alt$, the Phases I--III policy of Part 1 reaches macroscopic scale in $T_1 (epsilon.alt) + |log tilde(theta)|^(-1) log log A$ steps (with $beta tilde(theta) > 1$), delivering the floor $v_A^"endo" (k_* + epsilon.alt) >= c_1 (log A)^(1 - tilde(kappa)) - C_2$, where $tilde(kappa) = abs(log beta) \/ log tilde(theta) in (kappa, 1)$.
  3. *(Bounding $T_M (A)$ between $k_* + epsilon.alt$ and $(log A)^M$):* Let $T_M (A) := inf{t >= 0 : k_t^+ >= (log A)^M}$ with $M = 2(1 + tilde(kappa))(1 + d)\/d$. While $k_t^+ < (log A)^M$, instantaneous normalized utility satisfies $u_"norm" (k_t^+, L_t^+) <= eta log(q k_t^+ + c_K (k_t^+)^theta) <= eta theta M log log A + C_3$, whereas $v_A^"endo" (k_(T_M)^+) <= C_4 log A$. Iterating Bellman between $T_epsilon.alt$ and $T_M$: $c_1 (log A)^(1 - tilde(kappa)) - C_2 <= eta theta M (log log A)\/(1 - beta) + beta^(T_M - T_epsilon.alt) C_4 log A$, forcing $beta^(T_M - T_epsilon.alt) >= c'_6 (log A)^(-tilde(kappa))$ and, combining with Step 1, *$T_M (A) <= (1 + tilde(kappa)) / (abs(log beta)) log log A + O(1)$* and $beta^(T_M (A)) >= c_6 (log A)^(-1 - tilde(kappa))$.
  4. *(Instantaneous gain at $t^* = T_M (A)$):* At the first hitting time $t^* = T_M (A)$ we have $k_(t^*)^+ >= (log A)^M$, so $K_(t^*)^+ >= A^(-1\/r) (log A)^M$; moreover, since $k_(t^* - 1)^+ < (log A)^M$, we also have $K_(t^*)^+ <= q K_(t^* - 1)^+ + F_A (K_(t^* - 1)^+, 1) <= A^(-1\/r) [q (log A)^M + c_K (log A)^(M theta)] -> 0$, justifying $F_1 (K_(t^*)^+, 1) asymp (K_(t^*)^+)^theta$ and $q K_(t^*)^+ \/ (A (K_(t^*)^+)^theta) = (k_(t^*)^+)^(-r) <= (log A)^(-M r) -> 0$, bounding consumption by $C_(t^*)^+ <= C_5 A F_1 (K_(t^*)^+, 1)$. Let $L_"cut" := min{1\/2, (K_(t^*)^+)^(d\/(1+d))}$. If $L_(t^*)^+ >= L_"cut"$, removing leisure yields $(1 - eta)|log(1 - L_(t^*)^+)| >= (1 - eta) L_"cut" >= c_7 min{1, A^(-d\/(r(1+d))) (log A)^(M d\/(1+d))}$. If $L_(t^*)^+ < L_"cut"$, then $K_(t^*)^+ \/ L_(t^*)^+ > (K_(t^*)^+)^(1\/(1+d))$ and, combining CES monotonicity with the elementary inequality $log(1 + x) >= (log 2) min{1, x}$ for all $x >= 0$, the consumption gain $eta log(1 + [F_A (K_(t^*)^+, 1) - F_A (K_(t^*)^+, L_(t^*)^+)] \/ C_(t^*)^+)$ satisfies $(F_A (K, 1) - F_A (K, L_(t^*)^+)) \/ C_(t^*)^+ >= c_8 min{1, (K_(t^*)^+ \/ L_(t^*)^+)^d} \/ C_5$ and hence $g_(t^*) >= c_9 min{1, (K_(t^*)^+)^(d\/(1+d))}$. Both cases guarantee $g_(t^*) >= c'_9 min{1, A^(-d\/(r(1+d))) (log A)^(M d\/(1+d))}$. Substituting $M = 2(1+tilde(kappa))(1+d)\/d$ ($M d \/ (1 + d) = 2(1 + tilde(kappa))$) gives:
     $ Delta W_A^+ >= Delta W_A^(pi^+) >= beta^(T_M (A)) g_(T_M (A)) >= c_(10) A^(-d\/(r(1+d))) (log A)^(1 + tilde(kappa)) >> O(A^(-d\/(r(1+d)))) = Delta W_A^-, $
     analytically closing $S_A^"fix" (1) < S_A$ for all sufficiently large $A$.
]

#obs_box("1", [Second-order asymptotic law: Part 1 and upper bound of Part 2 mechanized in Lean 4; lower bound of Part 2 heuristic up to $A = 10^8$])[
  Let $k_* := (delta\/c_K)^(1\/r)$, $lambda_K := q + theta delta > 1$ be the linearized expansion eigenvalue around $k_*$, $mu_K := abs(log beta) \/ (log lambda_K)$, and $kappa = abs(log beta) \/ (log theta)$. Balancing the initial logarithmic staying loss near $k_*$ against the future productive reward yields:
  $ (eta) / (1 - beta) log(k_* / Delta_k) + C_0 approx Delta_k^(mu_K) [C_oo (log A)^(1 - kappa) + C_"const"], $
  where $C_"const" approx |v^"cake" (k_*)|$ collects the _cake-eating_ level constant, two quantitative results emerge (whose full proof sketch, defining the rescaling $y_t = alpha^(1\/r) k_t$, explicit linearized policy $c_t^*$, sub-linearized quadratic coordinate $phi(x) = x - C x^2$, and consumption fraction $phi.alt(Delta_k) asymp (log log A)^(-1)$, is detailed in Appendix A.5 and mechanized in `MVS/Theorem2SecondOrder.lean`):
  1. *(Second-order ultraslow convergence — proved and mechanized in Lean 4):* The deviation $Delta_k (A) := A^(1\/r) S_A - k_*$ rigorously satisfies $Delta_k (A) asymp ([log log A] \/ [(log A)^(1 - kappa)])^(1\/mu_K)$ for all $beta theta > 1$, with $phi.alt(Delta_k)$ subdominant as $O(log log log A)$ relative to $log log A$ in the first-order inversion. In our calibration ($lambda_K = 1.04$, $mu_K = 0.77661$, $kappa = 0.07512$, $(1 - kappa)\/mu_K = 1.19092$, $1\/mu_K = 1.28765$), the large constant shift $C_"const" approx 336$ acts as a pre-asymptotic brake alongside the moderate exponent $1 - kappa = 0.9249$, explaining why at $A = 10^8$ a $+3.9\%$ excess still persists ($A^2 S_A = 0.000831$ vs. $0.000800$).
  2. *(Relative gap via Milgrom--Segal envelope — upper bound mechanized in Lean 4; lower bound heuristic):* From the $t = 0$ term alone of the telescoping budget in $phi(x)$ we get $c_0 <= 2 lambda_K Delta_k$, rigorously yielding the upper bound $(S_A - S_A^"fix" (1)) \/ S_A <= (8\/(eta k_*)) Delta_k (A) Delta W_A^+ = O((log log A)^(1 + 1\/mu_K) \/ (log A)^(1 + (1 - kappa)\/mu_K))$. In the (heuristic) lower bound, the factor $phi.alt(Delta_k) asymp (log log A)^(-1)$ does survive at first order in the envelope slope, explaining the gentle drift of the ratio $(S_A - S_A^"fix" (1)) \/ (S_A dot Delta_k dot Delta W_A^+)$ in Table 3 ($29.35$ at $A = 10^2$ to $22.36$ at $A = 10^8$).
]

Table 3 and Figure 1 report continuous VFI verification on a refined logarithmic mesh in $k = A^2 K$ from $A = 0.75$ to $A = 10^8$ (reaching steady-state capitals on the order of $k_"ss" tilde.op A^(5\/2) = 10^(20)$ without grid truncation), confirming across every row: (i) $0 < Delta W_A^(pi^+) <= Delta W_A^+$; (ii) polylogarithmic decay $Delta W_A^+ = Theta((log log A)\/(log A))$ with $T_"esc" (A)$ growing from $97$ to $126$ and $Delta_k$ falling from $0.000052$ ($10^2$) to $0.000031$ ($10^8$); (iii) exact convergence of steady-state labor toward $L_"ss" = (theta eta)\/(theta eta + 1 - eta) = 7\/9 approx 0.777778$; (iv) harmonic decay $Delta W_A^- = O(A^(-1))$ dominated at $A = 10^8$ by $beta^(126) = 0.02154$ by over six orders of magnitude; and (v) $A^2 S_A^"fix" (1) < A^2 S_A$ with ratio decreasing from $1.01981$ to $1.00035$.

#v(0.3em)
#figure(
  table(
    columns: (0.65fr, 0.96fr, 0.96fr, 0.85fr, 0.90fr, 0.72fr, 0.72fr, 0.72fr, 0.62fr, 0.75fr),
    inset: 4.2pt,
    align: center,
    stroke: 0.45pt + luma(160),
    fill: (x, y) => if y == 0 { rgb("#0b2c4d") } else if calc.even(y) { rgb("#f6f9fc") } else { white },
    table.header(
      text(fill: white, weight: "bold", size: 7.7pt)[$A$],
      text(fill: white, weight: "bold", size: 7.7pt)[$A^2 S_A^"fix" (1)$],
      text(fill: white, weight: "bold", size: 7.7pt)[$A^2 S_A$],
      text(fill: white, weight: "bold", size: 7.7pt)[Ratio],
      text(fill: white, weight: "bold", size: 7.7pt)[$Delta_k$],
      text(fill: white, weight: "bold", size: 7.7pt)[$Delta W_A^(pi^+)$],
      text(fill: white, weight: "bold", size: 7.7pt)[$Delta W_A^+$],
      text(fill: white, weight: "bold", size: 7.7pt)[$R_"env"$],
      text(fill: white, weight: "bold", size: 7.7pt)[$T_"esc"$],
      text(fill: white, weight: "bold", size: 7.7pt)[$L_"ss"$],
    ),
    [$0.75$], [$0.000875$], [$0.000892$], [$1.01981$], [$0.000092$], [$8.357$], [$8.749$], [---], [$97$], [$0.7817$],
    [$1.50$], [$0.000867$], [$0.000877$], [$1.01079$], [$0.000077$], [$5.095$], [$5.292$], [---], [$106$], [$0.7803$],
    [$3.00$], [$0.000863$], [$0.000869$], [$1.00614$], [$0.000069$], [$3.133$], [$3.231$], [---], [$110$], [$0.7795$],
    [$10.0$], [$0.000858$], [$0.000861$], [$1.00275$], [$0.000061$], [$1.530$], [$1.566$], [---], [$113$], [$0.7786$],
    [$30.0$], [$0.000855$], [$0.000856$], [$1.00169$], [$0.000056$], [$0.999$], [$1.017$], [---], [$114$], [$0.7783$],
    [$100$], [$0.000851$], [$0.000852$], [$1.00122$], [$0.000052$], [$0.782$], [$0.794$], [$29.35$], [$116$], [$0.7780$],
    [$10^3$], [$0.000846$], [$0.000846$], [$1.00087$], [$0.000046$], [$0.664$], [$0.668$], [$27.84$], [$118$], [$0.7779$],
    [$10^6$], [$0.000835$], [$0.000836$], [$1.00048$], [$0.000036$], [$0.562$], [$0.562$], [$23.95$], [$123$], [$0.7778$],
    [$10^8$], [$0.000831$], [$0.000831$], [$1.00035$], [$0.000031$], [$0.513$], [$0.513$], [$22.36$], [$126$], [$0.7778$],
  ),
  caption: [VFI verification in $log k$ scale up to $A = 10^8$ (Theorem 2 and Observation 1). Here $Delta_k := A^2 S_A - 0.000800$ and $R_"env" := (S_A - S_A^"fix" (1)) \/ (S_A dot Delta_k dot Delta W_A^+)$ (reported in the asymptotic regime $A >= 10^2$, declining from $29.35$ to $22.36$); note $0 < Delta W_A^(pi^+) <= Delta W_A^+ -> 0^+$ and $L_"ss" -> 7\/9$.],
)

#figure(
  image("figures/en/fig2_scaling.svg", width: 92%),
  caption: [(a) Uniform convergence of $A^2 S_A^"fix" (1)$ and $A^2 S_A$ toward $(delta\/c_K)^2 = 0.000800$ (inset: weak-patience regime $beta = 0.90$ of Corollary 1). (b) Pure analytical proof $beta^(T_M) g_(T_M) >> O(A^(-1))$, decay of $Delta W_A^(pi^+) <= Delta W_A^+$, and steady-state limit $L_"ss" -> 7\/9$.],
)

// ============================================================================
// SECTION 5: CEGIS-LP ARCHITECTURE AND DETERMINISTIC CERTIFICATION
// ============================================================================
= CEGIS-LP Architecture, Deterministic Certification, and Scalability

To synthesize barriers far sharper than closed-form affine bounds, chain subregions down to the immediate neighborhood of the Skiba point, transfer the methodology to alternative technologies, and scale to wide parameter boxes, we formalize the general *_CEGIS-LP / log-PWL_* engine.

== Proposer--Verifier Architecture, LP Formulation, and `libm`-Free Audit

The design strictly separates heuristic/optimizing candidate generation (_Proposer_) from mathematical certification (_Verifier_), summarized visually in Figure 2:

1. *Continuous `log-PWL` parameterization with analytical tails:* Over a strictly increasing knot grid $k_0 < k_1 < dots < k_n$ in coordinates $z = log K$ ($z_i = log k_i$), any candidate function $f : (0, oo) -> R$ (whether ceiling $Psi$, witness $W$, or staying barrier $B_theta$) is uniquely determined by its vector of nodal heights $y = (y_0, dots, y_n) in R^(n+1)$ and its two analytical asymptotic slopes $(s_"lo", D_"hi")$:
   $ f(K) = cases(
     y_0 + s_"lo" (log K - z_0) & "if " K <= k_0, \
     y_i + s_i (log K - z_i) & "if " K in [k_i, k_(i+1)] thin (s_i := (y_(i+1) - y_i)/(z_(i+1) - z_i)), \
     y_n + D_"hi" (log K - z_n) & "if " K >= k_n,
   ) $
   where for global ceilings $Psi$ on $(0, oo)$ we set $s_"lo" = eta_- \/ (1 - beta_-)$ and $D_"hi" = eta_+ \/ (1 - beta_+)$, for witnesses $W$ on $[b, oo)$ we use the sub-Bellman tail slope $s_"hi" <= eta_- \/ (1 - beta_-)$ ($s_"hi" = 0$ in the bounded CES economy and $s_"hi" > 0$ on the homogeneous AK ray of Case 4), and for barriers restricted to $M = [b, h)$ we set $s_"lo" = D_"hi" = 0$ with $k_0 = b, k_n = h$.

2. *Sparse Linear Programming Formulation (HiGHS _Proposer_):* At each round $r$, given an active finite collocation set $cal(C)_r = {(K_m, L_m, K'_m)}_(m=1)^(M_r)$ (formed by knots, midpoints, quarter-points, and the worst accumulated counterexamples from previous rounds), the _Proposer_ solves via HiGHS the sparse linear program in $(y, t) in R^(n+1) times R_(>= 0)^(n_"tv")$:
   $ min_(y, t) quad sum_(i=0)^n w_i y_i + lambda_"TV" sum_(j in cal(J)_"tv") t_j $
   subject to:
   - _Worst-case Bellman inequalities_ on $(K_m, L_m, K'_m) in cal(C)_r$ (evaluating $f(K_m)$ and $f(K'_m)$ as exact linear convex combinations of two adjacent knots, with sign of $beta in {beta_-, beta_+}$ fixed by reference pass):
     $ f(K_m) &>= u_"up" (c_m, L_m) + beta f(K'_m) + m_"slk" #h(10pt) ("for " Psi), \
       f(K_m) &<= u_"worst" (c_m, L_m) + beta f(K'_m) - m_"slk" #h(10pt) ("for " W), $
     and analogously on $cal(C)_r subset M^2$ for staying barrier $B_theta$ (with option to directly maximize the minimum margin $min_i (W(k_i) - y_i)$).
   - _Monotonicity and regional derivative bounds:_ $y_(i+1) - y_i >= m_("min", i) k_(i+1) (z_(i+1) - z_i)$ (guaranteeing $f'(K) >= m_("min", i)$, in particular $inf_(M_0) Psi' > (B^((0)))'$ and minimum slope on $M$).
   - _Total-variation (TV) regularization on #box[log-slopes]:_ $t_j >= |s_(j+1) - s_j|$ for interior knots $j in cal(J)_"tv"$.

3. *Continuous Branch-and-Bound audit and certified residuals $d_"ub,iv"$:* $100\%$ of mathematical validity rests on the _Verifier_. It partitions the continuous domain into 3D boxes $(K, K', L)$ (or 1D in $K$ for $W$ and analytical tails) via Branch-and-Bound with centered form and monotonicity, requiring every terminal leaf to satisfy strictly in directed-rounding interval arithmetic (native Rust core via `f64::next_down`/`next_up` and $50$-digit `Decimal` intervals in Python with `libm`-free logarithm via two-step range reduction; we denote by $overline("iv")[dot.c]$ the upper endpoint of the interval enclosure):
   $ d_"ub,iv"^(B_theta) &:= sup_((K, K', L, theta_"par") in M^2 times [0,1) times cal(P)) overline("iv")[u(c, L) + beta B_theta (K') - B_theta (K)] <= 0, \
   d_"ub,iv"^Psi &:= sup_((K, K', L, theta_"par") in R_(>0)^2 times [0,1) times cal(P)) overline("iv")[u(c, L) + beta Psi(K') - Psi(K)] <= 0, \
   d_"ub,iv"^W &:= sup_((K, theta_"par") in [b, oo) times cal(P)) overline("iv")[W(K) - (u_"worst" (c_W (K), L_W (K)) + beta W(K'_W (K)))] <= 0, $
   alongside continuous derivative bounds $< b$ and $< h$, and positive adverse-exit margins $E^+$ on $M, H_1, H_2$.

#v(0.2em)
#alg_box("1", "CEGIS-LP Loop + Continuous Branch-and-Bound Verifier")[
  1. *Initialization:* Fix initial log-spaced mesh $k_0 < dots < k_n$, analytical tails $(s_"lo", D_"hi")$ (or $s_"hi"$ on witnesses), and initial collocation grid $cal(C)_0$.
  2. *For round* $r = 1, dots, r_max$:
     - *(Proposer LP):* Solve the sparse LP in HiGHS on $cal(C)_(r-1)$ with TV regularization and slack margins $m_"slk" > 0$, obtaining nodal heights $y^((r))$ and continuous `log-PWL` spline $f^((r))$.
     - *(Verifier B&B):* Audit $f^((r))$ over the entire continuous domain via 3D/1D B&B with centered form; if all leaves verify $d_"ub,iv" <= 0$ in directed-rounding interval arithmetic and pass tail and derivative audits, *return* certificate $f^((r))$.
     - *(Counterexample refinement):* Extract the $N_"ce"$ worst violating boxes from the B&B tree, insert their critical points into $cal(C)_r <- cal(C)_(r-1) union cal(E)_r$ (and optionally new knots), and continue to $r + 1$.
]

#v(0.2em)
#figure(
  image("figures/en/fig_arch.svg", width: 98%),
  caption: [Decoupled _Proposer--Verifier_ architecture of the CEGIS-LP engine, Trusted Computing Base (TCB) boundary, and parallel formal verification branch in Lean 4.],
)

== Case 1: Deterministic LP Synthesis, Non-Stationary Chain ($5 -> 4$), and Cascade to $b_"ext" = 0.0030$

#thm_box("Proposition", "3", [Deterministic CEGIS-LP certificate (Case 1A) and non-stationary decomposition (Case 1C)])[
  Let $(B_theta, Psi, W)$ be the continuous `log-PWL` triple deterministically synthesized via HiGHS-LP over the full box $cal(P)$ ($57$-knot $B_theta$ —with a compact pruned $22$-knot version— on $M = [0.10, 0.28)$; $193$-knot $Psi$ with analytical tails at $10^(-4)$ and $90$; $74$-knot $W$ on $[0.10, 5.5]$). Under `libm`-free 3D/1D B&B audit ($d_"ub,iv"^(B_theta) = -0.000200 <= 0$, $d_"ub,iv"^Psi = -0.000100 <= 0$, $d_"ub,iv"^W = -4.51 times 10^(-7) <= 0$, and $inf_(M_0) Psi' = 91.23 > 6.4234$):
  1. At the endpoints of $M$, $B_theta (0.10) = -56.6905$ and $B_theta (0.28) = -52.3524$; against witness $W_M$ and ceiling $Psi^sharp$, the margin on $M$ reaches $19.0600$ (against ceiling $24.5153$) and the horizon drops to *$T_theta = 9$*. Coupling $(Psi, W, B_theta)$, the margin rises to $21.0857$ (ceiling $24.2013$) and compresses the certified horizon to *$T_"full" = 5$*.
  2. *Gap decomposition ($5 -> 4 = tau_H^"VFI"$):* Synthesizing finite-horizon non-stationary chains $\{J_k\}_(k=0)^T$ yields *$T_"ns" (cal(P)) = 5$* over the full box $cal(P)$ (slack $+0.3055$) and *$T_"ns" (theta_0) = 4 = tau_H^"VFI"$* at the center point $theta_0 = (0.75, 0.92, 0.97, 0.70)$ (slack $+0.0942$). Thus, the single additional period ($5$ vs. $4$) stems entirely from parameter uncertainty over box $cal(P)$, saturating the bound at the center point with zero structural gap.
]

#cert_box(title: "Certification and Verified Inequalities (Case 1A and 1C)")[
  For the non-stationary horizon of Case 1C, we define the worst-case staying Bellman operator on bounded functions $J : M -> R$ by:
  $ (cal(T)_(cal(P))^+ J)(K) := sup_((K', L, theta_"par") in M times [0,1) times cal(P)) [ u(q K + F_A (K, L) - K', L) + beta J(K') ]. $
  The 3D B&B verifier interval-audits the chain $J_0 >= Psi|_M$, $J_k >= cal(T)_(cal(P))^+ J_(k-1)$ ($k = 1, dots, T$), and certifies $inf_(K in M) [W(K) - J_T (K)] > 0$ (at $T = 5$ on $cal(P)$ and $T = 4$ on $\{theta_0\}$).
]

#v(0.2em)
#figure(
  table(
    columns: (1.5fr, 0.8fr, 0.9fr, 0.9fr, 1.1fr, 1.0fr),
    inset: 5pt,
    align: center,
    stroke: 0.45pt + luma(160),
    fill: (x, y) => if y == 0 { rgb("#0b2c4d") } else if calc.even(y) { rgb("#f6f9fc") } else { white },
    table.header(
      text(fill: white, weight: "bold", size: 8.3pt)[LP Configuration],
      text(fill: white, weight: "bold", size: 8.3pt)[$B_theta$ Knots],
      text(fill: white, weight: "bold", size: 8.3pt)[$T_theta$ ($W_M$)],
      text(fill: white, weight: "bold", size: 8.3pt)[$T_"full"$],
      text(fill: white, weight: "bold", size: 8.3pt)[$d_"ub,iv"^(B_theta)$],
      text(fill: white, weight: "bold", size: 8.3pt)[Synthesis (s)],
    ),
    [Base CEGIS-LP (unpruned)], [$57$], [$9$], [$5$], [$-0.000200$], [$2.29$],
    [Compact CEGIS-LP (pruned grid)], [$22$], [$9$], [$5$], [$-0.000200$], [$0.95$],
  ),
  caption: [Compactness ablation of deterministic LP synthesis in Case 1A (reproducible sparse HiGHS over full box $cal(P)$).],
)

Combining Theorem 1 and Proposition 3 yields the complete deterministic sharpening cascade on $M = [0.10, 0.28)$ illustrated in Figure 3:
- *2-step blocks ($B_0$):* $-38.144176 ==>$ *$tau_H <= 46$* (slack $>= 2.564$).
- *Closed 1-step affine barrier ($B_1$, Theorem 1):* $[-43.356, -43.047] ==>$ *$tau_H <= 23$* (slack $7.776$).
- *Adaptive CEGIS-LP barrier ($B_theta$, Proposition 3):* $[-56.6905, -52.3524] ==>$ *$T_theta = 9$* (against $W_M$, matching the exact restricted dynamic programming limit $tau_H^"DP" = 9$) and *$T_"full" = 5$* with $(Psi, W, B_theta)$, closing at *$T_"ns" (theta_0) = 4 = tau_H^"VFI"$*.

#v(0.2em)
#figure(
  image("figures/en/fig1_barrier.svg", width: 100%),
  caption: [(a) Comparison of analytical barriers ($B_0, B_1$) and deterministic CEGIS-LP ($B_theta$, $57$ knots; compact $22$-knot version equivalent) against $W_M$ and $Psi^sharp$ on $M = [0.10, 0.28)$. (b) Complete horizon cascade from $tau_H <= 46$ down to $T_"full" <= 5$ and $T_"ns" (theta_0) = 4 = tau_H^"VFI"$.],
)

A prominent quantitative limitation in MR (2026) was the lack of an explicit horizon on the corridor between the Skiba threshold $S_A < 0.0025$ and $K_0 = 0.10$; Proposition 1 lowered that edge from $0.10$ to $0.05$. The next proposition closes nearly that entire gap (Figure 4):

#thm_box("Proposition", "4", [Continuous CEGIS-LP cascade nearly down to the Skiba threshold ($b_"ext" = 0.0030$, Case 1B)])[
  Consider the extended domain $[b_"ext", 0.28)$ with $b_"ext" = 0.0030$ (closing *$99.5\%$* of the gap $[0.0025, 0.10)$ and *$98.6\%$* of the width $(S_A, 0.10)$ between $S_A = 0.001588$ and $0.10$), partitioned into $16$ orthogonal subboxes $(4_A times 4_beta)$ of $(A, beta)$ with exit consumption on $[0.0030, 0.28)$ globally evaluated via $l_0 = 0.1695 > h\/2 = 0.14$. On each of the $16$ subboxes we continuously certify $(Psi, W)$, derivative $< b_"ext"$, positive adverse exit below $b_"ext"$ (global minimum $+0.1326$), and a contiguous $5$-stage cascade of staying barriers over the subregions:
  $ [0.003, 0.006]_(T_1 <= 21), thin [0.006, 0.015]_(T_2 <= 13), thin [0.015, 0.040]_(T_3 <= 8), thin [0.040, 0.100]_(T_4 <= 5), thin [0.100, 0.280]_(T_5 <= 5). $
  Consequently, for every initial condition $K_0 in [0.0030, 0.28)$ and every parameter in $cal(P)$, the maximum total escape time to $H = [0.28, oo)$ is certified at most *$T_"total" <= 21 + 13 + 8 + 5 + 5 = 52$* periods.
]

#cert_box(title: [Certification, $(A, beta)$ Partitioning, and Monotone Concatenation (Case 1B)])[
  The $16$ subboxes are partitioned exclusively in $(A, beta)$ ($4_A times 4_beta$) and not in $(q, eta)$ because the position of the Skiba threshold $S_A$ (scaling as $A^(-2)$) and the temporal contraction rate $beta^(T_i)$ dominate the sensitivity of ceiling $Psi$ and barriers $B_i$ near $b_"ext" = 0.0030$, while $(q, eta)$ retain a narrow relative width ($plus.minus 10^(-4)$). Since certified absence of adverse exits below $b_"ext"$ implies $S_A < 0.0030$ across all of $cal(P)$, the productive steady state uniformly satisfies $K_"ss" (theta_"par") > 0.60$ with no interior steady states on $[b_"ext", 0.28]$, and supermodularity ensures non-decreasing monotonicity of optimal policies in $K$ (Dechert & Nishimura, 1983, for fixed labor; and under endogenous labor via the positive cross derivative $r_("red", K s) > 0$ defined in Section 3.1; Kamihigashi & Roy, 2007; MR, 2026), every optimal escape path on $(S_A, 0.60]$ obeys strict monotonicity $K_(t+1) > K_t$: once the path crosses the right boundary of stage $i$ into stage $i + 1$, it cannot fall back to stage $i$, allowing direct summation of the per-stage horizons ($T_"total" <= sum_(i=1)^5 T_i = 52$).
]

#v(0.2em)
#figure(
  image("figures/en/fig_nearskiba.svg", width: 96%),
  caption: [Logarithmic state-space map from $S_A = 0.001588$ to $H_2 = [0.80, oo)$, showing the $5$ chained stages on $[0.0030, 0.28)$ with their stepped barriers $B_(theta, i)$ against $W$ and $Psi$, closing $99.5\%$ of the gap to $S_A$.],
)

== Deterministic Transferability and Scalability (Cases 4 and 6)

To preserve direct traceability with the identifiers in the certificate archive (`cegis_certificates.json.xz`) and the standalone auditor (`auditor/audit_standalone.py`), we retain the original `Cases 1–6` numbering, grouping the deterministic stress tests here (Cases 4 and 6) and the stochastic extensions in Section 6.3 (Cases 2, 3, and 5).

=== Case 4: Transferability to the Piecewise-Continuous $A K$ Regime (Endogenous Growth)

As a concise test of transferability to endogenous growth models without manual tuning of the _CEGIS-LP_ architecture, we consider a piecewise-linear specification in which from $h = 0.28$ onward marginal returns to capital cease diminishing and production adopts a linear asymptotic regime $F_"AK" (K, L) = (K\/h) F_A (h, L)$ for all $K >= h$ (preserving CES technology on $K < h$), with total resources $Y_"AK" (K, L) = q K + F_"AK" (K, L)$. Since income grows linearly without bound, asymptotic value diverges logarithmically with exact limiting slope $D_"hi" = eta_+ \/ (1 - beta_+)$.

#thm_box("Proposition", "5", [CEGIS-LP transferability to the piecewise-continuous $A K$ regime (Case 4)])[
  Under the hybrid CES--AK technology on parameter box $cal(P)$, the pair $(Psi_"AK", W_"AK")$ ($196$ and $74$ knots) synthesized via sparse CEGIS-LP satisfies $d_"ub,iv"^Psi = -0.000100 <= 0$ (audited by 3D B&B on $[10^(-4), 25.0]$ plus analytical tails), $d_"ub,iv"^W = -2.66 times 10^(-6) <= 0$ (audited on $[0.10, 3.5]$ plus exact homogeneous ray on $[3.5, oo)$ with residual $-0.000250 <= 0$), strict interiority of leisure $omega^*(oo) = 0.9913 < 1$, and absence of adverse exits on all of $[0.28, oo)$:
  1. *Critical values at $h = 0.28$:* $Psi_"AK" (0.28) = +243.4645$ and $W_"AK" (0.28) = +238.1434$ (with $W_"AK" (0.10) = +209.7896$).
  2. *Compressed escape horizon:* Bounding with $B_theta$ and the pair $(Psi_"AK", W_"AK")$, maximum transit time on $M$ drops to *$T_"AK" = 4$* periods ($inf_M (W - B_theta) = +266.1664$, $sup_M (Psi_"AK" - B_theta) = +295.9307$).
  3. *Complete adverse-exit audit:* Using 1D B&B on $M$ and $[0.28, 3.5]$ plus the analytical homogeneous ray on $[3.5, oo)$ certifies $m_(M,"iv") = +3.6786$, $m_(H_1,[0.28,3.5],"iv") = +3.5193$, and $m_(H_2,[3.5,oo),"iv") = +59.7121$, together with derivative slacks $< b$ of $+295.08$ and $< h$ of $+82.01$.
]

#cert_box(title: [Exact Reduction of the Homogeneous Ray on the AK Tail $[3.5, oo)$])[
  For all $K = lambda k_"tail"$ with $k_"tail" = 3.5$ and $lambda >= 1$, proportional policy scaling $(K, K', L) |-> (lambda k_"tail", lambda k'_"tail", L_"tail")$ preserves feasibility and scales consumption linearly as $c(lambda) = lambda c_"tail"$ because $Y_"AK" (lambda k_"tail", L_"tail") = lambda Y_"AK" (k_"tail", L_"tail")$. With $k'_"tail" = 5.6830 > 3.5$, both $K$ and $K'$ lie on the logarithmic tail $W_"AK" (x) = W_"AK" (k_"tail") + s_"hi" log(x\/k_"tail")$; thus the sub-Bellman inequality $W_"AK" (lambda k_"tail") <= u_"worst" (lambda c_"tail", L_"tail") + beta W_"AK" (lambda k'_"tail")$ reduces to checking the base point $k_"tail" = 3.5$ (where $W_"AK" (k'_"tail") > 0$ and the $50$-digit `Decimal` residual equals $-0.000250 <= 0$) together with the slope condition $(1 - beta_-) s_"hi" <= eta_-$, guaranteeing $d\/d(log lambda) [W_"AK" - u - beta W_"AK"] <= 0$ for all $lambda >= 1$.
]

=== Case 6: Stress Tests on Wide Parameter Boxes (Up to $10 times$)

The reference box $cal(P)$ has a narrow radius ($plus.minus 0.001$ in $A$, $plus.minus 0.0001$ in $beta, q, eta$). To demonstrate that the CEGIS-LP engine is a general method rather than overfitted to a pointwise neighborhood, we run stress tests on two parameter families widened up to $10 times$ in rates and $plus.minus 1.33\%$ macroeconomic uncertainty in productivity: `MR_Box_7_1` ($A in [0.749, 0.751]$, $beta in [0.969, 0.971]$, $q in [0.919, 0.921]$, $eta in [0.699, 0.701]$) and `Macro_10x_Box` ($A in [0.740, 0.760]$, $beta in [0.969, 0.971]$, $q in [0.919, 0.921]$, $eta in [0.699, 0.701]$).

#thm_box("Proposition", "6", [Certified scalability of CEGIS-LP on wide parameter boxes (Case 6)])[
  Partitioning `MR_Box_7_1` into $8$ subboxes ($2_beta times 2_q times 2_eta$) and `Macro_10x_Box` into $128$ subboxes ($16_A times 2_beta times 2_q times 2_eta$), CEGIS-LP synthesizes and fully interval-audits across all subboxes a triple $(Psi, W, B_theta)$ satisfying positive adverse exits on $M, H_1, H_2$, derivatives $< b \/ < h$, and compressed uniform horizon *$T_"full" = 6$* periods (Table 5).
]

#v(0.2em)
#figure(
  table(
    columns: (1.18fr, 0.78fr, 1.32fr, 0.54fr, 0.76fr, 0.74fr, 0.74fr, 0.72fr, 0.80fr),
    inset: 4.5pt,
    align: center,
    stroke: 0.45pt + luma(160),
    fill: (x, y) => if y == 0 { rgb("#0b2c4d") } else if calc.even(y) { rgb("#f6f9fc") } else { white },
    table.header(
      text(fill: white, weight: "bold", size: 8.0pt)[Box],
      text(fill: white, weight: "bold", size: 8.0pt)[#box[Subboxes]],
      text(fill: white, weight: "bold", size: 8.0pt)[Range $(A; beta, q, eta)$],
      text(fill: white, weight: "bold", size: 8.0pt)[$T_"full"$],
      text(fill: white, weight: "bold", size: 8.0pt)[Exit $M$],
      text(fill: white, weight: "bold", size: 8.0pt)[Exit $H_1$],
      text(fill: white, weight: "bold", size: 8.0pt)[Exit $H_2$],
      text(fill: white, weight: "bold", size: 8.0pt)[Synth.],
      text(fill: white, weight: "bold", size: 8.0pt)[Re-audit],
    ),
    [`MR_Box_7_1`], [$8$], [$[0.749, 0.751]$; $10 times$ rates], [*$6$*], [$+0.5850$], [$+0.042$], [$+2.563$], [$29.9$ s], [$10.66$ s],
    [`Macro_10x_Box`], [$128$], [$[0.740, 0.760]$; $10 times$ rates], [*$6$*], [$+0.5569$], [$+0.028$], [$+2.545$], [$745.7$ s], [$160.21$ s],
  ),
  caption: [CEGIS-LP stress test on wide boxes (Case 6). The Re-audit column reports the measured runtime of the standalone auditor `auditor/audit_standalone.py`.],
)

// ============================================================================
// SECTION 6: STOCHASTIC DOOB CONVERSE THEORY AND SURVIVAL UNDER SHOCKS
// ============================================================================
= Stochastic Doob Converse Theory and Survival under Shocks

== Lemma 2, Corollary 2, and Theorem 3 (Stochastic Doob Completeness)

To certify survival probabilities when the economy faces aggregate ruin shocks or persistent recession regimes, we first develop the stopped-supermartingale tool and its converse theorem under compactness.

#thm_box("Lemma", "2", [Stopped supermartingale and Doob optional stopping])[
  Let $(omega_t)_(t >= 0)$ be a Markovian macroeconomic shock process on $(Omega, cal(F), Pr)$ under the integrability condition $sup_(t <= T) E[ |V(K_(t and tau), omega_(t and tau))| ] < oo$ for every finite horizon $T >= 1$. Let $B : [b, oo) times Omega -> R$ be a measurable function bounded on $[b, oo)$ satisfying the one-step Bellman inequality for every staying action on $M = [b, h)$ and every upward exit action into $H = [h, oo)$:
  $ B(K, omega) >= u(c, L) + beta E[B(K', omega') | K, omega, a] #h(12pt) (K in M, thin K' >= b). $
  Consider any policy with a.s. no lower exit ($K_tau >= b$ almost surely at stopping time $tau = inf{t >= 0 : K_t in.not M}$) and such that $E[sum_(j=0)^((t and tau) - 1) beta^j |u_j| ] < oo$. Then the stopped process $Z_(t and tau) := beta^(t and tau) B(K_(t and tau), omega_(t and tau)) + sum_(j=0)^((t and tau) - 1) beta^j u_j$ is an integrable _supermartingale_ with respect to the natural filtration $cal(F)_t$, and for every finite horizon $T >= 1$ the optional stopping bound holds:
  $ E_(x_0, omega_0)[J(pi)] <= B(x_0, omega_0) + E_(x_0, omega_0)[beta^(T and tau)(V(K_(T and tau), omega_(T and tau)) - B(K_(T and tau), omega_(T and tau)))]. $
]

#proof_block(title: "Proof of Lemma 2")[
  Under the extended expected Bellman inequality on $M times [b, oo)$, the a.s. no-lower-exit condition $K_tau >= b$ ensures that $K_((t+1) and tau)$ remains in the domain $[b, oo)$ of $B$. By integrability, the conditional difference satisfies:
  $ E[Z_((t+1) and tau) - Z_(t and tau) | cal(F)_t] = bold(1)_({tau > t}) beta^t {u_t + beta E[B(K_(t+1), omega_(t+1)) | cal(F)_t] - B(K_t, omega_t)} <= 0, $
  so $(Z_(t and tau))$ is an integrable $cal(F)_t$-supermartingale. Applying Doob's Optional Stopping Theorem at the bounded time $T and tau$ gives $E[Z_(T and tau)] <= Z_0 = B(x_0, omega_0)$; substituting future continuation value at $T and tau$ by $V(K_(T and tau), omega_(T and tau))$ (by Bellman optimality) directly yields the expected bound of the statement.
]

#thm_box("Corollary", "2", [Reduction to ruin, survival probability, and expected exit time])[
  Under the hypotheses of Lemma 2:
  1. *(Reduction with absorbing ruin value $U_0$):* If in each period an irreversible transition occurs to an absorbing state of value $U_0$ with probability $p in [0, 1)$, the normalization $tilde(V) = V - (beta p U_0)\/(1 - tilde(beta)_p)$ and $tilde(B) = B - (beta p U_0)\/(1 - tilde(beta)_p)$ cancels the jump term $beta p U_0$ identically, reducing the problem with terminal value $U_0$ to the Bellman equation with effective discount $tilde(beta)_p = beta (1 - p)$ and rewards $u$ completely unchanged. If a policy satisfies $J_(x_0) (pi; tilde(beta)_p) > B(x_0) + tilde(beta)_p^T sup_(x in M) [Psi(x) - B(x)]$ in the absence of default for $T = T^*(p)$ periods, then every optimum survives the transition before $T^*(p)$ with probability at least $Pr(tau_H < oo | K_0 = b, G) >= (1 - p)^(T^*(p))$.
  2. *(Doob gap $epsilon.alt_0$ and finiteness of $E[tau]$ in Markov):* Let $y_"max" = q_+ h + F_(A_+) (h, 1)$ be the maximum capital bound on an upward jump from $M$, and define $m_inf := min_(omega in {G, B}) inf_(K in M) [W_omega (K) - B_omega (K)]$, $d_"stay" := max_(omega') sup_(K in M) [Psi_(omega') (K) - B_(omega') (K)]$, and $d_"exit" := max_(omega') sup_(y in [h, y_"max"]) [Psi_(omega') (y) - B_(omega') (y)]$ (under constant extension $B_(omega') (y) = B_(omega') (h)$ on $[h, y_"max"]$ with $Psi_(omega')$ increasing, $d_"exit" = max_(omega') [Psi_(omega') (y_"max") - B_(omega') (h)]$). If there exists $T_0 >= 1$ such that
     $ epsilon.alt_0 := (m_inf - beta_+^(T_0) d_"stay") / (beta_0^1 d_"exit" - beta_+^(T_0) d_"stay") > 0 #h(10pt) ("with " beta_0^1 = 1 "or" beta_0^1 = beta_+ "if " tau >= 1), $
     then every optimum with a.s. no lower exit satisfies $Pr(tau <= T_0 | K_0 in M, omega_0) >= epsilon.alt_0$ uniformly on $M times {G, B}$, whence $Pr(tau > k T_0) <= (1 - epsilon.alt_0)^k -> 0$, $Pr(tau = oo) = 0$, and $E[tau] <= T_0 \/ epsilon.alt_0 < oo$.
]

#proof_block(title: "Proof of Corollary 2")[
  For part (1), note that conditioned on no prior ruin, capital evolution under an optimal stationary policy is deterministic. After canceling the ruin constant $(beta p U_0)\/(1 - tilde(beta)_p)$, if that conditional path stayed in $M$ for $T^*(p)$ periods it would receive at most $B(x_0) + tilde(beta)_p^(T^*(p)) sup_M (Psi - B) < W(x_0) <= V(x_0; tilde(beta)_p)$, contradicting optimality. Hence every optimal path from $K_0 in M$ must have crossed $h$ or hit ruin before $T^*(p)$; since the non-ruin event over $0 <= t < T^*(p)$ has probability $(1 - p)^(T^*(p))$, we obtain $Pr(tau_H < oo | K_0 = b, G) >= (1 - p)^(T^*(p))$. For part (2), starting from any $(K_0, omega_0) in M times {G, B}$, Lemma 2 at $T = T_0$ bounds $W_(omega_0) (K_0) <= E[J(pi)] <= B_(omega_0) (K_0) + Pr(tau <= T_0) beta_0^1 d_"exit" + (1 - Pr(tau <= T_0)) beta_+^(T_0) d_"stay"$ (where $tau >= 1$ on $K_0 in M$ and $K_tau in [h, y_"max"]$ when $tau <= T_0$, and $K_(T_0) in M$ when $tau > T_0$). Rearranging and bounding $W_(omega_0) (K_0) - B_(omega_0) (K_0) >= m_inf$ uniformly on $M times {G, B}$ yields $Pr(tau <= T_0 | K_0 in M, omega_0) >= epsilon.alt_0 > 0$. Iterating the strong Markov property at multiples $k T_0$ ($k >= 1$), the probability of failing to exit over $k$ consecutive blocks satisfies $Pr(tau > k T_0) <= (1 - epsilon.alt_0)^k -> 0$, guaranteeing $Pr(tau = oo) = 0$ and $E[tau] <= T_0 sum_(k=0)^oo (1 - epsilon.alt_0)^k = T_0 \/ epsilon.alt_0 < oo$.
]

The next theorem elevates Lemma 2 to a general completeness criterion in stochastic optimal control under compactness (stochastic analogue of MR's Theorem 7):

#thm_box("Theorem", "3", [Stochastic completeness: converse for Doob stochastic FPBB])[
  Consider a compact Markov decision process under three structural hypotheses: **(A1)** compact state space $cal(X) = [b, K_"max"] times Omega$ ($Omega$ finite, $beta in (0, 1)$, $y_"max" <= K_"max"$), continuous compact-valued feasible correspondence, and a.s. no lower exit ($K_(t+1) >= b$) from $cal(X)_M = [b, h) times Omega$; **(A2)** continuous return $u$, strictly increasing in consumption and uniformly bounded on the compact feasible set; and **(A3)** continuous value functions for the unconstrained problem $V$ and the problem restricted to the closure $[b, h]$,
  $ V_M^"stay" (K, omega) := sup{E_(K, omega) [sum_(t=0)^oo beta^t u(c_t, L_t)] : K_t in [b, h] thin forall t >= 0}, $
  satisfying the boundary gap $V(h, omega) > V_M^"stay" (h, omega)$ for all $omega in Omega$. The following are equivalent:
  1. *(Uniform Doob escape):* There exists $C < oo$ such that every stationary Markovian optimum $pi^*$ satisfies $sup_(x in cal(X)_M) E_x^(pi^*) [tau_H] <= C$ (equiv., there exist $T_0 >= 1$ and $epsilon.alt_0 > 0$ with $inf_(x in cal(X)_M) Pr_x^(pi^*) (tau_H <= T_0) >= epsilon.alt_0$, implying almost-sure escape $Pr_x^(pi^*) (tau_H < oo) = 1$).
  2. *(Strict value gap):* $delta_0 := inf_(x in cal(X)_M) [V(x) - V_M^"stay" (x)] > 0$.
  3. *(Existence of strict Doob stochastic FPBB):* There exists a bounded triple $(Psi, W, B)$ (and even a continuous `log-PWL` triple with finitely many knots) satisfying the ceiling, witness, and extended staying-barrier inequalities of Lemma 2 together with $inf_(cal(X)_M) (W - B) > 0$ and uniform Doob gap $epsilon.alt_0 > 0$ in Corollary 2.
]

#obs_box("2", [Application to the CES--log environment with unbounded boundary utility])[
  In the CES--log economy, degenerate boundary feasible actions ($c = 0$ or $L = 1$) yield $u = -oo$. However, uniform interiority of optimal actions $(c_t, 1 - L_t)$ guarantees that all optima reside in an interior compact subset where $u$ is continuous and bounded, fulfilling **(A2)** on that compact set, whereas on boundary actions with $u = -oo$ the super-Bellman inequalities hold automatically.
]

#proof_block(title: "Proof of Theorem 3")[
  *(3) $=>$ (1):* Follows immediately from Corollary 2 (part 2), yielding $inf_(cal(X)_M) Pr_x (tau_H <= T_0) >= epsilon.alt_0 > 0$ and $sup_(cal(X)_M) E_x [tau_H] <= T_0 \/ epsilon.alt_0 < oo$. Conversely, under (1), setting $T_0 := ceil(2 C)$ Markov's inequality yields $Pr_x^(pi^*) (tau_H > T_0) <= C \/ T_0 <= 1\/2$, giving $inf_(cal(X)_M) Pr_x^(pi^*) (tau_H <= T_0) >= 1\/2 > 0$. \
  *(1) $=>$ (2):* Suppose for contradiction that $delta_0 = inf_(cal(X)_M) (V - V_M^"stay") = 0$. Since $V$ and $V_M^"stay"$ are continuous on the compact set $[b, h] times Omega$, the closed set $E_0 := {x in [b, h] times Omega : V(x) = V_M^"stay" (x)}$ is non-empty and, given $V(h, omega) > V_M^"stay" (h, omega)$ by hypothesis, satisfies $E_0 subset cal(X)_M$. By the existence theorem for optimal stationary measurable selectors under compactness and continuity (Hernández-Lerma & Lasserre, 1996, Theorem 4.2.3), optimal stationary Markovian policies exist for both the restricted problem $V_M^"stay"$ and the free problem $V$. In particular, let $tilde(pi)$ be an optimal stationary Markovian policy for $V_M^"stay"$ on $[b, h] times Omega$; it keeps $K_t in [b, h]$ for all $t >= 0$ and attains $V_M^"stay" (x) = V(x)$ on all of $E_0$, leaving the closed set $E_0$ invariant (any positive-probability transition from $x in E_0$ to $y$ with $V(y) > V_M^"stay" (y)$ would violate $E[V(X_1) - V_M^"stay" (X_1) | x, tilde(pi)(x)] = 0$ and hence $V(x) = V_M^"stay" (x)$). Gluing $tilde(pi)$ on the invariant closed set $E_0$ with a free optimal stationary Markovian policy outside $E_0$ constructs a global optimal stationary Markovian policy $pi^*$ that at any $x_0 in E_0 subset cal(X)_M$ satisfies $Pr_(x_0)^(pi^*) (tau_H = oo) = 1$, contradicting (1). \
  *(2) $=>$ (3):* Extending $V_M^"stay"$ onto $[b, y_"max"] times Omega$ via truncation $B(K, omega) := V_M^"stay" (min{K, h}, omega)$, we verify the extended inequality of Lemma 2: if the action falls in $K' in [b, h)$, then $u + beta E[B(K', omega')] = u + beta E[V_M^"stay" (K', omega')] <= V_M^"stay" (K, omega) = B(K, omega)$; if it exits to $K' in [h, y_"max"]$, replacing $K'$ by $h$ strictly raises consumption to $c(h) = q K + F_A (K, L) - h > c(K') > 0$ (preserving interior feasibility) while $B(K', omega') = V_M^"stay" (h, omega')$ stays constant, so by monotonicity $u(c(K'), L) + beta E[B(K', omega')] <= u(c(h), L) + beta E[V_M^"stay" (h, omega')] <= V_M^"stay" (K, omega) = B(K, omega)$. Taking $Psi = V$ and $W = V$ (or any continuous `log-PWL` approximation $(B_"pwl", W_"pwl", Psi_"pwl")$ within uniform distance $epsilon.alt < (1 - beta) delta_0 \/ 16$ of $(B, V, V)$, defining $tilde(B) := B_"pwl" + ((1 + beta)\/(1 - beta)) epsilon.alt$, $tilde(Psi) := Psi_"pwl" + ((1 + beta)\/(1 - beta)) epsilon.alt$, and $tilde(W) := W_"pwl" - ((1 + beta)\/(1 - beta)) epsilon.alt$, guaranteeing both inequalities with $inf_(cal(X)_M) (tilde(W) - tilde(B)) >= delta_0 - (4\/(1 - beta)) epsilon.alt > (3\/4) delta_0 > 0$), it suffices to choose $T_0$ large enough that $beta^(T_0) sup(tilde(Psi) - tilde(B)) <= delta_0 \/ 2$ and that the denominator satisfies $beta_0^1 d_"exit" - beta^(T_0) d_"stay" > 0$ (guaranteed since $d_"exit" >= min_(omega) (tilde(Psi)(h, omega) - tilde(B)(h, omega)) > 0$ thanks to the boundary gap $V(h, omega) > V_M^"stay" (h, omega)$ in **(A3)**), ensuring $epsilon.alt_0 > 0$.
]

_Contrast with the stochastic Lyapunov literature:_ In stochastic control and Markov chain theory there exist classical Foster--Lyapunov converse theorems (Kushner, 1967; Meyn & Tweedie, 2009) and stochastic barrier certificates for closed dynamical systems (Prajna et al., 2007); however, those results characterize recurrence or finiteness of hitting times under an *exogenous dynamics or fixed feedback policy*. The specific novelty of Theorem 3 lies in coupling the supermartingale staying barrier directly to *endogenous selection of optimal policies via the value-function gap* $inf_(cal(X)_M)(V - V_M^"stay") > 0$, simultaneously certifying *every* optimal stationary policy $pi^*$ without requiring explicit knowledge of $pi^*$.

== Economic Dichotomy in Stochastic VFI (Table 6)

Before constructing the continuous CEGIS-LP certificates, we solve the exact equilibrium via golden-section continuous stochastic VFI under two uncertainty regimes (Table 6 and Figure 5a), revealing a structural economic dichotomy between irreversible shocks and recoverable shocks:

- *Investment collapse under exogenous irreversible ruin risk:* An increase in $p in [0%, 8.0%]$ directly lowers the effective discount factor $tilde(beta)_p = beta(1 - p)$. Penalizing the present value of the future discourages accumulation: investment falls ($K'(0.10)$ drops from $0.13364$ to $0.12757$), labor effort contracts ($L$ falls from $0.6626$ to $0.6008$), and the poverty trap nearly triples ($S^"ruin" (p)$ rises from $0.001588$ at $p=0\%$ to $0.002013$ at $p=2\%$ and $0.004589$ at $p=8\%$, a $2.89 times$ jump).
- *Precautionary "flight to safety" under recoverable Markovian recession ($p_"rec" = 1\/3$):* When the crisis is a transitory recessionary phase ($A_B = 0.35 < A_G = 0.75$) with positive recovery rate, the critical threshold barely rises ($S_G$ moves from $0.001588$ to $0.001774$, $+11.7\%$ at $p=8\%$, with $K_B^*$ edging down from $0.01086$ to $0.00991$). Crucially, in the prosperous state $G$ optimal policy reverses the previous response: both investment ($K'_G (0.10)$ rises from $0.13364$ to $0.13475$) and labor ($L_G$ rises from $0.6626$ to $0.6759$) increase preemptively to accumulate capital and pull away from the brink before suffering a recession. In Appendix A.4 we document how this effect intensifies the more persistent the recession is ($p_"rec" = 0.50 -> 0.20$). As we show in Case 5, this same precautionary logic magnifies when ruin probability becomes endogenous $p(K) = p bold(1)_(K < 0.28)$.

#figure(
  table(
    columns: (0.7fr, 1.0fr, 0.9fr, 0.85fr, 1.0fr, 1.0fr, 0.9fr, 0.85fr),
    inset: 5.5pt,
    align: center,
    stroke: 0.45pt + luma(160),
    fill: (x, y) => if y == 0 { rgb("#0b2c4d") } else if calc.even(y) { rgb("#f6f9fc") } else { white },
    table.header(
      text(fill: white, weight: "bold", size: 8.3pt)[$p$],
      text(fill: white, weight: "bold", size: 8.3pt)[$S^"ruin"$],
      text(fill: white, weight: "bold", size: 8.3pt)[$K'_"ruin"$],
      text(fill: white, weight: "bold", size: 8.3pt)[$L_"ruin"$],
      text(fill: white, weight: "bold", size: 8.3pt)[$S_G^"Markov"$],
      text(fill: white, weight: "bold", size: 8.3pt)[$K_B^*$],
      text(fill: white, weight: "bold", size: 8.3pt)[$K'_G (0.10)$],
      text(fill: white, weight: "bold", size: 8.3pt)[$L_G$],
    ),
    [$0.0\%$], [$0.001588$], [$0.13364$], [$0.6626$], [$0.001588$], [$0.01086$], [$0.13364$], [$0.6626$],
    [$0.5\%$], [$0.001670$], [$0.13324$], [$0.6579$], [$0.001603$], [$0.01062$], [$0.13373$], [$0.6638$],
    [$1.0\%$], [$0.001769$], [$0.13294$], [$0.6545$], [$0.001608$], [$0.01062$], [$0.13379$], [$0.6645$],
    [$1.5\%$], [$0.001884$], [$0.13254$], [$0.6502$], [$0.001622$], [$0.01062$], [$0.13386$], [$0.6654$],
    [$2.0\%$], [$0.002013$], [$0.13219$], [$0.6464$], [$0.001636$], [$0.01062$], [$0.13392$], [$0.6660$],
    [$5.0\%$], [$0.003053$], [$0.12990$], [$0.6225$], [$0.001703$], [$0.01038$], [$0.13435$], [$0.6710$],
    [$8.0\%$], [$0.004589$], [$0.12757$], [$0.6008$], [$0.001774$], [$0.00991$], [$0.13475$], [$0.6759$],
  ),
  caption: [Dichotomy in continuous stochastic VFI: collapse under absorbing exogenous ruin vs. "flight to safety" under recoverable Markovian recession ($p_"rec" = 1\/3$).],
)

== Stochastic Certification: Cases 2, 3, and 5

=== Case 2: Continuous Exogenous Ruin Bands over $p in [0%, 2.0%]$

#thm_box("Proposition", "7", [Continuous certificate across $60$ ruin-risk bands $p in [0%, 2.0%]$ (Case 2)])[
  Consider the continuous contiguous partition into $60$ sub-bands of the effective discount factor $tilde(beta)_p = beta (1 - p) in [0.950502, 0.9701]$, covering without gaps all $(beta, p) in [0.9699, 0.9701] times [0, 0.02]$. On each of the $60$ bands $j = 0, dots, 59$, the CEGIS-LP engine certifies a triple $(Psi_j, W_j, B_("cegis", j))$ with $d_"ub,raw" <= 0$ without additive shifts, 3D interval audit $d_"ub,iv" <= -0.000100$, monotonicity on $M$ ($min W'_j >= m_G$), derivative bounds $< b$ and $< h$, and positive adverse-exit margins on $M$, $H_1$, and $H_2 = [0.80, oo)$. By Corollary 2 (part 1):
  1. In the top band ($p approx 0\%$, $tilde(beta)_p in [0.969732, 0.9701]$): the margin over $B_1$ is $+7.575$ with adverse exits $M \/ H_1 \/ H_2 = +0.781$ / $+0.225$ / $+2.730$, horizon $T^*_(B_1) = 22$, and compressed horizon $T^*_"CEGIS" = 6$.
  2. Across the entire extreme risk rectangle $p = 2.0\%$ ($tilde(beta)_p in [0.950502, 0.950698]$, covered by bands $j = 0, dots, 5$), positive margin over $B_1$ is certified ($>= +0.0579$ at corner $j = 0$, with $T^*_(B_1) (2.0\%) = 93$, survival $(0.98)^93 >= 15.27\%$, exact $0.152765$) and uniform compressed horizon *$T^*_"CEGIS" in {5, 6}$* across all $60$ bands ($T^*_"CEGIS" (2.0\%) = 5$ at the lower corner, raising guaranteed Doob survival to *$(0.98)^5 >= 90.39\%$*, exact $0.903921$, strictly rounded down; Figure 5b).
]

_Invariance with respect to $V_"ruin"$:_ Since in Case 2 exogenous ruin risk $p$ is independent of $(K', L)$, the value function under any finite terminal value $V_"ruin"$ satisfies $V(K; V_"ruin") = V(K; 0) + (beta p V_"ruin")\/(1 - tilde(beta)_p)$, so the optimal policy $(K'_t, L_t)$, threshold $S^"ruin" (p)$, and survival bounds $(1-p)^(T^*)$ are all exactly invariant to $V_"ruin"$, even when $V(K) < 0 = V_"ruin"$. At corner $j = 0$ ($p = 2.0\%$), $T^*_"CEGIS" (2.0\%) = 5$ results from the narrower sub-band width of $tilde(beta)_p$ and stronger contraction $(0.9505)^T$.

#figure(
  image("figures/en/fig3_stochastic.svg", width: 92%),
  caption: [(a) Stochastic VFI dichotomy: investment collapse under exogenous ruin vs. "flight to safety" under Markovian recession ($p_"rec" = 1\/3$) and endogenous ruin $p(K) = p bold(1)_(K < 0.28)$ (Case 5). (b) Certified survival probability $(1-p)^(T^*(p))$ across the $60$ continuous bands of $tilde(beta)_p$.],
)

=== Case 3: Coupled Markov System $(G, B)$, $(B_(G, theta), B_(B, theta))$ Compression, and $1 thin 054$ Leaves on $H_(1,B)$

#thm_box("Proposition", "8", [Almost-sure survival and expected-time compression in Markov $(G, B)$ (Case 3)])[
  For the two-state coupled system $(G, B)$ with adverse transition $p in {0\%, 0.5\%, 1.0\%, 1.5\%, 2.0\%, 5.0\%, 8.0\%, 12.0\%}$ and recovery $p_"rec" = 1\/3$ on $tilde(cal(P))$, the coupled CEGIS-LP engine certifies across all $64$ outer bands of $(beta, p)$ and all $32$ orthogonal 4D subboxes of $(A_G, A_B, q, eta)$ ($4_(A_G) times 2_(A_B) times 2_q times 2_eta$, each leaf audited via 3D B&B in $(K, K', L)$, deploying in total *$1 thin 054$ continuous leaves* $(b, s)$ exported and independently re-audited):
  1. Positive affine staying margins ($"marg"_G >= 4.45$, $"marg"_B >= 0.84$, $T^*_G <= 34$, $T^*_B <= 88$), derivatives $< b$ and $< h$ in both states, positive adverse exits on $M$ ($G >= +1.07$, $B >= +0.002$), $H_(1,G) >= +0.47$, $H_2 >= +3.02$, and positive adverse exit across all $1 thin 054$ continuous leaves of $H_(1,B)$ ($m_(H_1,B,"32bx") >= +0.00015 > 0$).
  2. *Coupled CEGIS-LP compression of $(B_(G, theta), B_(B, theta))$ and comparison against $E_"VFI" [tau]$:* While the analytical affine barrier yielded conservative Doob bounds of thousands of periods ($E[tau] <= 1 thin 480.3$ at $p=0\%$ and $13 thin 322.8$ at $p=12\%$), joint synthesis of a coupled pair $(B_(G, theta), B_(B, theta))$ cuts per-state transition horizons to $(T^*_G, T^*_B) = (5, 5)$ (and $(6, 6)$ at $p = 12\%$), multiplies the Doob gap by over an order of magnitude (*$epsilon.alt_0^"comp" in [0.3869, 0.4088]$* with $T_0^"opt" in {14, 15}$), and collapses the guaranteed upper bound on expected escape time down to *$E[tau] <= 35.2"–"38.8$ periods* ($42 times$ to $343 times$ compression; Theorem 3 and Corollary 2). At the center point $theta_0$, the true VFI grid optimum exhibits $max_(M times {G, B}) E_"VFI" [tau] in [5.81, 5.92]$ periods (attained from recession state $B$ with $p_"rec" = 1\/3$; Table 7 and Figure 6).
]

#cert_box(title: "Parameter Box, Coupled Inequalities, 64 Outer Bands, and Geometry of the 1,054 Leaves")[
  The extended parameter box is $tilde(cal(P)) = [0.749, 0.751]_(A_G) times [0.349, 0.351]_(A_B) times [0.9199, 0.9201]_q times [0.9699, 0.9701]_beta times [0.6999, 0.7001]_eta$. The *64 outer bands* correspond to $8$ contiguous sub-bands of $[beta_-, beta_+]$ for each of the $8$ values of $p$. In each band, the pair $(B_(G,theta), B_(B,theta))$ satisfies the coupled system on $M times [b, y_"max"]$ (with constant extension $B_(omega, theta) (K') = B_(omega, theta) (h)$ for $K' >= h$):
  $ B_(G,theta)(K) >= u(c_G, L) + beta [(1 - p) B_(G,theta)(K') + p B_(B,theta)(K')], \
    B_(B,theta)(K) >= u(c_B, L) + beta [p_"rec" B_(G,theta)(K') + (1 - p_"rec") B_(B,theta)(K')], $
  coupled analogously to $(Psi_G, Psi_B)$ and $(W_G, W_B)$ for computing $epsilon.alt_0^"comp"$ in Corollary 2. The need to partition $H_(1,B)$ into *$1 thin 054$ continuous leaves* (between $128$ and $147$ leaves per value of $p$) stems from a precise economic and geometric reason: in a severe recession ($A_B = 0.35$), the marginal product of capital barely sustains consumption, leaving an exceedingly tight minimum adverse-exit margin ($+0.00015$) near the boundary where the recessionary planner would wish to decumulate below $h = 0.28$.
]

#figure(
  table(
    columns: (0.50fr, 0.80fr, 0.68fr, 0.85fr, 0.72fr, 0.76fr, 0.78fr, 0.78fr, 0.85fr),
    inset: 4.2pt,
    align: center,
    stroke: 0.45pt + luma(160),
    fill: (x, y) => if y == 0 { rgb("#0b2c4d") } else if calc.even(y) { rgb("#f6f9fc") } else { white },
    table.header(
      text(fill: white, weight: "bold", size: 7.8pt)[$p$],
      text(fill: white, weight: "bold", size: 7.8pt)[$(T_G, T_B)_"aff"$],
      text(fill: white, weight: "bold", size: 7.8pt)[$epsilon.alt_(0,"aff")$],
      text(fill: white, weight: "bold", size: 7.8pt)[$E[tau]_"aff"$],
      text(fill: white, weight: "bold", size: 7.8pt)[$(T_G^*, T_B^*)$],
      text(fill: white, weight: "bold", size: 7.8pt)[$epsilon.alt_0^"comp"$],
      text(fill: white, weight: "bold", size: 7.8pt)[$E[tau]_"comp"$],
      text(fill: white, weight: "bold", size: 7.8pt)[$E_"VFI" [tau]$],
      text(fill: white, weight: "bold", size: 7.8pt)[$H_(1,B,"32bx")$],
    ),
    [$0.0\%$], [$21, 45$], [$0.0331$], [$1 thin 480.3$], [$5, 5$], [$0.3988$], [*$35.2$*], [$5.92$], [$+0.00017$],
    [$0.5\%$], [$22, 46$], [$0.0319$], [$1 thin 565.0$], [$5, 5$], [$0.3965$], [*$35.4$*], [$5.90$], [$+0.00019$],
    [$1.0\%$], [$22, 47$], [$0.0306$], [$1 thin 665.0$], [$5, 5$], [$0.3952$], [*$35.5$*], [$5.89$], [$+0.00015$],
    [$1.5\%$], [$22, 48$], [$0.0291$], [$1 thin 784.9$], [$5, 5$], [$0.3917$], [*$35.8$*], [$5.88$], [$+0.00045$],
    [$2.0\%$], [$23, 49$], [$0.0276$], [$1 thin 920.7$], [$5, 5$], [$0.3917$], [*$35.8$*], [$5.86$], [$+0.00196$],
    [$5.0\%$], [$26, 57$], [$0.0213$], [$2 thin 860.9$], [$5, 5$], [$0.4088$], [*$36.7$*], [$5.81$], [$+0.00394$],
    [$8.0\%$], [$29, 67$], [$0.0151$], [$4 thin 688.6$], [$5, 5$], [$0.3989$], [*$37.7$*], [$5.86$], [$+0.00903$],
    [$12.0\%$], [$34, 88$], [$0.0069$], [$13 thin 322.8$], [$6, 6$], [$0.3869$], [*$38.8$*], [$5.87$], [$+0.00023$],
  ),
  caption: [Case 3 stochastic compression: analytical affine barrier vs. coupled CEGIS-LP barriers $(B_(G, theta), B_(B, theta))$ ($T_0^"opt" in {14, 15}$) and grid optimum $max_(M times {G, B}) E_"VFI" [tau]$ (attained from recession state $B$), cutting $E[tau]$ from $13 thin 322.8$ down to $38.8$ periods at $p = 12\%$ (upper bounds $E[tau]_"comp"$ strictly rounded toward $+oo$).],
)

#v(0.2em)
#figure(
  image("figures/en/fig_markov.svg", width: 92%),
  caption: [Coupled Markov $(G, B)$ Case 3. (a) $42 times$ to $343 times$ compression of the upper bound on $E[tau]$ vs. the VFI optimum on a log scale. (b) Coupled barriers $(B_(G,theta), B_(B,theta))$ against $(W_G, W_B)$ at $p = 12\%$ (inset: distribution of the $1 thin 054$ continuous leaves on $H_(1,B)$).],
)

=== Case 5: State-Dependent Endogenous Ruin $p(K) = p bold(1)_(K < 0.28)$

Unlike Case 2 (where exogenous default risk $p$ cancels additively via effective discount $tilde(beta)_p$), we model here an economy in which crossing the safe scale $H = [0.28, oo)$ *eliminates existential risk*: the annual ruin hazard with continuation value $V_"ruin" = -60 < V(K)$ acts solely on the vulnerable current state $K_t < 0.28$, obeying the explicit Bellman equation:
$ V(K) = max_((K', L)) { u(c, L) + beta [(1 - p(K)) V(K') + p(K) V_"ruin"] }, #h(12pt) p(K) = p bold(1)_(K < 0.28), #h(8pt) V_"ruin" = -60. $
An endogenous survival premium $V(K) - V_"ruin" >= 16.4 > 0$ then emerges, breaking $V_"ruin"$ neutrality and inducing a strong *"endogenous flight to safety"*: in the reference continuous VFI (Table 8 and Figure 7), turning on endogenous risk ($p = 1\%$) makes optimal investment jump from $K'(0.10) = 0.13364$ to $0.13719$ ($+2.66\%$) and labor rise from $0.6626$ to $0.7079$, shortening the optimal escape time to $H$ from *$4$ to $3$ periods*.

#thm_box("Proposition", "9", [CEGIS-LP certification under endogenous ruin $p(K) = p bold(1)_(K < 0.28)$ ($V_"ruin" = -60$, Case 5)])[
  For all $p in {1\%, 2\%, 5\%, 8\%}$ over the full parameter box $cal(P)$, the CEGIS-LP engine certifies without additive shifts the global ceiling $Psi$ ($d_"ub,iv"^Psi <= -0.000100$), split witnesses $(W_M, W_H)$ below and above $h = 0.28$, staying barrier $B_theta$ ($d_"ub,iv"^B <= -0.000200$), derivatives $< b$ and $< h$, and positive adverse-exit margins on $M$, $H_1$, and $H_2$:
  1. Across all four regimes the uniform compressed horizon *$T^* = 5$* periods is certified, yielding guaranteed survival bounds $(1 - p)^5$ (strictly rounded down): $>= 95.09\%$ ($p=1\%$, exact $0.950990$), $>= 90.39\%$ ($p=2\%$, exact $0.903921$), $>= 77.37\%$ ($p=5\%$, exact $0.773781$), and $>= 65.90\%$ ($p=8\%$, exact $0.659082$).
  2. All adverse-exit margins against the witness remain strictly positive up to $p = 8\%$ ($M >= +0.4021$, $H_1 >= +0.3046$, $H_2 >= +2.8521$).
]

#cert_box(title: [Coupling at $h = 0.28$ and Invariance of the $(1 - p)^(T^*)$ Bound (Case 5)])[
  To handle the discontinuity of $p(K)$ at $h = 0.28$, the witness is decoupled into two continuous branches joined at the safe boundary: on $K < 0.28$, $W_M (K)$ incorporates the damped discount $(1 - p) V(K') + p V_"ruin"$, whereas on $K >= 0.28$ ($H_1 union H_2$), $W_H (K)$ evaluates the ruin-free economy ($p = 0$) and $Psi$ satisfies both Bellman branches with backup at the left limit $h^-$ (and risk-free at $h^+$). Likewise, the $(1 - p)^(T^*)$ bound holds identically under both current-state exposure $p(K_t)$ and successor-state exposure $p(K_(t+1))$: every trajectory staying in $M$ for at most $T^*$ periods before reaching $H$ accumulates at most $T^*$ successive exposures under $p(K_t)$ (and at most $T^* - 1$ under $p(K_(t+1))$, since the entry jump into $H$ faces zero risk), with conditional non-ruin probability $1 - p$ at each step ($K_t < 0.28$ for $0 <= t < tau_H <= T^*$), so $(1 - p)^(T^*)$ constitutes a valid lower bound in both regimes.
]

#v(0.2em)
#figure(
  table(
    columns: (0.60fr, 0.85fr, 0.85fr, 0.78fr, 0.62fr, 0.58fr, 0.88fr, 0.82fr, 0.78fr, 0.78fr),
    inset: 4.2pt,
    align: center,
    stroke: 0.45pt + luma(160),
    fill: (x, y) => if y == 0 { rgb("#0b2c4d") } else if calc.even(y) { rgb("#f6f9fc") } else { white },
    table.header(
      text(fill: white, weight: "bold", size: 7.9pt)[$p$],
      text(fill: white, weight: "bold", size: 7.9pt)[$S_"endo"$ (VFI)],
      text(fill: white, weight: "bold", size: 7.9pt)[$K'(0.10)$],
      text(fill: white, weight: "bold", size: 7.9pt)[$L(0.10)$],
      text(fill: white, weight: "bold", size: 7.9pt)[$tau_"VFI"$],
      text(fill: white, weight: "bold", size: 7.9pt)[$T^*$],
      text(fill: white, weight: "bold", size: 7.9pt)[$Pr("surv")$],
      text(fill: white, weight: "bold", size: 7.9pt)[Exit $M$],
      text(fill: white, weight: "bold", size: 7.9pt)[Exit $H_1$],
      text(fill: white, weight: "bold", size: 7.9pt)[Exit $H_2$],
    ),
    [$0.0\%$], [$0.001588$], [$0.13364$], [$0.6626$], [$4$], [---], [$100.0\%$], [---], [---], [---],
    [$1.0\%$], [$0.001766$], [$0.13719$], [$0.7079$], [$3$], [$5$], [$>= 95.09\%$], [$+0.8004$], [$+0.305$], [$+2.852$],
    [$2.0\%$], [$0.002003$], [$0.13706$], [$0.7061$], [$3$], [$5$], [$>= 90.39\%$], [$+0.7518$], [$+0.305$], [$+2.852$],
    [$5.0\%$], [$0.002996$], [$0.13670$], [$0.7011$], [$3$], [$5$], [$>= 77.37\%$], [$+0.5752$], [$+0.305$], [$+2.852$],
    [$8.0\%$], [$0.004434$], [$0.13634$], [$0.6965$], [$3$], [$5$], [$>= 65.90\%$], [$+0.4021$], [$+0.305$], [$+2.852$],
  ),
  caption: [Endogenous ruin $p(K) = p bold(1)_(K < 0.28)$ with $V_"ruin" = -60$ (Case 5): VFI exhibits endogenous flight to $H$ ($tau_"VFI": 4 -> 3$) and CEGIS-LP certifies $T^* = 5$ across the entire box $cal(P)$.],
)

#v(0.2em)
#figure(
  image("figures/en/fig_endo_policy.svg", width: 100%),
  caption: [Endogenous flight-to-safety mechanism under $p(K) = p bold(1)_(K < 0.28)$ (Case 5). (a) Upward shift of the policy function $K'(K)$ between $p = 0\%$ and $p = 1\%$. (b) Optimal discrete trajectory from $K_0 = 0.10$ to $h = 0.28$, cutting escape from $4$ to $3$ periods.],
)

// ============================================================================
// SECTION 7: FORMAL VERIFICATION IN LEAN 4, REPRODUCIBILITY, AND LIMITATIONS
// ============================================================================
= Formal Verification in Lean 4, Reproducibility, and Limitations

== Mechanized Formalization in Lean 4 and Independent Audit

The integration of closed-form affine barriers, exact asymptotic analysis, stochastic converse theory, and deterministic CEGIS-LP synthesis audited without `libm` is completed with two independent layers of formal and computational assurance:

1. *Mechanized formalization in Lean 4 (`13` modules, zero `sorry`):* The repository includes a complete formalization in **Lean 4 (`v4.36.0` + Mathlib4, `lean/` folder)** with zero `sorry` and no additional axioms beyond the three standard kernel foundations (`[propext, Classical.choice, Quot.sound]`). This layer formally verifies the entire mathematical architecture of the paper: `libm`-free logarithmic arithmetic (`Lemma11`, MR 2026 Lemma 11), the global analytical ceiling on all of $(0, oo)$ via $131$ rational segments (`Lemma12` + `Lemma12Cert`, MR 2026 Lemma 12), Lemma 1 and Theorem 1 (`Theorem1`), Propositions 1 and 2 including Table 2 (`Proposition1`, `Proposition2` + `Proposition2Cert`), Theorem 2, Corollary 1, and the second-order asymptotic law —Part 1 and upper bound of Part 2— (`Theorem2` + `Theorem2SecondOrder`), Lemma 2, Corollary 2, and Theorem 3 (`Stochastic`), CEGIS-PWL soundness and kernel certification of the compact $22$-knot Case 1A barrier $B_theta$ (`CEGIS` + `CEGISCert`), and the structural theory of Propositions 3--9 (`Section5Theory`).

2. *Decoupled terminal audit and zero-trust public layer:* Strict separation between the private synthesizer (*Proposer*, kept outside the public repository within AegisEcon) and the public verifier (*Verifier*) guarantees that the validity of Tables 1--8 is completely independent of the synthesis algorithm. Any reader or referee can fully verify the frozen archive `certificates/cegis_certificates.json.xz` ($5.75$ MB, storing the complete continuous certificates for Cases 1--6) by running the standalone auditor `auditor/audit_standalone.py` (zero external dependencies, Python standard library only, with `libm`-free Rust core or `--pure-python` $50$-digit `Decimal` mode), running the adversarial mutation suite `tests/test_audit_mutations.py`, or executing `python verify_all.py`.

== Methodological Limitations and Scope Boundary

A rigorous analysis of the developed framework must make explicit *four* structural limitations relevant for future extensions:
1. *Curse of dimensionality in the Branch-and-Bound verifier:* Although 3D B&B auditing over $(K, K', L)$ certifies the continuous action space with high efficiency in one continuous state dimension ($K in R_(>0)$ and finite discrete state $omega in {G, B}$), directly extending first-passage interval partitioning to models with $d >= 2$ continuous state variables (for instance, physical and human capital, public debt, or R&D stocks) faces exponential leaf growth in $(K_1, dots, K_d, K'_1, dots, K'_d, L)$. Synthesizing structure-separable barriers or polynomial SOS relaxations constitutes a natural open line for $d >= 2$ (addressed in Papers 3 and 4 of this series via exact two-stage decomposition).
2. *Partition cost in wide parameter boxes and boundary regions:* As illustrated by Case 6 (Table 5), simultaneously widening parameter bands by a factor of $10 times$ raises the required subboxes from $8$ (`MR_Box_7_1`, $29.9$ s synthesis) to $128$ (`Macro_10x_Box`, $745.7$ s), while sensitivity in recession state $B$ on $H_(1,B)$ requires $1 thin 054$ continuous leaves in Case 3 ($2 thin 013$ s independent re-verification). Moreover, in Markov the one-step stationary bound $E[tau] <= 35.2"–"38.8$ retains an $approx 6 times$ factor relative to the true grid optimum ($E_"VFI" [tau] approx 5.81"–"5.92$), amenable to further compression via non-stationary stochastic barriers.
3. *Dependence of analytical closures on harmonic CES ($rho = -1$):* While the CEGIS-LP computational architecture is agnostic to the functional form of $F_A (K, L)$ (requiring only monotonicity and interval derivative bounds), several closed-form analytical results —especially the explicit Wronskian expression $Q_X (K)$ in Proposition 2, the rational form of $kappa_A$, and the explicit constants in Proposition 1— exploit the closed algebra of CES technology with $rho = -1$ ($sigma = 1\/2$). Theorem 2 and Corollary 1 remain valid for arbitrary $d = -rho > 0$, whereas extending the adverse exits of Section 3 to $rho != -1$ requires adapting the Wronskian parameterization.
4. *Explicit Trusted Computing Base (TCB) boundary outside Lean 4:* The only elements remaining outside direct Lean 4 kernel checking are two well-delimited pieces: (i) the sharp lower bound of Part 2 in Observation 1 (explicitly maintained as a numerically supported heuristic up to $A = 10^8$), and (ii) re-auditing the massive numerical tables of `cegis_certificates.json.xz`, whose residual TCB reduces to the minimalist script `auditor/audit_standalone.py` and `libm`-free interval arithmetic.

To preserve the formal unity of the manuscript around optimal planning with endogenous labor, asymptotic power laws, and stochastic Doob certificates, extensions toward institutional traps, firm scale, and *Red Queen* dynamics are developed in Paper 2 (`aegisecon-paper2-institutional`; Segura, 2026b), while the extension to two-dimensional open economies with sovereign debt, capital flight, and multi-regime sovereign risk is developed in Papers 3 and 4 of this series (`aegisecon-paper3-open2d`, `aegisecon-paper4-sovereign`; Segura, 2026c, 2026d).

// ============================================================================
// SECTION 8: CONCLUSIONS
// ============================================================================
= Conclusions

Beyond its canonical application to MR's MVS model, combining pure asymptotic analysis, stochastic Doob converse theory, and deterministic CEGIS-LP adaptive synthesis audited without `libm` establishes a general, reproducible framework for certifying first-passage barriers in non-convex dynamic programming. We summarize five central conclusions:

1. *Deterministic sharpening and near-complete closure of the Skiba corridor:* The one-step affine barrier $B_1$ (*Theorem 1*) cuts the analytical bound exactly in half ($tau_H <= 23$), Proposition 1 fixes $c < 0.25$ and certifies $tau_(.1) <= 9$ on $M_0$, the Wronskian closes adverse exits (*Proposition 2*), CEGIS-LP compresses the horizon on $M$ down to $T_"full" = 5$ explaining the gap against the grid via non-stationary chains ($T_"ns" (theta_0) = 4 = tau_H^"VFI"$, *Proposition 3*), and the $5$-stage cascade from $b_"ext" = 0.0030$ (*Proposition 4*) closes $99.5\%$ of the gap to $S_A$ with $T_"total" <= 52$.
2. *Pure asymptotic resolution and second-order law ($A -> oo$):* *Theorem 2* and *Corollary 1* prove the limiting equivalence $A^2 S_A^"fix" (1) -> A^2 S_A -> 0.000800$ for all $beta theta > 1$, prove analytically without VFI that $S_A^"fix" (1) < S_A$ for all large $A$ via $T_M (A) = O(log log A)$, and *Observation 1* quantitatively explains the $+3.9\%$ persistence at $A = 10^8$ and the steady-state limit $L_"ss" = 7\/9$.
3. *Doob completeness and Markov compression:* *Theorem 3* couples supermartingale staying barriers directly to endogenous selection of optimal policies under **(A1)--(A3)**, and the coupled pairs $(B_(G,theta), B_(B,theta))$ (*Proposition 8*) compress the expected Markov bound up to $p = 12\%$ by over two orders of magnitude ($E[tau] <= 35.2"–"38.8$, vs. $E_"VFI" [tau] approx 5.81"–"5.92$).
4. *Economic dichotomy under uncertainty and endogenous ruin:* Against investment collapse under exogenous ruin invariant to $V_"ruin"$ (*Proposition 7*), both recoverable Markovian recession and endogenous ruin $p(K) = p bold(1)_(K < 0.28)$ (*Proposition 9*) trigger a *precautionary flight to safety* that shortens optimal VFI escape from $4$ to $3$ steps and maintains Doob-guaranteed survival $>= 90.39\%$ at $p = 2\%$.
5. *Transferability, scalability, and formal verification:* By dispensing with neural networks in favor of deterministic sparse linear programming with continuous interval auditing, the framework transfers without ad hoc tuning to the hybrid CES--AK regime (*Proposition 5*), scales to $10 times$ wide parameter boxes (`Macro_10x_Box`, $128$ subboxes, $T_"full" = 6$, *Proposition 6*), and is backed by a complete Lean 4 formalization (`13` modules, `0` `sorry`) and reproducible independent audit.

// ============================================================================
// TECHNICAL APPENDIX A
// ============================================================================
#pagebreak()
#counter(heading).update(0)
#set heading(numbering: "A.1.")
#counter(figure.where(kind: table)).update(0)
#show figure.where(kind: table): set figure(numbering: n => "A." + str(n))
= Technical Appendix

== Notational Disambiguation

#figure(
  table(
    columns: (1.1fr, 1.8fr, 2.2fr),
    inset: 5.5pt,
    align: left,
    stroke: 0.45pt + luma(160),
    fill: (x, y) => if y == 0 { rgb("#0b2c4d") } else if calc.even(y) { rgb("#f6f9fc") } else { white },
    table.header(
      text(fill: white, weight: "bold", size: 8.6pt)[Symbol],
      text(fill: white, weight: "bold", size: 8.6pt)[Meaning in This Paper],
      text(fill: white, weight: "bold", size: 8.6pt)[Notes / Calibrated Range],
    ),
    [$b, h$], [Endpoints of region $M = [b, h)$], [$b = 0.10$, $h = 0.28$; $M_0 = [0.05, 0.10)$; $H_1 = [0.28, 0.80)$],
    [$B_0, B_1, B_theta$], [Staying barriers on $M$], [2-step ($-38.14$), affine ($[-43.36, -43.05]$), LP $57$ ($22$ comp.)],
    [$Psi, W$], [Ceiling (super-barrier) and feasible witness], [Continuous `log-PWL` functions certified on all of $(0, oo)$],
    [$cal(S)(K)$], [Majorizing virtual resource (Prop. 2)], [$q_+ K + F_(A_+) (K, l_0) + (1 - l_0) t(K)$ (distinct from $S_A$)],
    [$cal(P), tilde(cal(P))$], [Compact parameter boxes], [$A_G in [0.749, 0.751]$, $A_B in [0.349, 0.351]$, $q, beta, eta$ within $plus.minus 10^(-4)$],
    [$S_A, S_A^"fix" (overline(L))$], [Endogenous and fixed Skiba thresholds], [Pure proof $S_A^"fix" (1) < S_A$; 2nd order $Delta_k$ ($beta theta > 1$)],
    [$Delta W_A^(pi^+), Delta W_A^+$], [Variational differentials at $S_A$], [Scale $beta^(T_M) g_(T_M) >> A^(-1)$ ($T_M = O(log log A)$)],
    [$p, p_"rec", p(K)$], [Ruin, Markov, and endogenous risk], [Ruin: $[0, 2\%]$; Markov: $p <= 12\%$; Endog.: $p bold(1)_(K<0.28)$],
    [$epsilon.alt_0, E[tau]_"comp"$], [Doob gap and Markov bound], [$epsilon.alt_0^"comp" >= 0.3869$; $E[tau] <= 35.2"–"38.8$ on $(B_(G,theta), B_(B,theta))$],
  ),
  caption: [Notational disambiguation used in the manuscript.],
)

== Explicit Formulas for $E^+$ and Wronskian Criterion (Prop. 2)

We make explicit the adverse-exit formulas used in Proposition 2. Given CES production $F_A (K, l_0) = A (2 K l_0 \/ (K + l_0))^(3\/2)$ at fixed labor level $l_0$, we define the marginal value of labor $t(K) = partial F_(A_+) \/ partial L (K, l_0)$, its first derivative in $K$, $t'(K) = t(K) dot 5 l_0 \/ (2 K (K + l_0))$, the majorizing virtual resource $cal(S)(K) = q_+ K + F_(A_+) (K, l_0) + (1 - l_0) t(K)$, surplus consumption $c_"sup" (K) = cal(S)(K) - a$, witness consumption $c_X (K) = q_- K + F_(A_-) (K, l_X) - s_X$, and constrained optimal leisure demand $omega^*(K, eta) = min{1, (1 - eta) c_"sup" (K) \/ t(K)}$. The interval verifier evaluates both the exact interior identity when $omega^* < 1$ across the subinterval and the full envelope term $-eta thin t'(K) omega^* \/ c_"opt"$ when $omega^*$ can reach $1$, certifying that the exact quotient Wronskian $R_X (K) = (cal(S)(K) - a)\/c_X (K)$, given by
$ Q_X (K) = cal(S)'(K) c_X (K) - c'_X (K) (cal(S)(K) - a), #h(12pt) Q'_X (K) = cal(S)''(K) c_X (K) - c''_X (K) (cal(S)(K) - a), $
maintains $Q_X (K) < 0$, $Delta'_X (K) > 0$, and $Delta''_X (K) < 0$ everywhere on $[0.10, 0.28]$ and $[0.28, 0.80]$.

== Zero-Trust Reproducible Protocol, `libm`-Free Logarithm, and Standalone Auditor

The public repository (`https://github.com/lordtiva/aegisecon-paper1-mvs`) exposes exclusively the *zero-trust* audit layer required to independently verify all $6$ cases, tables, and frozen certificates in `certificates/cegis_certificates.json.xz`:
1. *Strict separation between private synthesis and public verification:* Proprietary CEGIS-LP synthesis and VFI solvers remain private outside the public repository; all certified evidence is frozen in the compressed archive `certificates/cegis_certificates.json.xz` with a verifiable SHA-256 digest.
2. *`libm`-free interval arithmetic:* To eliminate any dependence on the operating system's `libm` implementation (`f64::ln` or `Decimal.ln`), both the Rust core (`rust_verifier/src/lib.rs`, verified free of `libm` symbols via `python rust_verifier/build.py --check-only`) and the $50$-digit `Decimal` module in `auditor/audit_standalone.py` compute rigorous enclosures of $log x$ by reducing arguments to $[1, 2)$ via powers of $2$ and nested square roots plus a truncated series of $2 "atanh"((m-1)\/(m+1))$ with an explicit geometric remainder bound (maximum certified width $<= 10^(-47)$ in `Decimal` and $<= 2$ ULPs in IEEE-754 with coupled signs on $beta$).
3. *Zero-dependency minimalist auditor (`auditor/audit_standalone.py`):* The pure auditor imports only Python standard-library modules (`non_std == []`), reads `certificates/cegis_certificates.json.xz`, and supports both the compiled Rust core and $100\%$ pure Python mode (`--pure-python`). The full pipeline runs with `python verify_all.py` (including `cargo test`, `pytest -v tests/test_audit_mutations.py`, Lean 4 compilation, and axiom verification).

== Sensitivity to Recovery Probability $p_"rec"$ (Table A.2)

Table A.2 presents the sensitivity of continuous Markovian VFI at $p = 8.0\%$ as annual recovery probability $p_"rec"$ varies between $0.20$ and $0.50$: the lower $p_"rec"$ is (more persistent recessions), the stronger the precautionary "flight to safety" incentive ($K'_G (0.10)$ rises from $0.13447$ to $0.13511$ and $L_G$ rises from $0.6726$ to $0.6803$).

#figure(
  table(
    columns: (1.0fr, 1.1fr, 1.1fr, 1.1fr, 1.2fr, 1.0fr),
    inset: 5.5pt,
    align: center,
    stroke: 0.45pt + luma(160),
    fill: (x, y) => if y == 0 { rgb("#0b2c4d") } else if calc.even(y) { rgb("#f6f9fc") } else { white },
    table.header(
      text(fill: white, weight: "bold", size: 8.6pt)[$p_"rec"$ ($p=8\%$)],
      text(fill: white, weight: "bold", size: 8.6pt)[$S_G$],
      text(fill: white, weight: "bold", size: 8.6pt)[$S_("B,kink")$],
      text(fill: white, weight: "bold", size: 8.6pt)[$K_B^*$],
      text(fill: white, weight: "bold", size: 8.6pt)[$K'_G (0.10)$],
      text(fill: white, weight: "bold", size: 8.6pt)[$L_G$],
    ),
    [$0.2000$], [$0.001836$], [$0.00192$], [$0.00969$], [$0.13511$], [$0.6803$],
    [$0.3333$], [$0.001774$], [$0.00187$], [$0.00991$], [$0.13475$], [$0.6759$],
    [$0.5000$], [$0.001735$], [$0.00182$], [$0.01038$], [$0.13447$], [$0.6726$],
  ),
  caption: [Sensitivity with respect to $p_"rec"$ evaluated at $p = 8.0\%$.],
)

== Proof Sketch of the Second-Order Law (Observation 1)

We detail here the three-piece architecture proved and mechanized without `sorry` in `lean/MVS/Theorem2SecondOrder.lean` for all CES parameters with $beta theta > 1$ (without requiring $beta lambda_K >= 1$). Let $k_* := (delta\/c_K)^(1\/r)$ be the physical replacement threshold where normalized net output $g(k) := c_K k^theta - delta k$ satisfies $g(k_*) = 0$ and $g'(k_*) = theta c_K k_*^r - delta = r delta = lambda_K - 1$ (with $lambda_K := q + theta delta = 1 + r delta > 1$), and let the exact exponents be $kappa := abs(log beta) \/ (log theta) in (0, 1)$ and $mu_K := abs(log beta) \/ (log lambda_K) > 0$:

1. *Definition of objects and exact exponent $1 - kappa$ in Phase II (Piece 1):* If along Phase II a path satisfies $k_(j+1) >= alpha k_j^theta$ for a constant net factor $alpha > 0$ (for example $alpha = (1 - epsilon.alt_1\/2) c_K \/ 2$ under half-and-half saving), exact rescaling $y_j := alpha^(1\/r) k_j$ satisfies the homogeneous recurrence without exponent loss $y_(j+1) >= y_j^theta$, yielding $y_j >= y_0^(theta^j)$. This avoids replacing $theta$ by $tilde(theta) < theta$ and fixes the reaching time to the macroscopic plateau at $J(A) <= (log log A)\/(log theta) + O(1)$, with discounted reward $beta^(J(A)) log A >= c_0 (log A)^(1 - kappa)$ and matched upper bound $O((log A)^(1 - kappa))$ via the macroscopic ceiling $F_A (K, L) <= A c_K c_w^(-theta\/d)$.

2. *Upper bound on $Delta_k (A)$ via explicit policy (Piece 2):* Let $x_t := k_t - k_* >= 0$ be the capital excess over $k_*$ starting from $x_0 = Delta_k := A^(1\/r) S_A - k_*$. By convexity of $g$ on $[k_*, k_* + epsilon.alt]$, $g(k_* + x) >= (lambda_K - 1) x + m x^2$ while the CES penalty relative to the limit $c_K k^theta$ is $O(A^(-d\/r))$. For any $Delta_k < epsilon.alt$, setting $T := ceil(log(2 epsilon.alt \/ Delta_k) \/ log lambda_K)$ defines the explicit linearized policy:
   $ c_t^* := ((1 - beta) / (1 - beta^T)) lambda_K (beta lambda_K)^t (Delta_k - epsilon.alt / lambda_K^T), #h(12pt) x_(t+1) = lambda_K x_t - c_t^*. $
   This policy reaches $x_T = epsilon.alt$ exactly while maintaining $x_t >= ((1 - beta)\/2) Delta_k$, with discount $beta^T >= (Delta_k \/ (2 lambda_K epsilon.alt))^(mu_K)$ and cumulative utility $>= (eta\/(1 - beta)) log Delta_k - C_"pol"$. Combining with Piece 1 at $k_* + epsilon.alt$ and comparing against the _cake-eating_ extinction bound $C_"ext"$ yields the balance inequality:
   $ (eta) / (1 - beta) log Delta_k - C_"pol" + (Delta_k / (2 lambda_K epsilon.alt))^(mu_K) [c_"lo" (log A)^(1 - kappa) - C_"lo"] > C_"ext", $
   whose algebraic inversion rigorously delivers $Delta_k (A) <= C_+ ([log log A] \/ [(log A)^(1 - kappa)])^(1\/mu_K)$.

3. *Lower bound on $Delta_k (A)$ via quadratic coordinate $phi(x)$ and role of $phi.alt(Delta_k)$ (Piece 3):* On $[k_*, k_* + epsilon.alt]$, upper-bounding $g''$ ($g''(k) <= 2 M$) bounds $g(k_* + x) <= (lambda_K - 1) x + M x^2$. Introducing the sub-linearized quadratic coordinate $phi(x) := x - C x^2$ with $C := M \/ (lambda_K (lambda_K - 1))$, an exact algebraic cancellation eliminates the $x^2$ term:
   $ phi(lambda_K x + M x^2) - lambda_K phi(x) = -2 C lambda_K M x^3 - C M^2 x^4 <= 0 #h(8pt) (x >= 0). $
   From this follows the contractive step $phi(x_(t+1)) <= lambda_K phi(x_t) - (1\/2) c_t$ while $lambda_K x_t + M x_t^2 <= 1\/(4 C)$, which telescopes exactly in the budget:
   $ 1 / 2 sum_(t=0)^(T-1) (c_t) / (lambda_K^(t+1)) <= phi(Delta_k) - (phi(epsilon.alt)) / (lambda_K^T) <= Delta_k - (phi(epsilon.alt)) / (lambda_K^T). $
   The $t = 0$ term immediately gives $c_0 <= 2 lambda_K Delta_k$ (basis of the Part 2 upper bound via the Milgrom--Segal envelope), and bounding the logarithmic sum via $log(c_t\/w_t) <= c_t\/w_t - 1$ over tangent weights $w_t$ yields the inverted balance equation $(eta\/(1 - beta)) log(k_* \/ Delta_k) + C_0 approx Delta_k^(mu_K) [C_oo (log A)^(1 - kappa) + C_"const"]$, where $phi.alt(Delta_k)$ denotes the relative correction of initial optimal consumption $c_0 \/ Delta_k$ (of order $(log log A)^(-1)$ upon solving for the residual budget fraction). In Part 1, taking logarithms in the balance equation renders $log phi.alt(Delta_k) = O(log log log A)$ strictly subdominant against $log log A$, leaving intact the exponent of $Delta_k (A) asymp ([log log A] \/ [(log A)^(1 - kappa)])^(1\/mu_K)$. Conversely, in the Part 2 lower bound (where the envelope derivative $partial_K u_"red" ~ 1\/c_0$ is evaluated directly), $phi.alt(Delta_k) asymp (log log A)^(-1)$ enters multiplicatively at first order without a logarithm, naturally explaining why the uncorrected ratio $(S_A - S_A^"fix" (1)) \/ (S_A dot Delta_k dot Delta W_A^+)$ declines gently from $29.35$ to $22.36$ as $A$ grows to $10^8$.

// ============================================================================
// REFERENCES
// ============================================================================
#v(0.8em)
#heading(numbering: none)[References]
#set text(size: 9.4pt)

- Abate, A., Ahmed, D., Giacobbe, M., & Peruffo, A. (2021). Formal synthesis of Lyapunov neural networks. _IEEE Control Systems Letters_, 5(3), 773--778.
- Acemoglu, D. (2009). _Introduction to Modern Economic Growth_. Princeton University Press.
- Akao, K., Ishii, H., Kamihigashi, T., & Nishimura, K. (2022). Existence of an optimal path in a #box[continuous-time] nonconcave Ramsey model. _Pure and Applied Functional Analysis_, 7(6), 1939--1952.
- Akao, K., Kamihigashi, T., & Nishimura, K. (2011). Monotonicity and continuity of the critical capital stock in the Dechert--Nishimura model. _Journal of Mathematical Economics_, 47(6), 677--682.
- Aubin, J.-P. (1991). _Viability Theory_. Birkhäuser.
- Dechert, W. D., & Nishimura, K. (1983). A complete characterization of optimal growth paths in an aggregated model with a non-concave production function. _Journal of Economic Theory_, 31(2), 332--354.
- Doob, J. L. (1953). _Stochastic Processes_. Wiley.
- Hernández-Lerma, O., & Lasserre, J. B. (1996). _Discrete-Time Markov Control Processes: Basic Optimality Criteria_. Springer.
- Huangfu, Q., & Hall, J. A. J. (2018). Parallelizing the dual revised simplex method. _Mathematical Programming Computation_, 10, 119--142.
- Kamihigashi, T., & Roy, S. (2007). A nonsmooth, nonconvex model of optimal growth. _Journal of Economic Theory_, 132(1), 435--460.
- Kraay, A., & McKenzie, D. (2014). Do poverty traps exist? Assessing the evidence. _Journal of Economic Perspectives_, 28(3), 127--148.
- Kushner, H. J. (1967). _Stochastic Stability and Control_. Academic Press.
- Majumdar, M., & Mitra, T. (1982). Intertemporal allocation with a non-convex technology: The aggregative framework. _Journal of Economic Theory_, 27(1), 101--136.
- Meyn, S. P., & Tweedie, R. L. (2009). _Markov Chains and Stochastic Stability_ (2nd ed.). Cambridge University Press.
- Milei, J., & Reidel, D. (2026). _Minimum Viable Scale: Bellman Barriers and the Economics of Survival_ (October 2026 edition). Working paper (`minscale.org/paper/mvs.pdf`).
- Milgrom, P., & Segal, I. (2002). Envelope theorems for arbitrary choice sets. _Econometrica_, 70(2), 583--601.
- Moore, R. E., Kearfott, R. B., & Cloud, M. J. (2009). _Introduction to Interval Analysis_. SIAM.
- Prajna, S., Jadbabaie, A., & Pappas, G. J. (2007). A framework for worst-case and stochastic safety verification using barrier certificates. _IEEE Transactions on Automatic Control_, 52(8), 1415--1428.
- Ravanbakhsh, H., & Sankaranarayanan, S. (2019). Learning control Lyapunov functions from counterexamples and demonstrations. _Autonomous Robots_, 43, 275--307.
- Segura, M. (2026b). _Institutional Traps, Firm Scale, and "Red Queen" Dynamics_ (AegisEcon Research Series, Paper 2/4, `github.com/lordtiva/aegisecon-paper2-institutional`).
- Segura, M. (2026c). _Debt Traps, Capital Flight, and Minimum Viable Scale: Certified Two-Dimensional Bellman Barriers under Country Risk and Political Volatility_ (AegisEcon Research Series, Paper 3/4, `github.com/lordtiva/aegisecon-paper3-open2d`).
- Segura, M. (2026d). _The Reform Valley of Death, FX Control Exit, and Certified Sovereign Risk: Two-Dimensional Bellman Barriers with Endogenous Transitions_ (AegisEcon Research Series, Paper 4/4, `github.com/lordtiva/aegisecon-paper4-sovereign`).
- Skiba, A. K. (1978). Optimal growth with a convex-concave production function. _Econometrica_, 46(3), 527--539.
- Solar-Lezama, A. (2008). _Program Synthesis by Sketching_. Ph.D. thesis, UC Berkeley.
- Tucker, W. (2011). _Validated Numerics: A Short Introduction to Rigorous Computations_. Princeton University Press.
- Wagener, F. O. O. (2003). Skiba points and heteroclinic bifurcations, with applications to the shallow lake system. _Journal of Economic Dynamics and Control_, 27(9), 1533--1561.
- Williams, D. (1991). _Probability with Martingales_. Cambridge University Press.
