// Session-scoped request correlation. Host performs consent and all native I/O.
module mobile_service_session
func serviceSessionNew(generation) {
 if generation < 1 || generation > 1000000000 { emit "" }
 let s = structNew()
 s = setField(s, "generation", generation)
 s = setField(s, "nextId", 1)
 emit setField(s, "active", 1)
}
func serviceSessionIssue(s, serviceName, consent, deadline) {
 let r = structNew()
 r = setField(r, "session", s)
 r = setField(r, "request", "")
 if s == "" || getField(s, "active") != 1 || deadline < 0 || deadline > 1000000000 { emit r }
 let id = toInt(getField(s, "nextId"))
 if id >= 1000000000 { emit r }
 let req = serviceRequest(id, serviceName, consent)
 if req == "" { emit r }
 req = setField(req, "generation", getField(s, "generation"))
 req = setField(req, "deadline", deadline)
 s = setField(s, "nextId", id + 1)
 r = setField(r, "session", s)
 emit setField(r, "request", req)
}
func serviceSessionComplete(s, req, generation, id, nowMs, statusName, resultText) {
 if s == "" || req == "" || getField(req, "state") != "pending" { emit req }
 if generation != getField(req, "generation") || id != getField(req, "id") { emit req }
 if getField(s, "active") != 1 || generation != getField(s, "generation") { emit serviceComplete(req, id, "cancelled", "") }
 if nowMs < 0 || nowMs > 1000000000 { emit req }
 if nowMs >= getField(req, "deadline") { emit serviceComplete(req, id, "cancelled", "") }
 emit serviceComplete(req, id, statusName, resultText)
}
func serviceSessionClose(s) { emit setField(s, "active", 0) }
