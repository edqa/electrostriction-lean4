import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Deriv

/-- Orientation dynamics of a polar/prolate molecule under plasmonic torque. -/
structure OrientationSystem where
  k_torque : ℝ                   -- coupling/torque coefficient
  h_torque_pos : 0 < k_torque    -- positive coupling for prolate molecules

/-- The alignment energy profile V(γ) = -k_torque * cos(γ). -/
noncomputable def orientationEnergy (sys : OrientationSystem) (gamma : ℝ) : ℝ :=
  - sys.k_torque * Real.cos gamma

/-- The torque-driven gradient flow ODE: dγ/dτ = -V'(γ) = -k_torque * sin(γ). -/
noncomputable def orientationODE (sys : OrientationSystem) (gamma : ℝ) : ℝ :=
  - sys.k_torque * Real.sin gamma

/-- 
THEOREM: The aligned state (γ = 0) is a strict global minimum of the orientation 
energy on the interval [-π, π], or globally a minimum, since cos(γ) ≤ 1.
-/
theorem stable_alignment_minimum (sys : OrientationSystem) (gamma : ℝ) :
    orientationEnergy sys 0 ≤ orientationEnergy sys gamma := by
  unfold orientationEnergy
  rw [Real.cos_zero]
  have h_cos : Real.cos gamma ≤ 1 := Real.cos_le_one gamma
  have h_pos : 0 ≤ sys.k_torque := le_of_lt sys.h_torque_pos
  have h_mul := mul_le_mul_of_nonneg_left h_cos h_pos
  linarith

/-- The orientation energy is differentiable. -/
theorem orientationEnergy_differentiable (sys : OrientationSystem) :
    Differentiable ℝ (fun gamma => orientationEnergy sys gamma) := by
  unfold orientationEnergy
  exact Real.differentiable_cos.const_mul _

/-- The derivative of orientation energy is indeed k_torque * sin(gamma). -/
theorem deriv_orientationEnergy (sys : OrientationSystem) (gamma : ℝ) :
    deriv (fun g => orientationEnergy sys g) gamma = sys.k_torque * Real.sin gamma := by
  unfold orientationEnergy
  rw [deriv_const_mul]
  · rw [Real.deriv_cos]
    ring
  · exact Real.differentiableAt_cos

/-- The orientation ODE matches the negative gradient of the alignment energy. -/
theorem orientationODE_eq_neg_gradient (sys : OrientationSystem) (gamma : ℝ) :
    orientationODE sys gamma = - deriv (fun g => orientationEnergy sys g) gamma := by
  unfold orientationODE
  rw [deriv_orientationEnergy]
  ring
