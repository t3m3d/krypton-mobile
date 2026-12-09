// Fixed-capacity deterministic CPU particle state. Rendering is a separate host action.
module mobile_particles
func particlePoolNew(capacity) {
 if capacity < 1 || capacity > 256 { emit "" }
 let pool = structNew()
 pool = setField(pool, "capacity", capacity)
 let i = 0
 while i < capacity { pool = setField(pool, "particle" + i, "") i += 1 }
 emit pool
}
func particleSpawn(pool, x, y, vx, vy, lifetimeMs) {
 if pool == "" || lifetimeMs < 1 || lifetimeMs > 60000 { emit pool }
 let body = bodyNew(x, y, 1, 1)
 if body == "" { emit pool }
 let i = 0
 while i < getField(pool, "capacity") {
  if getField(pool, "particle" + i) == "" {
   let particle = structNew()
   particle = setField(particle, "body", bodyVelocity(body, vx, vy))
   particle = setField(particle, "remaining", lifetimeMs)
   emit setField(pool, "particle" + i, particle)
  }
  i += 1
 }
 emit pool
}
func particleStep(pool, ms) {
 let dt = physicsClamp(ms, 0, 32)
 let i = 0
 while i < getField(pool, "capacity") {
  let particle = getField(pool, "particle" + i)
  if particle != "" {
   let remaining = toInt(getField(particle, "remaining")) - dt
   if remaining <= 0 { pool = setField(pool, "particle" + i, "") }
   else {
    particle = setField(particle, "remaining", remaining)
    particle = setField(particle, "body", bodyStep(getField(particle, "body"), dt))
    pool = setField(pool, "particle" + i, particle)
   }
  }
  i += 1
 }
 emit pool
}
