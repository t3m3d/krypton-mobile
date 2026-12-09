module mobile_state
func mobileState(reduced) {
 let s = structNew()
 s = setField(s, "active", 1)
 s = setField(s, "reduced", reduced)
 s = setField(s, "captured", 0)
 s = setField(s, "inside", 0)
 s = setField(s, "pointer", 0)
 s = setField(s, "taps", 0)
 emit s
}
func mobileCancel(s) {
 s = setField(s, "captured", 0)
 s = setField(s, "inside", 0)
 emit setField(s, "pointer", 0)
}
func mobilePointer(s, action, id, inside) {
 if getField(s, "active") == 0 { emit s }
 if action == 0 && getField(s, "captured") == 0 && inside == 1 {
  s = setField(s, "captured", 1)
  s = setField(s, "inside", 1)
  emit setField(s, "pointer", id)
 }
 if getField(s, "captured") == 0 || getField(s, "pointer") != id { emit s }
 if action == 1 { emit setField(s, "inside", inside) }
 if action == 2 && inside == 1 && getField(s, "taps") < 1000000000 { s = setField(s, "taps", toInt(getField(s, "taps")) + 1) }
 if action == 2 || action == 3 { emit mobileCancel(s) }
 emit s
}
func mobileActive(s, active) {
 if active == 0 { s = mobileCancel(s) }
 emit setField(s, "active", active)
}
