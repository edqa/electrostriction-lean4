import Mathlib.Analysis.Calculus.Deriv.Comp
import Mathlib.Analysis.Calculus.Deriv.Basic

/-- A gradient flow system on a 1D configuration space. -/
structure GradientFlowSystem where
  f : ℝ → ℝ                    -- free energy density
  hf_diff : Differentiable ℝ f  -- f is differentiable

/-- The gradient flow ODE: dpsi/dtau = -f'(psi). -/
noncomputable def gradientFlowODE (sys : GradientFlowSystem) (psi : ℝ) : ℝ :=
  -(deriv sys.f psi)


/-- 
THEOREM (Mandatory Screening): Along any gradient flow trajectory,
free energy is non-increasing: df/dtau <= 0.
-/
theorem mandatory_screening (sys : GradientFlowSystem) (psi : ℝ → ℝ) (tau : ℝ)
    (h_psi_diff : DifferentiableAt ℝ psi tau)
    (h_flow : deriv psi tau = gradientFlowODE sys (psi tau)) :
    deriv (fun t => sys.f (psi t)) tau ≤ 0 := by
  have hf_diff_at : DifferentiableAt ℝ sys.f (psi tau) := sys.hf_diff (psi tau)
  have h_chain := deriv_comp tau hf_diff_at h_psi_diff
  change deriv (sys.f ∘ psi) tau ≤ 0
  rw [h_chain]
  rw [h_flow]
  unfold gradientFlowODE
  have h_eq : deriv sys.f (psi tau) * -deriv sys.f (psi tau) = -(deriv sys.f (psi tau))^2 := by ring
  rw [h_eq]
  exact neg_nonpos.mpr (sq_nonneg _)

/-- An equilibrium state represents a critical point of the free energy. -/
def IsEquilibrium (sys : GradientFlowSystem) (psi : ℝ) : Prop :=
  deriv sys.f psi = 0

/-- At equilibrium, the gradient flow trajectory stops changing. -/
theorem equilibrium_gradient_flow_zero (sys : GradientFlowSystem) (psi : ℝ) (he : IsEquilibrium sys psi) :
    gradientFlowODE sys psi = 0 := by
  unfold gradientFlowODE IsEquilibrium at *
  rw [he, neg_zero]

/-- Along any trajectory, the free energy remains static when passing through an equilibrium state. -/
theorem equilibrium_free_energy_static (sys : GradientFlowSystem) (psi : ℝ → ℝ) (tau : ℝ)
    (h_psi_diff : DifferentiableAt ℝ psi tau)
    (he : IsEquilibrium sys (psi tau)) :
    deriv (fun t => sys.f (psi t)) tau = 0 := by
  have hf_diff_at : DifferentiableAt ℝ sys.f (psi tau) := sys.hf_diff (psi tau)
  have h_chain := deriv_comp tau hf_diff_at h_psi_diff
  change deriv (sys.f ∘ psi) tau = 0
  rw [h_chain]
  unfold IsEquilibrium at he
  rw [he]
  ring
