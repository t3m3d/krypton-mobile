// Quality governor: caller reports measured CPU/GPU frame duration in microseconds.
// No claim of GPU timing until a native backend supplies real observations.
module mobile_frame_budget
func frameBudgetNew(hz) {
 if hz < 30 || hz > 240 { emit "" }
 let s = structNew()
 s = setField(s, "budgetUs", 1000000 / hz)
 s = setField(s, "quality", 2)
 s = setField(s, "bad", 0)
 emit setField(s, "good", 0)
}
func frameBudgetSample(s, elapsedUs, lowPower) {
 if elapsedUs < 0 { emit s }
 let quality = toInt(getField(s, "quality"))
 if lowPower == 1 {
  s = setField(s, "quality", 0)
  s = setField(s, "good", 0)
  emit setField(s, "bad", 0)
 }
 if elapsedUs > getField(s, "budgetUs") {
  s = setField(s, "good", 0)
  let bad = toInt(getField(s, "bad")) + 1
  if bad >= 3 {
   if quality > 0 { quality -= 1 }
   s = setField(s, "quality", quality)
   bad = 0
  }
  emit setField(s, "bad", bad)
 }
 s = setField(s, "bad", 0)
 let good = toInt(getField(s, "good"))
 if elapsedUs <= toInt(getField(s, "budgetUs")) * 3 / 4 { good += 1 } else { good = 0 }
 if good >= 120 {
  if quality < 2 { quality += 1 }
  s = setField(s, "quality", quality)
  good = 0
 }
 emit setField(s, "good", good)
}
