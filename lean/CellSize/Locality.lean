import Mathlib

namespace CellSize

inductive Path {V : Type} (E : V → V → Prop) : Nat → V → V → Prop
  | nil (a : V) : Path E 0 a a
  | cons {n : Nat} {a b c : V} : Path E n a b → E b c → Path E (n + 1) a c

def Ball {V : Type} (E : V → V → Prop) (v : V) (r : Nat) : Set V :=
  {u | ∃ n, n ≤ r ∧ Path E n v u}

theorem Ball.mono {V : Type} {E : V → V → Prop} {v u : V} {r r' : Nat}
    (h : r ≤ r') : u ∈ Ball E v r → u ∈ Ball E v r' := by
  rintro ⟨n, hn, hp⟩
  exact ⟨n, le_trans hn h, hp⟩

theorem Ball.self {V : Type} (E : V → V → Prop) (v : V) (r : Nat) :
    v ∈ Ball E v r :=
  ⟨0, Nat.zero_le r, Path.nil v⟩

def LocalAt {V S : Type} (E : V → V → Prop) (r : Nat) (v : V)
    (F : (V → S) → S) : Prop :=
  ∀ s s', (∀ u, u ∈ Ball E v r → s u = s' u) → F s = F s'

theorem local_rule_blind_to_outside {V S : Type} {E : V → V → Prop} {r : Nat}
    {v w : V} (hw : w ∉ Ball E v r) (F : (V → S) → S)
    (hF : LocalAt E r v F) (s s' : V → S)
    (h : ∀ u, u ≠ w → s u = s' u) : F s = F s' := by
  apply hF
  intro u hu
  exact h u (by rintro rfl; exact hw hu)

theorem local_rule_congruence {V S : Type} {E : V → V → Prop} {r : Nat}
    {v : V} {F : (V → S) → S} (hF : LocalAt E r v F) {s s' : V → S}
    (h : ∀ u, u ∈ Ball E v r → s u = s' u) : F s = F s' :=
  hF s s' h

end CellSize
