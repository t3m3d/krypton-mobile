// Foldable panes and virtual list windows in logical units. No native posture API yet.
module mobile_adaptive_views
func adaptivePane(x, y, w, h) {
 let r = structNew()
 r = setField(r, "x", x)
 r = setField(r, "y", y)
 r = setField(r, "width", w)
 emit setField(r, "height", h)
}
// Vertical hinge spanning the safe content. A zero-width crease is allowed.
func adaptiveSplit(content, hingeX, hingeWidth, minPane) {
 if content == "" || minPane < 48 || minPane > 10000 || hingeWidth < 0 || hingeWidth > 10000 { emit "" }
 let x = toInt(getField(content, "x"))
 let y = toInt(getField(content, "y"))
 let w = toInt(getField(content, "width"))
 let h = toInt(getField(content, "height"))
 if hingeX < x || hingeX > x + w || hingeWidth > x + w - hingeX { emit "" }
 let leftWidth = hingeX - x
 let rightWidth = w - leftWidth - hingeWidth
 let r = structNew()
 r = setField(r, "primary", content)
 r = setField(r, "secondary", "")
 if leftWidth < minPane || rightWidth < minPane {
  // Never lay out across an actual occluding hinge. Choose the larger safe side.
  if leftWidth >= rightWidth && leftWidth >= minPane { emit setField(r, "primary", adaptivePane(x, y, leftWidth, h)) }
  if rightWidth >= minPane { emit setField(r, "primary", adaptivePane(hingeX + hingeWidth, y, rightWidth, h)) }
  emit ""
 }
 r = setField(r, "primary", adaptivePane(x, y, leftWidth, h))
 emit setField(r, "secondary", adaptivePane(hingeX + hingeWidth, y, rightWidth, h))
}
// Visible and overscan rows [first, endExclusive), fixed-height list.
func virtualRows(count, rowHeight, viewport, offset, overscan) {
 if count < 0 || count > 100000 || rowHeight < 1 || rowHeight > 1000 || viewport < 1 || viewport > 10000 || overscan < 0 || overscan > 64 { emit "" }
 let total = count * rowHeight
 let maxOffset = total - viewport
 if maxOffset < 0 { maxOffset = 0 }
 if offset < 0 { offset = 0 }
 if offset > maxOffset { offset = maxOffset }
 let first = offset / rowHeight - overscan
 if first < 0 { first = 0 }
 let endRow = (offset + viewport + rowHeight - 1) / rowHeight + overscan
 if endRow > count { endRow = count }
 let r = structNew()
 r = setField(r, "first", first)
 r = setField(r, "endExclusive", endRow)
 emit setField(r, "offset", offset)
}
