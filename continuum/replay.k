// Pure deterministic transition runner. No I/O, native handles or callbacks.
module continuum_replay
// op 1=set slot, 2=add slot, 3=advance virtual ms, 4=seeded random into slot.
func kcEvent(op, slot, value) {
 if kcInteger(op, 1, 4) == 0 || kcInteger(slot, 0, 7) == 0 { emit "" }
 if kcInteger(value, -1000000, 1000000) == 0 { emit "" }
 if op == 3 && (slot != 0 || value < 0 || value > 1000) { emit "" }
 if op == 4 && (value < 1 || value > 32768) { emit "" }
 emit toStr(op) + "," + slot + "," + value
}
func kcApply(state, eventText) {
 if kcStateValid(state) == 0 || len(eventText) > 24 { emit "" }
 if kcInteger(split(eventText, 0), 1, 4) == 0 || kcInteger(split(eventText, 1), 0, 7) == 0 || kcInteger(split(eventText, 2), -1000000, 1000000) == 0 { emit "" }
 let op = toInt(split(eventText, 0))
 let slot = toInt(split(eventText, 1))
 let value = toInt(split(eventText, 2))
 if eventText == "" || kcEvent(op, slot, value) != eventText { emit "" }
 let seq = toInt(split(state, 2))
 if seq >= 1000000000 { emit "" }
 if op == 1 { state = kcStateReplace(state, slot + 5, value) }
 if op == 2 {
  let n = toInt(kcSlot(state, slot)) + value
  if n < -1000000 || n > 1000000 { emit "" }
  state = kcStateReplace(state, slot + 5, n)
 }
 if op == 3 {
  let ms = toInt(split(state, 3)) + value
  if ms > 1000000000 { emit "" }
  state = kcStateReplace(state, 3, ms)
 }
 if op == 4 {
  // Small deterministic LCG; NOT cryptographic. Max intermediate < 825M.
  let seed = (toInt(split(state, 4)) * 25173 + 13849) % 32768
  state = kcStateReplace(state, 4, seed)
  state = kcStateReplace(state, slot + 5, seed % value)
 }
 emit kcStateReplace(state, 2, seq + 1)
}
func kcLogNew(initial, capacity) {
 if kcStateValid(initial) == 0 || kcInteger(capacity, 1, 64) == 0 { emit "" }
 let logBox = structNew()
 logBox = setField(logBox, "initial", initial)
 logBox = setField(logBox, "current", initial)
 logBox = setField(logBox, "capacity", capacity)
 emit setField(logBox, "count", 0)
}
// Returns empty on rejection; retain old log until successful.
func kcLogAppend(logBox, eventText) {
 if logBox == "" || kcInteger(getField(logBox, "capacity"), 1, 64) == 0 { emit "" }
 if kcInteger(getField(logBox, "count"), 0, 64) == 0 { emit "" }
 let n = toInt(getField(logBox, "count"))
 if n >= getField(logBox, "capacity") { emit "" }
 let nextState = kcApply(getField(logBox, "current"), eventText)
 if nextState == "" { emit "" }
 logBox = setField(logBox, "event" + n, eventText)
 logBox = setField(logBox, "after" + n, nextState)
 logBox = setField(logBox, "current", nextState)
 emit setField(logBox, "count", n + 1)
}
// Replay a prefix, checking each recorded post-state. No host effect execution.
func kcReplay(logBox, count) {
 if logBox == "" || kcInteger(getField(logBox, "count"), 0, 64) == 0 || kcInteger(getField(logBox, "capacity"), 1, 64) == 0 { emit "" }
 let total = toInt(getField(logBox, "count"))
 let cap = toInt(getField(logBox, "capacity"))
 if kcInteger(cap, 1, 64) == 0 || total < 0 || total > cap { emit "" }
 if kcInteger(count, 0, total) == 0 { emit "" }
 let state = getField(logBox, "initial")
 if kcStateValid(state) == 0 { emit "" }
 let i = 0
 while i < count {
  state = kcApply(state, getField(logBox, "event" + i))
  if state == "" || state != getField(logBox, "after" + i) { emit "" }
  i += 1
 }
 if count == total && state != getField(logBox, "current") { emit "" }
 emit state
}

// Validate entire old log before accepting a new event from an imported trace.
func kcLogAppendVerified(logBox, eventText) {
 if logBox == "" { emit "" }
 if kcReplay(logBox, getField(logBox, "count")) == "" { emit "" }
 emit kcLogAppend(logBox, eventText)
}
// Produce a new log from a verified prefix, without rewriting or retaining discarded events.
func kcLogBranch(logBox, count) {
 if logBox == "" || kcReplay(logBox, count) == "" { emit "" }
 let out = kcLogNew(getField(logBox, "initial"), getField(logBox, "capacity"))
 let i = 0
 while i < count {
  out = kcLogAppend(out, getField(logBox, "event" + i))
  if out == "" { emit "" }
  i += 1
 }
 emit out
}
