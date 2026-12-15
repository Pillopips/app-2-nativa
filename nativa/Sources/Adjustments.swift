import Foundation

/// Ajustes de una foto. Se guardan como JSON neutro para poder reutilizarlos en Android y PC.
struct Adjustments: Codable, Equatable {
    var exposure: Double = 0      // pasos de luz (EV)
    var contrast: Double = 1
    var saturation: Double = 1
    var brightness: Double = 0

    var isNeutral: Bool { self == Adjustments() }
}
