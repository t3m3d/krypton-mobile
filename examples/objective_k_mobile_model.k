// Entry-source declaration matching upstream Objective-K K-owned model syntax.
// Desktop macOS compile probe only until mobile compiler/runtime support exists.
objk object MobileFrameModel {
 method frameCount() -> int = mobileFrameCount
}
func mobileFrameCount(runtime, self) {
 emit okKGet(runtime, self, "frames")
}
just run {
 let model = okKNew(__objkRuntime, MobileFrameModel)
 doKSet(__objkRuntime, model, "frames", 120)
 if okKSend(__objkRuntime, model, "frameCount") != 120 {
  print("objective-k-mobile-model-fail")
  doKRelease(__objkRuntime, model)
  exit("1")
 }
 doKRelease(__objkRuntime, model)
 print("objective-k-mobile-model-ok")
}
