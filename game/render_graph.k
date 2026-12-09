// Bounded ordered passes: explicit input and output IDs, one writer per resource.
// Resource IDs are logical, not native handles. Host must still insert GPU barriers.
module mobile_render_graph
func graphNew() {
 let g = structNew()
 g = setField(g, "count", 0)
 g = setField(g, "sealed", 0)
 emit setField(g, "failed", 0)
}
func graphImport(g, id) {
 if getField(g, "sealed") == 1 { emit g }
 if id < 1 || id > 64 || hasField(g, "resource" + id) == 1 { emit setField(g, "failed", 1) }
 emit setField(g, "resource" + id, "imported")
}
// Two optional read dependencies (0=none), one unique write target.
func graphPass(g, passName, readA, readB, writeId) {
 if getField(g, "sealed") == 1 { emit g }
 let n = toInt(getField(g, "count"))
 if n >= 32 || passName == "" || writeId < 1 || writeId > 64 || readA < 0 || readA > 64 || readB < 0 || readB > 64 { emit setField(g, "failed", 1) }
 if readA == writeId || readB == writeId || hasField(g, "resource" + writeId) == 1 { emit setField(g, "failed", 1) }
 if readA != 0 && hasField(g, "resource" + readA) == 0 { emit setField(g, "failed", 1) }
 if readB != 0 && hasField(g, "resource" + readB) == 0 { emit setField(g, "failed", 1) }
 let passBox = structNew()
 passBox = setField(passBox, "name", passName)
 passBox = setField(passBox, "readA", readA)
 passBox = setField(passBox, "readB", readB)
 passBox = setField(passBox, "write", writeId)
 g = setField(g, "pass" + n, passBox)
 g = setField(g, "resource" + writeId, "written")
 emit setField(g, "count", n + 1)
}
func graphSeal(g, finalId) {
 if getField(g, "sealed") == 1 { emit g }
 if finalId < 1 || finalId > 64 || getField(g, "resource" + finalId) != "written" { g = setField(g, "failed", 1) }
 g = setField(g, "final", finalId)
 emit setField(g, "sealed", 1)
}
func graphReady(g) {
 if getField(g, "sealed") == 1 && getField(g, "failed") == 0 { emit 1 }
 emit 0
}
