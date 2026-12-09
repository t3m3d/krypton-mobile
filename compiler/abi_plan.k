// AAPCS64 register assignment planning for scalar integer/pointer args only.
// Not a binary emitter. FP/HFA, variadic, ObjC special ABI are rejected upstream.
module mobile_abi_plan
func scalarCallPlan(count) {
 if count < 0 || count > 64 { emit "" }
 let p = structNew()
 let stack = 0
 let i = 0
 while i < count {
  let a = structNew()
  if i < 8 {
   a = setField(a, "kind", "register")
   a = setField(a, "index", i)
  } else {
   a = setField(a, "kind", "stack")
   a = setField(a, "offset", stack)
   stack += 8
  }
  p = setField(p, "arg" + i, a)
  i += 1
 }
 if stack % 16 != 0 { stack += 8 }
 p = setField(p, "count", count)
 emit setField(p, "stackBytes", stack)
}
