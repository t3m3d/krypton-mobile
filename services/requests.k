// Fail-closed permission/request model, not an OS permission implementation.
module mobile_services
func serviceRequest(id, service, permissionState) {
 if id <= 0 || service == "" { emit "" }
 let r = structNew()
 r = setField(r, "id", id)
 r = setField(r, "service", service)
 r = setField(r, "result", "")
 if permissionState != "granted" { emit setField(r, "state", "denied") }
 emit setField(r, "state", "pending")
}
func serviceComplete(r, id, status, result) {
 if getField(r, "id") != id || getField(r, "state") != "pending" { emit r }
 if status != "ok" && status != "error" && status != "cancelled" { emit r }
 if status != "ok" { result = "" }
 r = setField(r, "result", result)
 emit setField(r, "state", status)
}
