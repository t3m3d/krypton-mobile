// Run through scripts/test-native.sh demo. No device or file I/O.
just run {
 let startState = kcStateNew(101, 7)
 let trace = kcLogNew(startState, 8)
 trace = kcLogAppend(trace, kcEvent(2, 0, 12))
 trace = kcLogAppend(trace, kcEvent(3, 0, 16))
 trace = kcLogAppend(trace, kcEvent(4, 1, 100))
 let saved = kcCheckpoint(getField(trace, "current"))
 let restored = kcRestore(saved, 101)
 let replayed = kcReplay(trace, 3)
 if restored == "" || replayed != restored { print("CONTINUUM DEMO FAILED") exit("1") }
 print("position=" + kcSlot(restored, 0))
 print("random=" + kcSlot(restored, 1))
 print("virtual-ms=" + split(restored, 3))
 print("rewind-position=" + kcSlot(kcReplay(trace, 1), 0))
 print("CONTINUUM DEMO OK")
}
