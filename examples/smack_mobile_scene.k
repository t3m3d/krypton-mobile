// Upstream SmackUI software scene spike; validate on desktop kcc first.
import "k:smack/geometry"
import "k:smack/view"
import "k:smack/compositor"
just run {
    let root = smackView(0, 0, 390, 844, colorRGB(16, 18, 27))
    let panel = smackView(24, 230, 342, 300, colorRGB(35, 38, 55))
    let button = smackView(51, 230, 240, 48, colorRGB(182, 160, 255))
    panel = smackAddSubview(panel, button)
    root = smackAddSubview(root, panel)
    let s = smackSurface(390, 844)
    smackViewDisplayRect(root, s, 0, 0)
    let px = smackSurfacePixel(s, 80, 480)
    if colorRed(px) == 182 && colorGreen(px) == 160 && colorAlpha(px) == 255 {
        print("smack-mobile-scene-ok")
    } else {
        print("smack-mobile-scene-fail")
        exit("1")
    }
}
