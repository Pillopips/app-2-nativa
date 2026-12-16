// La compilación en GitHub reescribe este archivo (ver .github/workflows/ios-nativa.yml). No cuenta para `abi`.
enum BuildInfo {
    /// Huella del código Swift: el contenido descargado solo se usa si se publicó desde este mismo código.
    static let abi = "dev"
    /// Versión del contenido que trae la app dentro (número de compilación).
    static let contentVersion = 0
}
