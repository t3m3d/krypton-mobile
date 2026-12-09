// Standalone semantic contract helpers; no parser/AST wiring or inference yet.
module mobile_types
func mobileType(name, nullable) {
 if name == "" || (nullable != 0 && nullable != 1) { emit "" }
 let t = structNew()
 t = setField(t, "name", name)
 emit setField(t, "nullable", nullable)
}
func mobileAssignable(dst, src) {
 if dst == "" || src == "" { emit 0 }
 if getField(src, "name") == "Null" { emit getField(dst, "nullable") }
 if getField(dst, "name") != getField(src, "name") { emit 0 }
 if getField(src, "nullable") == 1 && getField(dst, "nullable") == 0 { emit 0 }
 emit 1
}
func mobileNonNull(t) { emit setField(t, "nullable", 0) }
func mobileSignature(ret, arity) {
 if ret == "" || arity < 0 || arity > 32 { emit "" }
 let s = structNew()
 s = setField(s, "arity", arity)
 emit setField(s, "return", ret)
}
func mobileParameter(s, pos, ty) {
 if pos < 0 || pos >= getField(s, "arity") { emit s }
 emit setField(s, "param" + pos, ty)
}
func mobileCheckCall(signature, arguments, arity) {
 if signature == "" || arity != getField(signature, "arity") { emit 0 }
 let i = 0
 while i < arity {
  let dst = getField(signature, "param" + i)
  let src = getField(arguments, "param" + i)
  if dst == "" || src == "" || mobileAssignable(dst, src) == 0 { emit 0 }
  i += 1
 }
 emit 1
}
