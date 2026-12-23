// Lo poco de StyleFX que necesita SkyFinder.swift, para compilarlo solo.
import Foundation
enum StyleFX {
    static func s2l(_ c: Float) -> Float { c <= 0.04045 ? c / 12.92 : pow((max(c, 0) + 0.055) / 1.055, 2.4) }
    static func lab(_ r: Float, _ g: Float, _ b: Float) -> (Float, Float, Float) {
        let lr = s2l(min(1, max(0, r))), lg = s2l(min(1, max(0, g))), lb = s2l(min(1, max(0, b)))
        let X = (0.412453 * lr + 0.357580 * lg + 0.180423 * lb) / 0.950456
        let Y = 0.212671 * lr + 0.715160 * lg + 0.072169 * lb
        let Z = (0.019334 * lr + 0.119193 * lg + 0.950227 * lb) / 1.088754
        func f(_ t: Float) -> Float { t > 0.008856 ? pow(t, 1 / 3) : 7.787 * t + 16 / 116 }
        let L: Float = Y > 0.008856 ? 116 * f(Y) - 16 : 903.3 * Y
        return (L, 500 * (f(X) - f(Y)), 200 * (f(Y) - f(Z)))
    }
}
