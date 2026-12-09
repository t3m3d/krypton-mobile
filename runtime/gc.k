// Experimental bounded explicit-root graph collector. Not the compiler heap.
module mobile_gc
func mgcNew(capacity) {
 if capacity < 1 || capacity > 1024 { emit "" }
 let g = structNew()
 g = setField(g, "capacity", capacity)
 g = setField(g, "phase", 0)
 g = setField(g, "cursor", 0)
 g = setField(g, "epoch", 0)
 g = setField(g, "changed", 0)
 let i = 1
 while i <= capacity {
  let s = structNew()
  s = setField(s, "generation", 1)
  s = setField(s, "used", 0)
  g = setField(g, "slot" + i, s)
  i += 1
 }
 emit g
}
func mgcLookup(g, ref) {
 if g == "" || ref <= 0 || ref > 2048000000 { emit "" }
 let i = ref % 2048
 if i < 1 || i > getField(g, "capacity") { emit "" }
 let s = getField(g, "slot" + i)
 if getField(s, "used") == 0 || getField(s, "generation") != (ref - i) / 2048 { emit "" }
 emit s
}
func mgcAlloc(g) {
 if getField(g, "phase") == 2 {
  let blocked = structNew()
  blocked = setField(blocked, "heap", g)
  emit setField(blocked, "ref", 0)
 }
 let i = 1
 let ref = 0
 while i <= getField(g, "capacity") && ref == 0 {
  let s = getField(g, "slot" + i)
  if getField(s, "used") == 0 && getField(s, "generation") < 1000000 {
   s = setField(s, "used", 1)
   s = setField(s, "roots", 1)
   s = setField(s, "leases", 0)
   s = setField(s, "mark", getField(g, "epoch"))
   let e = 0
   while e < 8 {
    s = setField(s, "edge" + e, 0)
    e += 1
   }
   g = setField(g, "slot" + i, s)
   ref = toInt(getField(s, "generation")) * 2048 + i
   if getField(g, "phase") == 1 { g = setField(g, "changed", 1) }
  }
  i += 1
 }
 let r = structNew()
 r = setField(r, "heap", g)
 emit setField(r, "ref", ref)
}
func mgcRoot(g, ref, rooted) {
 let s = mgcLookup(g, ref)
 if s == "" || getField(g, "phase") == 2 { emit g }
 if rooted != 0 && rooted != 1 { emit g }
 s = setField(s, "roots", rooted)
 if rooted == 1 && getField(g, "phase") == 1 {
  s = setField(s, "mark", getField(g, "epoch"))
  g = setField(g, "changed", 1)
 }
 emit setField(g, "slot" + (ref % 2048), s)
}
func mgcEdgeAt(g, parent, index, child) {
 if index < 0 || index >= 8 { emit g }
 let s = mgcLookup(g, parent)
 if s == "" || getField(g, "phase") == 2 { emit g }
 if child != 0 && mgcLookup(g, child) == "" { emit g }
 s = setField(s, "edge" + index, child)
 g = setField(g, "slot" + (parent % 2048), s)
 if getField(g, "phase") == 1 && child != 0 {
  let c = mgcLookup(g, child)
  c = setField(c, "mark", getField(g, "epoch"))
  g = setField(g, "slot" + (child % 2048), c)
  g = setField(g, "changed", 1)
 }
 emit g
}
func mgcEdge(g, parent, child) { emit mgcEdgeAt(g, parent, 0, child) }
func mgcBegin(g) {
 if getField(g, "phase") != 0 { emit g }
 g = setField(g, "epoch", 1 - toInt(getField(g, "epoch")))
 g = setField(g, "cursor", 1)
 g = setField(g, "changed", 0)
 emit setField(g, "phase", 1)
}
func mgcStep(g, budget) {
 while budget > 0 && getField(g, "phase") != 0 {
  let i = toInt(getField(g, "cursor"))
  let phase = toInt(getField(g, "phase"))
  let epoch = getField(g, "epoch")
  if i > getField(g, "capacity") {
   g = setField(g, "cursor", 1)
   if phase == 1 {
    if getField(g, "changed") == 0 { g = setField(g, "phase", 2) }
    g = setField(g, "changed", 0)
   } else { g = setField(g, "phase", 0) }
  } else {
   let s = getField(g, "slot" + i)
   if getField(s, "used") == 1 {
    if phase == 1 {
     if (getField(s, "roots") == 1 || getField(s, "leases") > 0) && getField(s, "mark") != epoch {
      s = setField(s, "mark", epoch)
      g = setField(g, "slot" + i, s)
      g = setField(g, "changed", 1)
     }
     if getField(s, "mark") == epoch {
      let e = 0
      while e < 8 {
      let ref = toInt(getField(s, "edge" + e))
      let child = mgcLookup(g, ref)
      if child != "" && getField(child, "mark") != epoch {
       child = setField(child, "mark", epoch)
       g = setField(g, "slot" + (ref % 2048), child)
       g = setField(g, "changed", 1)
      }
      e += 1
      }
     }
    } else {
     if getField(s, "mark") != epoch {
      s = setField(s, "used", 0)
      s = setField(s, "generation", toInt(getField(s, "generation")) + 1)
      g = setField(g, "slot" + i, s)
     }
    }
   }
   g = setField(g, "cursor", i + 1)
  }
  budget -= 1
 }
 emit g
}

// Checked variants are mandatory for hosts: retry busy mutations after sweep.
func mgcMutation(heapBox, statusName) {
 let r = structNew()
 r = setField(r, "heap", heapBox)
 emit setField(r, "status", statusName)
}
func mgcSetRootChecked(g, ref, rooted) {
 if mgcLookup(g, ref) == "" || (rooted != 0 && rooted != 1) { emit mgcMutation(g, "invalid") }
 if getField(g, "phase") == 2 { emit mgcMutation(g, "busy") }
 emit mgcMutation(mgcRoot(g, ref, rooted), "ok")
}
func mgcSetEdgeChecked(g, parent, edgeIndex, child) {
 if edgeIndex < 0 || edgeIndex >= 8 || mgcLookup(g, parent) == "" { emit mgcMutation(g, "invalid") }
 if child != 0 && mgcLookup(g, child) == "" { emit mgcMutation(g, "invalid") }
 if getField(g, "phase") == 2 { emit mgcMutation(g, "busy") }
 emit mgcMutation(mgcEdgeAt(g, parent, edgeIndex, child), "ok")
}
// Independent root leases coexist with the legacy boolean root. Caller must pair acquisitions.
func mgcLease(g, ref, delta) {
 let s = mgcLookup(g, ref)
 if s == "" || (delta != 1 && delta != -1) { emit mgcMutation(g, "invalid") }
 if getField(g, "phase") == 2 { emit mgcMutation(g, "busy") }
 let count = toInt(getField(s, "leases")) + delta
 if count < 0 || count > 1024 { emit mgcMutation(g, "invalid") }
 s = setField(s, "leases", count)
 if delta == 1 && getField(g, "phase") == 1 {
  s = setField(s, "mark", getField(g, "epoch"))
  g = setField(g, "changed", 1)
 }
 g = setField(g, "slot" + (ref % 2048), s)
 emit mgcMutation(g, "ok")
}
func mgcStats(g) {
 let live = 0
 let rooted = 0
 let i = 1
 while i <= getField(g, "capacity") {
  let s = getField(g, "slot" + i)
  if getField(s, "used") == 1 {
   live += 1
   if getField(s, "roots") == 1 || getField(s, "leases") > 0 { rooted += 1 }
  }
  i += 1
 }
 let r = structNew()
 r = setField(r, "live", live)
 r = setField(r, "rooted", rooted)
 emit setField(r, "phase", getField(g, "phase"))
}
