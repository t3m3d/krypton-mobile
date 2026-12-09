// Revision-based preview invalidation; no compiler or device transport.
module mobile_preview_state
func previewNew() {
 let p = structNew()
 p = setField(p, "revision", 0)
 p = setField(p, "rendered", -1)
 emit setField(p, "status", "dirty")
}
func previewInvalidate(p) {
 if getField(p, "revision") >= 1000000000 { emit setField(p, "status", "exhausted") }
 p = setField(p, "revision", toInt(getField(p, "revision")) + 1)
 emit setField(p, "status", "dirty")
}
func previewCommit(p, rev, success) {
 if getField(p, "revision") != rev || getField(p, "status") == "exhausted" { emit p }
 if success != 0 && success != 1 { emit p }
 if success == 0 { emit setField(p, "status", "error") }
 p = setField(p, "rendered", rev)
 emit setField(p, "status", "ready")
}
