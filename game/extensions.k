// Static registry of trusted adapter descriptors. Never loads executable code.
module mobile_extensions
func extensionRegistry() {
 let r = structNew()
 emit setField(r, "count", 0)
}
func extensionFind(r, name) {
 let i = 0
 while i < getField(r, "count") {
  let e = getField(r, "entry" + i)
  if getField(e, "name") == name { emit e }
  i += 1
 }
 emit ""
}
func extensionRegister(r, name, version, available, permissionRequired) {
 if (available != 0 && available != 1) || (permissionRequired != 0 && permissionRequired != 1) { emit r }
 if name == "" || version < 1 || getField(r, "count") >= 64 || extensionFind(r, name) != "" { emit r }
 let n = toInt(getField(r, "count"))
 let e = structNew()
 e = setField(e, "name", name)
 e = setField(e, "version", version)
 e = setField(e, "available", available)
 e = setField(e, "permissionRequired", permissionRequired)
 r = setField(r, "entry" + n, e)
 emit setField(r, "count", n + 1)
}
func extensionCanRequest(r, name, minVersion, permissionState) {
 let e = extensionFind(r, name)
 if e == "" { emit 0 }
 if getField(e, "version") < minVersion || getField(e, "available") != 1 { emit 0 }
 if getField(e, "permissionRequired") == 1 && permissionState != "granted" { emit 0 }
 emit 1
}
