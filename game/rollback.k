// Bounded sequence-indexed checkpoint ring; one owner, no external effects.
module continuum_rollback
func kcRingNew(schema, capacity) {
 if kcInteger(schema, 1, 999999) == 0 || kcInteger(capacity, 1, 64) == 0 { emit "" }
 let ring = structNew()
 ring = setField(ring, "schema", schema)
 ring = setField(ring, "capacity", capacity)
 ring = setField(ring, "latest", -1)
 let i = 0
 while i < capacity { ring = setField(ring, "slot" + i, "") i += 1 }
 emit ring
}
func kcRingPush(ring, snapshot) {
 if kcRestore(snapshot, getField(ring, "schema")) == "" { emit "" }
 let seq = toInt(split(snapshot, 2))
 let latest = toInt(getField(ring, "latest"))
 if latest >= 0 && seq != latest + 1 { emit "" }
 let cap = toInt(getField(ring, "capacity"))
 if kcInteger(cap, 1, 64) == 0 { emit "" }
 ring = setField(ring, "slot" + (seq % cap), snapshot)
 emit setField(ring, "latest", seq)
}
func kcRingGet(ring, seq) {
 let cap = toInt(getField(ring, "capacity"))
 let latest = toInt(getField(ring, "latest"))
 if kcInteger(cap, 1, 64) == 0 || kcInteger(seq, 0, 1000000000) == 0 { emit "" }
 if seq > latest || seq <= latest - cap { emit "" }
 let snapshot = getField(ring, "slot" + (seq % cap))
 if kcRestore(snapshot, getField(ring, "schema")) == "" { emit "" }
 if toInt(split(snapshot, 2)) != seq { emit "" }
 emit snapshot
}
// Invalidate future checkpoints before resimulation. Never resurrect overwritten entries.
func kcRingTruncate(ring, seq) {
 if kcRingGet(ring, seq) == "" { emit "" }
 let cap = toInt(getField(ring, "capacity"))
 let i = 0
 while i < cap {
  let snapshot = getField(ring, "slot" + i)
  if snapshot != "" && toInt(split(snapshot, 2)) > seq { ring = setField(ring, "slot" + i, "") }
  i += 1
 }
 emit setField(ring, "latest", seq)
}
