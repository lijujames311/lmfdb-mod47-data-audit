/- Copyright © 2026 Liju James. All rights reserved. -/
import Std

set_option maxRecDepth 20000
set_option maxHeartbeats 0

namespace Finite47
def residues := List.range 47
def units := (List.range 46).map (· + 1)
def powers := (List.range 46).map (fun k => 5 ^ k % 47)
def dlog (n : Nat) := powers.idxOf (n % 47)
def phase (a n : Nat) := (dlog a * dlog n) % 46
def quadratic (n : Nat) : Int :=
  if n % 47 == 0 then 0 else if n ^ 23 % 47 == 1 then 1 else -1

theorem prime_check : (List.range 45).all (fun i => 47 % (i+2) != 0) = true := by decide
theorem generator_check : powers.length = 46 ∧ units.all powers.contains = true := by decide
theorem inverse_labels : 42 * 28 % 47 = 1 ∧ 2 * 24 % 47 = 1 ∧ 46 * 46 % 47 = 1 := by decide
theorem labels_log : dlog 42 = 24 ∧ dlog 28 = 22 ∧ dlog 2 = 18 ∧
    dlog 24 = 28 ∧ dlog 46 = 23 := by decide

def phasesNegate (a b : Nat) :=
  units.all (fun n => (phase a n + phase b n) % 46 == 0)

theorem dual_phases : phasesNegate 42 28 = true ∧ phasesNegate 2 24 = true ∧
    phasesNegate 46 46 = true := by decide

def multiplicative (a : Nat) :=
  units.all (fun x => units.all (fun y => phase a (x*y) == (phase a x + phase a y) % 46))

theorem target_phase_multiplicative : [2,24,28,42,46].all multiplicative = true := by decide

theorem quadratic_phase_agrees :
    units.all (fun n => quadratic n == (if phase 46 n == 0 then 1 else -1)) = true := by decide

theorem quadratic_multiplicative :
    residues.all (fun x => residues.all (fun y =>
      quadratic ((x*y)%47) == quadratic x * quadratic y)) = true := by decide

theorem quadratic_sums :
    ((residues.map quadratic).sum = 0) ∧
    ((residues.map (fun (n : Nat) => Int.ofNat n * quadratic n)).sum = -235) := by decide

theorem exact_rational_factor :
    -((residues.map (fun (n : Nat) => Int.ofNat n * quadratic n)).sum) = 5 * 47 := by decide

#print axioms prime_check
#print axioms generator_check
#print axioms inverse_labels
#print axioms labels_log
#print axioms dual_phases
#print axioms target_phase_multiplicative
#print axioms quadratic_phase_agrees
#print axioms quadratic_multiplicative
#print axioms quadratic_sums
#print axioms exact_rational_factor
end Finite47
