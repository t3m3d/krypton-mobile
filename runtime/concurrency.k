// Standalone task state model; use scheduler.k for dispatch and child cancellation.
module mobile_concurrency
func taskNew(id, parent) {
 let t = structNew()
 t = setField(t, "id", id)
 t = setField(t, "parent", parent)
 t = setField(t, "state", 0)
 emit setField(t, "result", "")
}
func taskTransition(t, next, result) {
 let old = getField(t, "state")
 if old >= 3 { emit t }
 if next == 5 || old == 0 && next == 1 || old == 1 && (next == 0 || next == 2 || next == 3 || next == 4) || old == 2 && next == 0 {
  t = setField(t, "state", next)
  emit setField(t, "result", result)
 }
 emit t
}
func taskCancel(t) { emit taskTransition(t, 5, "") }
