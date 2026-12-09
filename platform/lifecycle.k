// Platform-neutral lifecycle and surface generation, host dispatch required.
module mobile_lifecycle
func lifecycleNew() {
 let s = structNew()
 s = setField(s, "state", "created")
 s = setField(s, "surface", 0)
 s = setField(s, "activation", 0)
 emit setField(s, "generation", 0)
}
func lifecycleEvent(s, event) {
 let state = getField(s, "state")
 if state == "destroyed" { emit s }
 if event == "destroy" {
  s = setField(s, "surface", 0)
  emit setField(s, "state", "destroyed")
 }
 if event == "resume" && (state == "created" || state == "paused") {
  if getField(s, "activation") >= 1000000000 { emit s }
  s = setField(s, "activation", toInt(getField(s, "activation")) + 1)
  emit setField(s, "state", "active")
 }
 if event == "pause" && state == "active" { emit setField(s, "state", "paused") }
 if event == "surfaceLost" { emit setField(s, "surface", 0) }
 if event == "surfaceReady" && getField(s, "generation") < 1000000000 {
  s = setField(s, "generation", toInt(getField(s, "generation")) + 1)
  emit setField(s, "surface", 1)
 }
 emit s
}
func lifecycleCanRender(s) {
 if getField(s, "state") == "active" && getField(s, "surface") == 1 { emit 1 }
 emit 0
}

// Native hosts keep the generation returned by surfaceReady and attach it to callbacks.
func lifecycleSurfaceLost(s, generation) {
 if generation != getField(s, "generation") { emit s }
 emit lifecycleEvent(s, "surfaceLost")
}
func lifecycleFrameAllowed(s, generation) {
 if generation != getField(s, "generation") { emit 0 }
 emit lifecycleCanRender(s)
}
