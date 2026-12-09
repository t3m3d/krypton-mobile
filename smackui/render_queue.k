// Ordered frame commands. Backend owns command execution; no native GPU calls here.
module mobile_render_queue
func renderQueueNew(capacity) {
 if capacity < 1 || capacity > 1024 { emit "" }
 let q = structNew()
 q = setField(q, "capacity", capacity)
 q = setField(q, "count", 0)
 q = setField(q, "sealed", 0)
 emit setField(q, "failed", 0)
}
func renderCommand(kind, x, y, width, height, resource) {
 if x < -100000 || x > 100000 || y < -100000 || y > 100000 { emit "" }
 if width <= 0 || height <= 0 || width > 100000 || height > 100000 { emit "" }
 if kind != "rect" && kind != "sprite" && kind != "glass" && kind != "text" { emit "" }
 let c = structNew()
 c = setField(c, "kind", kind)
 c = setField(c, "x", x)
 c = setField(c, "y", y)
 c = setField(c, "width", width)
 c = setField(c, "height", height)
 emit setField(c, "resource", resource)
}
func renderPush(q, command) {
 if getField(q, "sealed") == 1 { emit q }
 let n = toInt(getField(q, "count"))
 if command == "" || n >= getField(q, "capacity") { emit setField(q, "failed", 1) }
 q = setField(q, "cmd" + n, command)
 emit setField(q, "count", n + 1)
}
func renderSeal(q) { emit setField(q, "sealed", 1) }
func renderReady(q) {
 if q != "" && getField(q, "sealed") == 1 && getField(q, "failed") == 0 { emit 1 }
 emit 0
}
