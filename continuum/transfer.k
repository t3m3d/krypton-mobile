// Logical transfer envelope, not encryption, authentication or transport.
// Host must verify signature/AEAD, identity, expiry, consent and freshness BEFORE calling accept.
module continuum_transfer
func kcTokenValid(tokenText) {
 if len(tokenText) < 1 || len(tokenText) > 64 { emit 0 }
 let i = 0
 while i < len(tokenText) {
  let c = charCode(substring(tokenText, i, i + 1))
  if (c < 48 || c > 57) && (c < 65 || c > 90) && (c < 97 || c > 122) && c != 45 && c != 46 && c != 95 { emit 0 }
  i += 1
 }
 emit 1
}
func kcTransferEnvelope(appId, buildId, snapshot) {
 if kcTokenValid(appId) == 0 || kcTokenValid(buildId) == 0 || kcStateValid(snapshot) == 0 { emit "" }
 let e = structNew()
 e = setField(e, "version", 1)
 e = setField(e, "app", appId)
 e = setField(e, "build", buildId)
 emit setField(e, "snapshot", snapshot)
}
// verified is a trusted host decision, NOT a field read from the envelope or a cryptographic check.
// lastSequence is durable per trusted stream identity and schema, stored by host (initial -1).
func kcTransferAccept(e, appId, buildId, schema, lastSequence, verified) {
 if verified != 1 || e == "" || getField(e, "version") != 1 { emit "" }
 if kcTokenValid(appId) == 0 || kcTokenValid(buildId) == 0 || kcInteger(lastSequence, -1, 1000000000) == 0 { emit "" }
 if getField(e, "app") != appId || getField(e, "build") != buildId { emit "" }
 let state = kcRestore(getField(e, "snapshot"), schema)
 if state == "" || toInt(split(state, 2)) <= lastSequence { emit "" }
 emit state
}
