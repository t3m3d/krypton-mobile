module mobile_controls
func controlNew(id, kind, label) {
 if id <= 0 || label == "" { emit "" }
 if kind != "button" && kind != "toggle" && kind != "slider" { emit "" }
 let c = structNew()
 c = setField(c, "id", id)
 c = setField(c, "kind", kind)
 c = setField(c, "label", label)
 c = setField(c, "enabled", 1)
 c = setField(c, "value", 0)
 emit setField(c, "activation", 0)
}
func controlEnabled(c, enabled) {
 if enabled != 0 && enabled != 1 { emit c }
 emit setField(c, "enabled", enabled)
}
func controlActivate(c) {
 if getField(c, "enabled") != 1 || getField(c, "kind") == "slider" { emit c }
 if getField(c, "activation") >= 1000000000 { emit c }
 c = setField(c, "activation", toInt(getField(c, "activation")) + 1)
 if getField(c, "kind") == "toggle" { emit setField(c, "value", 1 - toInt(getField(c, "value"))) }
 emit c
}
func controlSetSlider(c, value) {
 if getField(c, "enabled") != 1 || getField(c, "kind") != "slider" { emit c }
 if value < 0 { value = 0 }
 if value > 1000 { value = 1000 }
 emit setField(c, "value", value)
}
