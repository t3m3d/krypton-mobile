// Fixed-step axis-aligned collision and bounded kinematics, integer units.
module mobile_physics
func bodyNew(x, y, w, h) {
 if w <= 0 || h <= 0 || w > 100000 || h > 100000 { emit "" }
 if x < -100000 || x > 100000 || y < -100000 || y > 100000 { emit "" }
 let b = structNew()
 b = setField(b, "x", x)
 b = setField(b, "y", y)
 b = setField(b, "w", w)
 b = setField(b, "h", h)
 b = setField(b, "vx", 0)
 b = setField(b, "rx", 0)
 b = setField(b, "ry", 0)
 emit setField(b, "vy", 0)
}
func physicsClamp(v, lo, hi) { if v < lo { emit lo } if v > hi { emit hi } emit v }
func bodyVelocity(b, vx, vy) {
 b = setField(b, "vx", physicsClamp(vx, -100000, 100000))
 emit setField(b, "vy", physicsClamp(vy, -100000, 100000))
}
func bodyStep(b, ms) {
 let dt = physicsClamp(ms, 0, 32)
 let nx = toInt(getField(b, "vx")) * dt + toInt(getField(b, "rx"))
 let ny = toInt(getField(b, "vy")) * dt + toInt(getField(b, "ry"))
 let dx = physicsTruncMilli(nx)
 let dy = physicsTruncMilli(ny)
 let x = toInt(getField(b, "x")) + dx
 let y = toInt(getField(b, "y")) + dy
 let rx = nx - dx * 1000
 let ry = ny - dy * 1000
 if x > 100000 || x < -100000 || (x == 100000 && rx > 0) || (x == -100000 && rx < 0) { rx = 0 }
 if y > 100000 || y < -100000 || (y == 100000 && ry > 0) || (y == -100000 && ry < 0) { ry = 0 }
 b = setField(b, "rx", rx)
 b = setField(b, "ry", ry)
 b = setField(b, "x", physicsClamp(x, -100000, 100000))
 emit setField(b, "y", physicsClamp(y, -100000, 100000))
}
func bodyOverlap(a, b) {
 if toInt(getField(a, "x")) + toInt(getField(a, "w")) <= toInt(getField(b, "x")) { emit 0 }
 if toInt(getField(b, "x")) + toInt(getField(b, "w")) <= toInt(getField(a, "x")) { emit 0 }
 if toInt(getField(a, "y")) + toInt(getField(a, "h")) <= toInt(getField(b, "y")) { emit 0 }
 if toInt(getField(b, "y")) + toInt(getField(b, "h")) <= toInt(getField(a, "y")) { emit 0 }
 emit 1
}
func gameClockNew() {
 let c = structNew()
 c = setField(c, "remaining", 0)
 emit setField(c, "steps", 0)
}
func gameClockAdvance(c, ms) {
 let total = toInt(getField(c, "remaining")) + physicsClamp(ms, 0, 64)
 let steps = (total - total % 8) / 8
 c = setField(c, "remaining", total % 8)
 emit setField(c, "steps", steps)
}

func physicsTruncMilli(value) {
 if value < 0 { emit 0 - ((0 - value) / 1000) }
 emit value / 1000
}
// Discrete collision resolution on one axis, not continuous collision detection.
// Move only the dynamic body; caller must use fixed steps and static obstacles.
func bodyResolveStatic(a, b, axisName) {
 if bodyOverlap(a, b) == 0 { emit a }
 if axisName == "x" {
  let v = toInt(getField(a, "vx"))
  if v > 0 { a = setField(a, "x", physicsClamp(toInt(getField(b, "x")) - toInt(getField(a, "w")), -100000, 100000)) }
  if v < 0 { a = setField(a, "x", physicsClamp(toInt(getField(b, "x")) + toInt(getField(b, "w")), -100000, 100000)) }
  if v == 0 { emit a }
  a = setField(a, "rx", 0)
  emit setField(a, "vx", 0)
 }
 if axisName == "y" {
  let v = toInt(getField(a, "vy"))
  if v > 0 { a = setField(a, "y", physicsClamp(toInt(getField(b, "y")) - toInt(getField(a, "h")), -100000, 100000)) }
  if v < 0 { a = setField(a, "y", physicsClamp(toInt(getField(b, "y")) + toInt(getField(b, "h")), -100000, 100000)) }
  if v == 0 { emit a }
  a = setField(a, "ry", 0)
  emit setField(a, "vy", 0)
 }
 emit a
}
