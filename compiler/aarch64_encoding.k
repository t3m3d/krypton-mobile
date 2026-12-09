// Little-endian 4-byte machine instructions in native Krypton buffers.
// Narrow encoding primitives only, not yet wired into compiler IR or relocation.
module mobile_aarch64_encoding
func arm64Bytes(b0, b1, b2, b3) {
 let b = bufNew(4)
 bufSetByte(b, 0, b0)
 bufSetByte(b, 1, b1)
 bufSetByte(b, 2, b2)
 bufSetByte(b, 3, b3)
 emit b
}
func arm64Nop() { emit arm64Bytes(31, 32, 3, 213) }
func arm64Ret() { emit arm64Bytes(192, 3, 95, 214) }
// B / BL imm26 displacement relative to instruction PC, in bytes.
func arm64Branch(delta, link) {
 if link != 0 && link != 1 { emit 0 }
 if delta % 4 != 0 || delta < -134217728 || delta > 134217724 { emit 0 }
 let imm = delta / 4
 if imm < 0 { imm += 67108864 }
 let hi = 20
 if link == 1 { hi = 148 }
 emit arm64Bytes(imm % 256, (imm / 256) % 256, (imm / 65536) % 256, hi + (imm / 16777216))
}
// MOVZ Xd, imm16, LSL #0. Narrow form; no x31/SP ambiguity exposed.
func arm64MoveImm(reg, imm) {
 if reg < 0 || reg > 30 || imm < 0 || imm > 65535 { emit 0 }
 let low = reg + (imm % 8) * 32
 let mid = (imm / 8) % 256
 let high = 128 + (imm / 2048)
 emit arm64Bytes(low, mid, high, 210)
}

// ADD/SUB Xd, Xn, #imm12, LSL #0. Register 31 intentionally excluded.
func arm64AddSubImm(dst, src, imm, subtract) {
 if dst < 0 || dst > 30 || src < 0 || src > 30 || imm < 0 || imm > 4095 { emit 0 }
 if subtract != 0 && subtract != 1 { emit 0 }
 let b0 = dst + (src % 8) * 32
 let b1 = src / 8 + (imm % 64) * 4
 let b2 = imm / 64
 let b3 = 145
 if subtract == 1 { b3 = 209 }
 emit arm64Bytes(b0, b1, b2, b3)
}
// LDR/STR Xt, [Xn, #byteOffset] (64-bit unsigned scaled immediate).
func arm64LoadStore64(reg, baseReg, byteOffset, loadFlag) {
 if reg < 0 || reg > 30 || baseReg < 0 || baseReg > 31 || byteOffset < 0 || byteOffset > 32760 || byteOffset % 8 != 0 { emit 0 }
 if loadFlag != 0 && loadFlag != 1 { emit 0 }
 let imm = byteOffset / 8
 let b0 = reg + (baseReg % 8) * 32
 let b1 = baseReg / 8 + (imm % 64) * 4
 let b2 = imm / 64
 if loadFlag == 1 { b2 += 64 }
 emit arm64Bytes(b0, b1, b2, 249)
}
