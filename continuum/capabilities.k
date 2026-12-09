// Runtime policy draft; cannot enforce compiler effects or OS sandboxing.
module continuum_capabilities
func kcEffectKnown(effectName) {
 if effectName == "network.read" || effectName == "storage.read" || effectName == "sensor.read" || effectName == "clock.read" { emit 1 }
 if effectName == "network.write" || effectName == "storage.write" || effectName == "payment" || effectName == "notification" { emit 1 }
 emit 0
}
func kcPolicyNew() {
 let p = structNew()
 emit setField(p, "version", 1)
}
func kcPolicySet(p, effectName, allowed) {
 if kcEffectKnown(effectName) == 0 || kcInteger(allowed, 0, 1) == 0 { emit "" }
 emit setField(p, effectName, allowed)
}
// Only a host-review decision is returned; this never executes an effect.
// Pure/replay deny external I/O, even when previously granted.
func kcEffectDecision(p, mode, effectName, osConsent) {
 if mode != "live" || kcEffectKnown(effectName) == 0 { emit "deny" }
 if getField(p, "version") != 1 || hasField(p, effectName) == 0 { emit "deny" }
 if getField(p, effectName) != 1 || osConsent != "granted" { emit "deny" }
 emit "host-review"
}
