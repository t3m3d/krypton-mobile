// Parent-before-child semantic tree; stable IDs and duplicate rejection.
module mobile_semantics
func semanticTreeNew(capacity) {
 if capacity < 1 || capacity > 512 { emit "" }
 let s = structNew()
 s = setField(s, "capacity", capacity)
 s = setField(s, "focus", 0)
 emit setField(s, "count", 0)
}
func semanticFind(s, id) {
 let i = 0
 while i < getField(s, "count") {
  if getField(getField(s, "node" + i), "id") == id { emit i }
  i += 1
 }
 emit -1
}
func semanticAdd(s, id, parent, role, label, enabled) {
 let count = toInt(getField(s, "count"))
 if count >= getField(s, "capacity") || id <= 0 || semanticFind(s, id) >= 0 { emit s }
 if parent == 0 && count != 0 { emit s }
 if parent != 0 && semanticFind(s, parent) < 0 { emit s }
 let n = structNew()
 n = setField(n, "id", id)
 n = setField(n, "parent", parent)
 n = setField(n, "role", role)
 n = setField(n, "label", label)
 n = setField(n, "enabled", enabled)
 s = setField(s, "node" + count, n)
 emit setField(s, "count", count + 1)
}
func semanticFocus(s, id) {
 let i = semanticFind(s, id)
 if i < 0 { emit s }
 let n = getField(s, "node" + i)
 if getField(n, "enabled") != 1 || getField(n, "role") == "group" { emit s }
 emit setField(s, "focus", id)
}

func semanticSetBounds(s, id, x, y, w, h) {
 let i = semanticFind(s, id)
 if i < 0 || x < -10000 || x > 10000 || y < -10000 || y > 10000 || w < 1 || w > 10000 || h < 1 || h > 10000 { emit s }
 let n = getField(s, "node" + i)
 n = setField(n, "bounds", adaptivePane(x, y, w, h))
 emit setField(s, "node" + i, n)
}
func semanticHit(s, x, y) {
 let i = toInt(getField(s, "count")) - 1
 while i >= 0 {
  let n = getField(s, "node" + i)
  let b = getField(n, "bounds")
  if b != "" && getField(n, "enabled") == 1 && getField(n, "role") != "group" {
   let bx = toInt(getField(b, "x"))
   let by = toInt(getField(b, "y"))
   if x >= bx && y >= by && x < bx + toInt(getField(b, "width")) && y < by + toInt(getField(b, "height")) { emit getField(n, "id") }
  }
  i -= 1
 }
 emit 0
}
