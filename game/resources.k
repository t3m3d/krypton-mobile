// Explicit GPU resource retirement state; actual release is a backend operation.
module mobile_resources
func gpuResource(id, typeName) {
 if id <= 0 { emit "" }
 let r = structNew()
 r = setField(r, "id", id)
 r = setField(r, "type", typeName)
 r = setField(r, "state", 0)
 emit setField(r, "lastFence", 0)
}
func gpuUse(r, fence) {
 if getField(r, "state") != 0 || fence < getField(r, "lastFence") { emit r }
 emit setField(r, "lastFence", fence)
}
func gpuRetire(r) {
 if getField(r, "state") != 0 { emit r }
 emit setField(r, "state", 1)
}
func gpuMayRelease(r, completedFence) {
 if getField(r, "state") == 1 && completedFence >= getField(r, "lastFence") { emit 1 }
 emit 0
}
func gpuReleased(r, completedFence) {
 if gpuMayRelease(r, completedFence) == 0 { emit r }
 emit setField(r, "state", 2)
}
