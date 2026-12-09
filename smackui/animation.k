// Integer spring. Position in milli-units, time in ms, velocity in milli-units/s.
// Input positions limited to +/- 100000; velocity bounded to +/- 500000.
module mobile_animation
func springClamp(v, lo, hi) {
 if v < lo { emit lo }
 if v > hi { emit hi }
 emit v
}
func springNew(value, target) {
 let s = structNew()
 s = setField(s, "value", springClamp(value, -100000, 100000))
 s = setField(s, "target", springClamp(target, -100000, 100000))
 emit setField(s, "velocity", 0)
}
func springTarget(s, target) { emit setField(s, "target", springClamp(target, -100000, 100000)) }
func springStep(s, dt, reduced) {
 if reduced == 1 {
  s = setField(s, "value", getField(s, "target"))
  emit setField(s, "velocity", 0)
 }
 let remaining = springClamp(dt, 0, 64)
 while remaining > 0 {
  let h = springClamp(remaining, 1, 4)
  let x = toInt(getField(s, "value"))
  let v = toInt(getField(s, "velocity"))
  let delta = toInt(getField(s, "target")) - x
  v = springClamp(v + (180 * delta - 24 * v) * h / 1000, -500000, 500000)
  x = springClamp(x + v * h / 1000, -100000, 100000)
  if delta >= -8 && delta <= 8 && v >= -250 && v <= 250 {
   x = toInt(getField(s, "target"))
   v = 0
  }
  s = setField(s, "velocity", v)
  s = setField(s, "value", x)
  remaining -= h
 }
 emit s
}
