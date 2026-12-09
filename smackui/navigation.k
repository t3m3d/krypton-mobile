module mobile_navigation
func navNew(root) {
 if root == "" { emit "" }
 let n = structNew()
 n = setField(n, "count", 1)
 emit setField(n, "route0", root)
}
func navPush(n, route) {
 let count = toInt(getField(n, "count"))
 if count >= 32 || route == "" { emit n }
 n = setField(n, "route" + count, route)
 emit setField(n, "count", count + 1)
}
func navPop(n) {
 let count = toInt(getField(n, "count"))
 if count <= 1 { emit n }
 n = setField(n, "route" + (count - 1), "")
 emit setField(n, "count", count - 1)
}
func navCurrent(n) { emit getField(n, "route" + (toInt(getField(n, "count")) - 1)) }
