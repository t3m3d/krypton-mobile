// Compiler integration draft: bit-independent named effect allowlist for callsite checking.
// A real compiler must compute transitive effects to fixed point and reject unknown imports.
module mobile_effect_contract
func effectContractNew() {
 let e = structNew()
 emit setField(e, "count", 0)
}
func effectContractAdd(e, name) {
 if kcEffectKnown(name) == 0 || e == "" { emit "" }
 if hasField(e, "allow." + name) == 1 { emit e }
 let n = toInt(getField(e, "count"))
 if n >= 8 { emit "" }
 e = setField(e, "effect" + n, name)
 e = setField(e, "allow." + name, 1)
 emit setField(e, "count", n + 1)
}
func effectContractAllows(callerEffects, calleeEffects) {
 if callerEffects == "" || calleeEffects == "" { emit 0 }
 if kcInteger(getField(calleeEffects, "count"), 0, 8) == 0 { emit 0 }
 let i = 0
 while i < getField(calleeEffects, "count") {
  let name = getField(calleeEffects, "effect" + i)
  if kcEffectKnown(name) == 0 || getField(callerEffects, "allow." + name) != 1 { emit 0 }
  i += 1
 }
 emit 1
}
