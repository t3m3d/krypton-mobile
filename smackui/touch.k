// Up to 10 simultaneous host-assigned pointer IDs. Each contact has an owner.
module mobile_touch
func touchNew() {
 let t = structNew()
 let i = 0
 while i < 10 {
  t = setField(t, "contact" + i, "")
  i += 1
 }
 emit setField(t, "count", 0)
}
func touchFind(t, id) {
 let i = 0
 while i < 10 {
  let c = getField(t, "contact" + i)
  if c != "" && getField(c, "id") == id { emit i }
  i += 1
 }
 emit -1
}
func touchDown(t, id, x, y, owner) {
 if id < 0 || owner == "" || touchFind(t, id) >= 0 { emit t }
 let i = 0
 while i < 10 {
  if getField(t, "contact" + i) == "" {
   let c = structNew()
   c = setField(c, "id", id)
   c = setField(c, "owner", owner)
   c = setField(c, "startX", x)
   c = setField(c, "startY", y)
   c = setField(c, "x", x)
   c = setField(c, "y", y)
   t = setField(t, "contact" + i, c)
   emit setField(t, "count", toInt(getField(t, "count")) + 1)
  }
  i += 1
 }
 emit t
}
func touchMove(t, id, x, y) {
 let i = touchFind(t, id)
 if i < 0 { emit t }
 let c = getField(t, "contact" + i)
 c = setField(c, "x", x)
 c = setField(c, "y", y)
 emit setField(t, "contact" + i, c)
}
func touchUp(t, id) {
 let i = touchFind(t, id)
 if i < 0 { emit t }
 t = setField(t, "contact" + i, "")
 emit setField(t, "count", toInt(getField(t, "count")) - 1)
}
func touchCancelAll(t) { emit touchNew() }
// Manhattan distance avoids square-root and overflow; logical coordinate range +/- 10000.
func touchDistance(ax, ay, bx, by) {
 if ax < -10000 || ax > 10000 || ay < -10000 || ay > 10000 { emit -1 }
 if bx < -10000 || bx > 10000 || by < -10000 || by > 10000 { emit -1 }
 let dx = ax - bx
 let dy = ay - by
 if dx < 0 { dx = 0 - dx }
 if dy < 0 { dy = 0 - dy }
 emit dx + dy
}
func touchPinch(t, first, second) {
 if first == second { emit -1 }
 let a = touchFind(t, first)
 let b = touchFind(t, second)
 if a < 0 || b < 0 { emit -1 }
 let c = getField(t, "contact" + a)
 let d = getField(t, "contact" + b)
 if getField(c, "owner") != getField(d, "owner") { emit -1 }
 let start = touchDistance(toInt(getField(c, "startX")), toInt(getField(c, "startY")), toInt(getField(d, "startX")), toInt(getField(d, "startY")))
 let now = touchDistance(toInt(getField(c, "x")), toInt(getField(c, "y")), toInt(getField(d, "x")), toInt(getField(d, "y")))
 if start <= 0 || now < 0 { emit -1 }
 emit now * 1000 / start
}
