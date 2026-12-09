// Opacity and refraction are permille integers; blur is logical pixels.
module mobile_material
func glassMaterial(dark, reducedTransparency) {
 let m = structNew()
 m = setField(m, "blurRadius", 24)
 m = setField(m, "refraction", 35)
 m = setField(m, "opacity", 720)
 m = setField(m, "dark", dark)
 if reducedTransparency == 1 {
  m = setField(m, "blurRadius", 0)
  m = setField(m, "refraction", 0)
  m = setField(m, "opacity", 1000)
 }
 emit m
}
func semanticNode(role, label, enabled) {
 let n = structNew()
 n = setField(n, "role", role)
 n = setField(n, "label", label)
 emit setField(n, "enabled", enabled)
}

// Safe policy: no backdrop capture if OS reports protected or unknown content.
// Caller must enforce this before creating any GPU pass/texture binding.
func glassForSurface(dark, reducedTransparency, backdropPermission, thermalLevel) {
 let m = glassMaterial(dark, reducedTransparency)
 if backdropPermission != "allowed" || reducedTransparency != 0 || thermalLevel < 0 || thermalLevel >= 3 {
  m = glassMaterial(dark, 1)
  emit setField(m, "capture", 0)
 }
 if thermalLevel == 2 { m = setField(m, "blurRadius", 8) }
 emit setField(m, "capture", 1)
}
