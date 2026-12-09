// Experimental Krypton layout spike, not yet compiled with kcc.
module mobile_layout
func mobileMin(a, b) { if a < b { emit a } emit b }
func mobileColumns(width) {
    if width >= 840 { emit 3 }
    if width >= 600 { emit 2 }
    emit 1
}
func mobileContent(width, height, top, right, bottom, left) {
    if width < 48 || width > 10000 || height < 48 || height > 10000 { emit "" }
    if top > height || bottom > height || left > width || right > width { emit "" }
    if top < 0 || right < 0 || bottom < 0 || left < 0 { emit "" }
    let w = width - left - right
    let h = height - top - bottom
    if w < 48 || h < 48 { emit "" }
    let out = structNew()
    out = setField(out, "x", left)
    out = setField(out, "y", top)
    out = setField(out, "width", w)
    out = setField(out, "height", h)
    out = setField(out, "columns", mobileColumns(w))
    emit out
}
