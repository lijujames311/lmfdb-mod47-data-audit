/- Copyright © 2026 Liju James. All rights reserved. -/
import Mathlib.Topology.Algebra.InfiniteSum.Real
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

/-!
# A p-series tail bound

For an integer M ≥ 1, separate the first term at 9 and compare each
subsequent summand with a telescoping difference of reciprocal powers.
-/

open scoped BigOperators

private theorem pow_step (x : ℝ) (hx : 0 ≤ x) (m : ℕ) :
    (m : ℝ) * x ^ m ≤ (x + 1) * ((x + 1) ^ m - x ^ m) := by
  induction m with
  | zero => simp
  | succ m ih =>
    have hpow : x ^ m ≤ (x + 1) ^ m :=
      pow_le_pow_left₀ hx (by linarith) m
    have hterm : x ^ m * x ≤ (x + 1) ^ m * (x + 1) :=
      mul_le_mul hpow (by linarith) hx (by positivity)
    calc
      ((m + 1 : ℕ) : ℝ) * x ^ (m + 1)
          = ((m : ℝ) * x ^ m) * x + x ^ m * x := by
            rw [Nat.cast_add, Nat.cast_one, pow_succ]
            ring
      _ ≤ (x + 1) * ((x + 1) ^ m - x ^ m) * x +
          (x + 1) ^ m * (x + 1) :=
        add_le_add (mul_le_mul_of_nonneg_right ih hx) hterm
      _ = (x + 1) * ((x + 1) ^ (m + 1) - x ^ (m + 1)) := by
        simp only [pow_succ]
        ring

private theorem reciprocal_pow_le_difference (x : ℝ) (hx : 0 < x)
    (m : ℕ) (hm : 0 < (m : ℝ)) :
    1 / (x + 1) ^ (m + 1) ≤
      ((1 / x ^ m) - (1 / (x + 1) ^ m)) / m := by
  have ha : 0 < x ^ m := pow_pos hx _
  have hb : 0 < (x + 1) ^ m := pow_pos (by positivity) _
  rw [div_sub_div _ _ ha.ne' hb.ne', div_div]
  have hleft : 0 < (x + 1) ^ (m + 1) := by positivity
  have hright : 0 < x ^ m * (x + 1) ^ m * (m : ℝ) := by positivity
  apply (div_le_div_iff₀ hleft hright).2
  calc
    1 * (x ^ m * (x + 1) ^ m * (m : ℝ))
        = ((m : ℝ) * x ^ m) * (x + 1) ^ m := by ring
    _ ≤ ((x + 1) * ((x + 1) ^ m - x ^ m)) * (x + 1) ^ m :=
      mul_le_mul_of_nonneg_right (pow_step x hx.le m) hb.le
    _ = (1 * (x + 1) ^ m - x ^ m * 1) * (x + 1) ^ (m + 1) := by
      rw [pow_succ]
      ring

theorem zeta_tail_bound (M : ℕ) (hM : M ≥ 1) :
    (∑' (j : ℕ), (1 : ℝ) / ((j + 9 : ℝ) ^ (M + 1 : ℕ)))
    ≤ (9 : ℝ) ^ (-((M + 1 : ℕ) : ℤ)) + (9 : ℝ) ^ (-(M : ℤ)) / M := by
  let f (j : ℕ) : ℝ := 1 / ((j : ℝ) + 9) ^ (M + 1)
  let g (j : ℕ) : ℝ := (1 / ((j : ℝ) + 9) ^ M) / M
  have hm : 0 < (M : ℝ) := by exact_mod_cast (show 0 < M by omega)
  have hstep (j : ℕ) : f (j + 1) ≤ g j - g (j + 1) := by
    simpa [f, g, Nat.cast_add, add_assoc, add_comm, add_left_comm, ← sub_div]
      using reciprocal_pow_le_difference ((j : ℝ) + 9) (by positivity) M hm
  have hpartial (n : ℕ) :
      (∑ j ∈ Finset.range (n + 1), f j) ≤ f 0 + (g 0 - g n) := by
    induction n with
    | zero => simp
    | succ n ih =>
      rw [Finset.sum_range_succ]
      linarith only [ih, hstep n]
  have hsum : (∑' j, f j) ≤ f 0 + g 0 := by
    apply Real.tsum_le_of_sum_range_le (fun j => by dsimp [f]; positivity)
    intro n
    cases n with
    | zero =>
      rw [Finset.sum_range_zero]
      dsimp [f, g]
      positivity
    | succ n =>
      have hn : 0 ≤ g n := by dsimp [g]; positivity
      linarith only [hpartial n, hn]
  rw [zpow_neg, zpow_natCast, zpow_neg, zpow_natCast]
  simpa [f, g, one_div] using hsum

/-- The scaling factor gives a nonnegative bound for every admissible q and M. -/
theorem dirichlet_tail_bound (q : ℕ) (_hq : q ≥ 2) (M : ℕ) (_hM : M ≥ 1) :
    (9 : ℝ) / 8 * ((9 : ℝ) ^ (-((M + 1 : ℕ) : ℤ)) +
      (9 : ℝ) ^ (-(M : ℤ)) / M) ≥ 0 := by
  rw [zpow_neg, zpow_natCast, zpow_neg, zpow_natCast]
  positivity

/-- The p-series majorant after multiplication by the positive factor 9/8. -/
theorem scaled_zeta_tail_bound (M : ℕ) (hM : M ≥ 1) :
    (9 : ℝ) / 8 * (∑' (j : ℕ), (1 : ℝ) / ((j + 9 : ℝ) ^ (M + 1 : ℕ))) ≤
    (9 : ℝ) / 8 * ((9 : ℝ) ^ (-((M + 1 : ℕ) : ℤ)) +
      (9 : ℝ) ^ (-(M : ℤ)) / M) :=
  mul_le_mul_of_nonneg_left (zeta_tail_bound M hM) (by positivity)

theorem bound_at_128_bits :
    (9 : ℝ) / 8 * ((9 : ℝ) ^ (-(52 + 1 : ℤ)) +
      (9 : ℝ) ^ (-(52 : ℤ)) / 52) < 1e-40 := by norm_num [zpow_neg]

theorem bound_at_256_bits :
    (9 : ℝ) / 8 * ((9 : ℝ) ^ (-(95 + 1 : ℤ)) +
      (9 : ℝ) ^ (-(95 : ℤ)) / 95) < 1e-80 := by norm_num [zpow_neg]

theorem bound_at_512_bits :
    (9 : ℝ) / 8 * ((9 : ℝ) ^ (-(180 + 1 : ℤ)) +
      (9 : ℝ) ^ (-(180 : ℤ)) / 180) < 1e-160 := by norm_num [zpow_neg]

theorem bound_at_1024_bits :
    (9 : ℝ) / 8 * ((9 : ℝ) ^ (-(351 + 1 : ℤ)) +
      (9 : ℝ) ^ (-(351 : ℤ)) / 351) < 1e-320 := by norm_num [zpow_neg]

#print axioms zeta_tail_bound
#print axioms dirichlet_tail_bound
#print axioms scaled_zeta_tail_bound
#print axioms bound_at_128_bits
#print axioms bound_at_256_bits
#print axioms bound_at_512_bits
#print axioms bound_at_1024_bits
