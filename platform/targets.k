// Target descriptions only; compiler target support must be separately detected.
module mobile_targets
func mobileTarget(os) {
 let t = structNew()
 t = setField(t, "arch", "aarch64")
 t = setField(t, "emitterVerified", 0)
 if os == "android" {
  t = setField(t, "format", "ELF64")
  t = setField(t, "abi", "AAPCS64")
  t = setField(t, "output", "ET_DYN")
  t = setField(t, "package", "AAB/APK")
  t = setField(t, "host", "NativeActivity/JNI")
  emit setField(t, "gpu", "Vulkan")
 }
 if os == "ios" || os == "ios-simulator" {
  t = setField(t, "format", "Mach-O64")
  t = setField(t, "abi", "Darwin-arm64")
  t = setField(t, "output", "MH_EXECUTE")
  t = setField(t, "package", "app/IPA")
  t = setField(t, "host", "UIKit")
  t = setField(t, "platform", os)
  emit setField(t, "gpu", "Metal")
 }
 emit ""
}
