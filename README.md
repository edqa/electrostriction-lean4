# Formal Verification of Electrostrictive Spinodal Instability and Dielectrophoretic Transport in Lean 4

Machine-checked proofs accompanying the paper

> E. Maina, *Electrostriction-Driven Spinodal Cavitation in Plasmonic
> Picocavities as a Mechanism for SERS Blinking*, submitted to
> Phys. Chem. Chem. Phys. (2026).

## Contents

| Module | Paper results |
| --- | --- |
| `Electrostriction.lean` | Physical satisfiability of the negative feedback condition (Theorem 1), spinodal decomposition (Theorem 2) and the dielectrophoretic gradient flow balance (Theorem 3) |
| `GradientFlow.lean` | Free-energy relaxation along the dielectrophoretic gradient flow (Theorem 4) |
| `OrientationFlow.lean` | Molecular alignment as the minimum of the torque potential (Theorem 5) |
| `make_fig1.py` | Script generating Fig. 1 of the paper (feedback loop schematic and stability phase diagram) |

The physical hypotheses of each theorem are carried as fields of the
corresponding state structure, so no assumption enters a proof
implicitly. All modules compile without axioms, `sorry` placeholders
or unresolved goals.

## Building

The build is pinned to Lean toolchain `leanprover/lean4:v4.29.0-rc6`
(`lean-toolchain`) and Mathlib revision
`4106ea7c1e32a9da822e7198fa528e7c6dc816d9` (`lake-manifest.json`).
With [elan](https://github.com/leanprover/elan) installed:

```sh
lake exe cache get   # fetch prebuilt Mathlib binaries
lake build
```

## License

Apache License 2.0. See `LICENSE`.
