// Bounded cooperative dispatcher: caller executes steps and reports outcome.
// Task IDs are monotonically allocated and never reused in a scheduler.
module mobile_scheduler
func schedulerNew(capacity) {
 if capacity < 1 || capacity > 256 { emit "" }
 let s = structNew()
 s = setField(s, "capacity", capacity)
 s = setField(s, "nextId", 1)
 s = setField(s, "cursor", 0)
 s = setField(s, "count", 0)
 let i = 0
 while i < capacity {
  s = setField(s, "task" + i, "")
  i += 1
 }
 emit s
}
func schedulerFind(s, id) {
 let i = 0
 while i < getField(s, "capacity") {
  let t = getField(s, "task" + i)
  if t != "" && getField(t, "id") == id { emit i }
  i += 1
 }
 emit -1
}
func schedulerSpawn(s, parent, payload) {
 let r = structNew()
 r = setField(r, "scheduler", s)
 r = setField(r, "id", 0)
 if getField(s, "nextId") >= 1000000000 { emit r }
 if parent != 0 {
  let p = schedulerFind(s, parent)
  if p < 0 { emit r }
  if getField(getField(s, "task" + p), "state") >= 3 { emit r }
 }
 let i = 0
 while i < getField(s, "capacity") {
  if getField(s, "task" + i) == "" {
   let id = toInt(getField(s, "nextId"))
   let t = structNew()
   t = setField(t, "id", id)
   t = setField(t, "parent", parent)
   t = setField(t, "state", 0)
   t = setField(t, "payload", payload)
   t = setField(t, "result", "")
   s = setField(s, "task" + i, t)
   s = setField(s, "nextId", id + 1)
   s = setField(s, "count", toInt(getField(s, "count")) + 1)
   r = setField(r, "scheduler", s)
   emit setField(r, "id", id)
  }
  i += 1
 }
 emit r
}
func schedulerPoll(s) {
 let r = structNew()
 r = setField(r, "task", "")
 let n = toInt(getField(s, "capacity"))
 let i = 0
 while i < n {
  let slot = (toInt(getField(s, "cursor")) + i) % n
  let t = getField(s, "task" + slot)
  if t != "" && getField(t, "state") == 0 {
   t = setField(t, "state", 1)
   s = setField(s, "task" + slot, t)
   s = setField(s, "cursor", (slot + 1) % n)
   r = setField(r, "task", t)
   emit setField(r, "scheduler", s)
  }
  i += 1
 }
 emit setField(r, "scheduler", s)
}
func schedulerReport(s, id, next, result) {
 let i = schedulerFind(s, id)
 if i < 0 { emit s }
 let t = getField(s, "task" + i)
 let old = getField(t, "state")
 if old >= 3 { emit s }
 if old == 1 && (next == 0 || next == 2 || next == 3 || next == 4) || old == 2 && next == 0 {
  t = setField(t, "state", next)
  t = setField(t, "result", result)
  emit setField(s, "task" + i, t)
 }
 emit s
}
// Cancel entire subtree, including descendants of terminal but unreaped tasks.
func schedulerCancel(s, id) {
 if schedulerFind(s, id) < 0 { emit s }
 let i = 0
 while i < getField(s, "capacity") {
  let t = getField(s, "task" + i)
  if t != "" {
   let ancestor = toInt(getField(t, "id"))
   let depth = 0
   while ancestor != 0 && depth < getField(s, "capacity") {
    if ancestor == id {
     if getField(t, "state") < 3 {
      t = setField(t, "state", 5)
      s = setField(s, "task" + i, t)
     }
     ancestor = 0
    } else {
     let j = schedulerFind(s, ancestor)
     if j < 0 { ancestor = 0 } else { ancestor = toInt(getField(getField(s, "task" + j), "parent")) }
    }
    depth += 1
   }
  }
  i += 1
 }
 emit s
}
func schedulerReap(s, id) {
 let i = schedulerFind(s, id)
 if i < 0 { emit s }
 if getField(getField(s, "task" + i), "state") < 3 { emit s }
 let j = 0
 while j < getField(s, "capacity") {
  let t = getField(s, "task" + j)
  if t != "" && getField(t, "parent") == id { emit s }
  j += 1
 }
 s = setField(s, "task" + i, "")
 emit setField(s, "count", toInt(getField(s, "count")) - 1)
}

func schedulerHasLiveChild(s, id) {
 let i = 0
 while i < getField(s, "capacity") {
  let t = getField(s, "task" + i)
  if t != "" && getField(t, "parent") == id && getField(t, "state") < 3 { emit 1 }
  i += 1
 }
 emit 0
}
// Strict structured completion requires all children to be reaped, including terminal children.
func schedulerFinishChecked(s, id, result) {
 let r = structNew()
 r = setField(r, "scheduler", s)
 let slot = schedulerFind(s, id)
 if slot < 0 { emit setField(r, "status", "invalid") }
 if getField(getField(s, "task" + slot), "state") != 1 { emit setField(r, "status", "invalid") }
 let i = 0
 while i < getField(s, "capacity") {
  let t = getField(s, "task" + i)
  if t != "" && getField(t, "parent") == id { emit setField(r, "status", "join-required") }
  i += 1
 }
 r = setField(r, "scheduler", schedulerReport(s, id, 3, result))
 emit setField(r, "status", "ok")
}
