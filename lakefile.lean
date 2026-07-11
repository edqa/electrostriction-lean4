import Lake
open Lake DSL

package electrostriction where
  leanOptions := #[
    ⟨`autoImplicit, false⟩
  ]

require mathlib from git
  "https://github.com/leanprover-community/mathlib4" @ "master"

@[default_target]
lean_lib Electrostriction where

@[default_target]
lean_lib GradientFlow where

@[default_target]
lean_lib OrientationFlow where
