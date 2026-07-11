import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Analysis.SpecialFunctions.Exp
import Mathlib.Analysis.SpecialFunctions.Log.Basic

/-- Electrostrictive fluid state inside a plasmonic nanocavity.
    Models the multi-physical coupling of LSPR electric fields, density-dependent permittivity,
    and bulk thermodynamic parameters. Now incorporates LSPR-density Lorentzian feedback (blue detuning)
    to represent the self-action field collapse effect. -/
structure ElectrostrictiveState where
  ρ : ℝ                          -- fluid density (ρ > 0)
  hρ : 0 < ρ
  p_0 : ℝ                        -- bulk thermodynamic pressure (p_0 > 0)
  hp0 : 0 < p_0
  E : ℝ                          -- enhanced electric field strength (E > 0)
  hE : 0 < E
  dε_dρ : ℝ                      -- permittivity density derivative (∂ε/∂ρ > 0)
  h_dε : 0 < dε_dρ
  d2ε_dρ2 : ℝ                    -- second permittivity density derivative (∂²ε/∂ρ²)
  
  -- LSPR blue-detuned Lorentzian feedback parameters
  Δ : ℝ                          -- blue-detuning parameter (Δ = ρ - ρ_c > 0)
  hΔ : 0 < Δ
  Γ : ℝ                          -- LSPR resonance linewidth (Γ > 0)
  hΓ : 0 < Γ
  
  -- LSPR feedback derivative: ∂E/∂ρ = - (Δ / (Δ^2 + Γ^2)) * E
  dE_dρ : ℝ
  h_dE_dρ : dE_dρ = - (Δ / (Δ^2 + Γ^2)) * E
  
  -- Electrostrictive pressure: p_es = 0.5 * ρ * ∂ε/∂ρ * E^2
  p_es : ℝ
  h_pes : p_es = 0.5 * ρ * dε_dρ * E^2
  
  -- Total local pressure: p_total = p_0 + p_es
  p_total : ℝ
  h_ptotal : p_total = p_0 + p_es

  -- Density derivatives of pressure components at constant temperature
  dp0_dρ : ℝ                     -- (∂p_0/∂ρ)_T > 0 for stable fluid
  h_dp0 : 0 < dp0_dρ
  
  -- Derivation-enforced Electrostrictive derivative:
  -- (∂p_es/∂ρ)_T = 0.5*(∂ε/∂ρ)*E² + 0.5*ρ*(∂²ε/∂ρ²)*E² + ρ*(∂ε/∂ρ)*E*(∂E/∂ρ)
  dpes_dρ : ℝ
  h_dpes : dpes_dρ = 0.5 * dε_dρ * E^2 + 0.5 * ρ * d2ε_dρ2 * E^2 + ρ * dε_dρ * E * dE_dρ
  
  -- Isothermal Bulk Modulus: K_T = ρ * ( (∂p_0/∂ρ)_T + (∂p_es/∂ρ)_T )
  K_T : ℝ
  h_KT : K_T = ρ * (dp0_dρ + dpes_dρ)

/-- A fluid state is thermodynamically stable if its isothermal bulk modulus is strictly positive. -/
def IsStable (s : ElectrostrictiveState) : Prop :=
  0 < s.K_T

/-- SHARP LORENTZIAN BOUND THEOREM:
    Proves that if the blue-detuned Lorentzian feedback factor Δ / (Δ^2 + Γ^2)
    exceeds the threshold 0.5 * (1/ρ + (∂²ε/∂ρ²) / (∂ε/∂ρ)),
    then the electrostrictive pressure derivative dpes_dρ is strictly negative. -/
theorem electrostrictive_tension_lorentzian_bound (s : ElectrostrictiveState)
    (h_bound : (s.Δ / (s.Δ^2 + s.Γ^2)) * (s.ρ * s.dε_dρ) > 0.5 * s.dε_dρ + 0.5 * s.ρ * s.d2ε_dρ2) :
    s.dpes_dρ < 0 := by
  have h_dpes := s.h_dpes
  have h_dE := s.h_dE_dρ
  rw [h_dpes, h_dE]
  have h_E_sq_pos : 0 < s.E^2 := sq_pos_of_pos s.hE
  have h_alg : 0.5 * s.dε_dρ * s.E^2 + 0.5 * s.ρ * s.d2ε_dρ2 * s.E^2 + s.ρ * s.dε_dρ * s.E * (- (s.Δ / (s.Δ^2 + s.Γ^2)) * s.E) =
    (0.5 * s.dε_dρ + 0.5 * s.ρ * s.d2ε_dρ2 - (s.Δ / (s.Δ^2 + s.Γ^2)) * (s.ρ * s.dε_dρ)) * s.E^2 := by ring
  rw [h_alg]
  have h_diff : 0.5 * s.dε_dρ + 0.5 * s.ρ * s.d2ε_dρ2 - (s.Δ / (s.Δ^2 + s.Γ^2)) * (s.ρ * s.dε_dρ) < 0 := by linarith
  exact mul_neg_of_neg_of_pos h_diff h_E_sq_pos

/-- THEOREM 1: Spinodal Decomposition Boundary.
    If the electrostrictive tension derivative is sufficiently negative to overcome
    the bulk fluid's positive density gradient ((∂p_0/∂ρ)_T + (∂p_es/∂ρ)_T <= 0),
    then the fluid phase becomes thermodynamically unstable, driving spinodal phase separation. -/
theorem spinodal_decomposition (s : ElectrostrictiveState) (h_inst : s.dp0_dρ + s.dpes_dρ ≤ 0) :
    ¬ IsStable s := by
  unfold IsStable
  intro h_stable
  have h_KT := s.h_KT
  have h_ρ := s.hρ
  have h_prod : s.ρ * (s.dp0_dρ + s.dpes_dρ) ≤ 0 := mul_nonpos_of_nonneg_of_nonpos (le_of_lt h_ρ) h_inst
  rw [h_KT] at h_stable
  linarith

/-- Dielectrophoretic state modeling single-molecule gradient transport.
    Models polarizable molecular species under inhomogeneous electric field gradients. -/
structure DEPState where
  α_mol : ℝ                      -- molecular polarizability (α_mol > 0)
  hα : 0 < α_mol
  grad_E2 : ℝ                    -- electric field square gradient (∇|E|^2)
  
  -- Dielectrophoretic force: F_DEP = 0.5 * α_mol * ∇|E|^2
  F_DEP : ℝ
  h_F : F_DEP = 0.5 * α_mol * grad_E2
  
  -- Local chemical potential gradient (∇μ) opposing the DEP force
  grad_μ : ℝ

/-- Mechanical equilibrium is reached when the chemical potential gradient balances the DEP force. -/
def IsMechanicalEquilibrium (s : DEPState) : Prop :=
  s.grad_μ = s.F_DEP

/-- THEOREM 2: Dielectrophoretic Capture Kinetics.
    At mechanical equilibrium, a positive electric field square gradient (∇|E|^2 > 0)
    forces a strictly positive local chemical potential gradient (∇μ > 0), deforming the 
    diffusion pathway to drive target analytes into high-intensity hotspots. -/
theorem dep_gradient_flow_balance (s : DEPState) (h_eq : IsMechanicalEquilibrium s)
    (h_grad_pos : 0 < s.grad_E2) : 0 < s.grad_μ := by
  unfold IsMechanicalEquilibrium at h_eq
  rw [h_eq, s.h_F]
  have h1 : 0 < s.α_mol := s.hα
  have h2 : 0 < s.grad_E2 := h_grad_pos
  positivity
