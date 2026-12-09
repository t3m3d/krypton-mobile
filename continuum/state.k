// Continuum v1: canonical scalar checkpoint, not raw heap serialization.
module continuum_state
func kcInteger(v, lo, hi) {
 // Validate decimal text before conversion; avoid overflow on hostile input.
 let t = toStr(v)
 let size = len(t)
 if size < 1 || size > 11 { emit 0 }
 let i = 0
 let signValue = 1
 if substring(t, 0, 1) == "-" { signValue = -1 i = 1 }
 if i >= size { emit 0 }
 if substring(t, i, i + 1) == "0" && (size - i > 1 || signValue < 0) { emit 0 }
 let n = 0
 while i < size {
  let d = charCode(substring(t, i, i + 1)) - 48
  if d < 0 || d > 9 { emit 0 }
  if n > 100000000 || (n == 100000000 && d > 0) { emit 0 }
  n = n * 10 + d
  i += 1
 }
 n = n * signValue
 if n < lo || n > hi { emit 0 }
 emit 1
}
func kcStateNew(schema, seed) {
 if kcInteger(schema, 1, 999999) == 0 || kcInteger(seed, 0, 32767) == 0 { emit "" }
 emit "1," + schema + ",0,0," + seed + ",0,0,0,0,0,0,0,0"
}
// v, schema, sequence, virtual milliseconds, rng, eight signed slots.
func kcStateValid(state) {
 if len(state) > 160 || len(state) < 25 { emit 0 }
 let out = ""
 let i = 0
 while i < 13 {
  let v = split(state, i)
  if i == 0 { if v != "1" { emit 0 } }
  if i == 1 { if kcInteger(v, 1, 999999) == 0 { emit 0 } }
  if i == 2 || i == 3 { if kcInteger(v, 0, 1000000000) == 0 { emit 0 } }
  if i == 4 { if kcInteger(v, 0, 32767) == 0 { emit 0 } }
  if i >= 5 { if kcInteger(v, -1000000, 1000000) == 0 { emit 0 } }
  if i > 0 { out = out + "," }
  out = out + v
  i += 1
 }
 if out != state { emit 0 }
 emit 1
}
func kcStateReplace(state, field, value) {
 let out = ""
 let i = 0
 while i < 13 {
  if i > 0 { out = out + "," }
  if i == field { out = out + value } else { out = out + split(state, i) }
  i += 1
 }
 emit out
}
func kcSlot(state, slot) {
 if kcStateValid(state) == 0 || kcInteger(slot, 0, 7) == 0 { emit "" }
 emit split(state, slot + 5)
}
func kcCheckpoint(state) {
 if kcStateValid(state) == 0 { emit "" }
 emit state
}
func kcRestore(snapshot, schema) {
 if kcStateValid(snapshot) == 0 || kcInteger(schema, 1, 999999) == 0 { emit "" }
 if toInt(split(snapshot, 1)) != schema { emit "" }
 emit snapshot
}
