import Lake
open Lake DSL

package «finite47-verification» where
  version := v!"1.0.0"

require mathlib from git "https://github.com/leanprover-community/mathlib4.git" @ "v4.19.0"

@[default_target]
lean_lib Finite47

@[default_target]
lean_lib DirichletTailBound
