import Foundation

/// Reconoce los RAW que por fuera parecen un TIFF normal y encuentra los JPG que llevan dentro. Solo mira bytes.
enum RawSniffer {
    /// Identificador del formato RAW, o nil si no es uno de estos (un TIFF exportado por un programa no lo es, aunque diga de qué cámara salió).
    static func kind(_ d: Data) -> String? {
        guard d.count > 64 else { return nil }
        let b = d.startIndex
        let le: Bool
        switch (d[b], d[b + 1]) { case (0x49, 0x49): le = true; case (0x4D, 0x4D): le = false; default: return nil }
        func u16(_ o: Int) -> Int { o + 2 <= d.count ? (le ? Int(d[b + o]) | Int(d[b + o + 1]) << 8 : Int(d[b + o]) << 8 | Int(d[b + o + 1])) : 0 }
        func u32(_ o: Int) -> Int { le ? u16(o) | u16(o + 2) << 16 : u16(o) << 16 | u16(o + 2) }
        guard u16(2) == 42 else { return nil }                              // CR2, ORF y RW2 los reconoce iOS
        if d[b + 8] == 0x43, d[b + 9] == 0x52 { return nil }                // «CR»: CR2
        let ifd = u32(4), n = u16(ifd)
        guard ifd >= 8, n > 0, n < 400, ifd + 2 + n * 12 <= d.count else { return nil }
        var make = "", small = false, sub = false
        for i in 0..<n {
            let o = ifd + 2 + i * 12
            switch u16(o) {
            case 50706: return "com.adobe.raw-image"                        // DNG
            case 254: small = u32(o + 8) & 1 == 1                           // lo primero que trae es una miniatura…
            case 330: sub = true                                            // …y la foto va aparte
            case 271:
                let c = u32(o + 4), p = c > 4 ? u32(o + 8) : o + 8
                if c > 0, c < 64, p + c <= d.count { make = String(decoding: d[(b + p)..<(b + p + c)], as: UTF8.self).uppercased() }
            default: break
            }
        }
        guard small || sub else { return nil }
        if make.hasPrefix("NIKON") { return small && sub ? "com.nikon.raw-image" : nil }
        if make.hasPrefix("SONY") { return small && sub ? "com.sony.arw-raw-image" : nil }
        if make.hasPrefix("PENTAX") || make.hasPrefix("RICOH") { return "com.pentax.raw-image" }
        if make.hasPrefix("SAMSUNG") { return "com.samsung.raw-image" }
        if make.hasPrefix("HASSELBLAD") { return "com.hasselblad.3fr-raw-image" }
        return nil
    }

    /// Dónde empieza cada JPG que hay dentro del archivo.
    static func jpegs(_ d: Data) -> [Int] {
        d.withUnsafeBytes { (p: UnsafeRawBufferPointer) -> [Int] in
            var out: [Int] = [], i = 0
            let n = p.count - 3
            while i < n {
                if p[i] == 0xFF, p[i + 1] == 0xD8, p[i + 2] == 0xFF { out.append(i); if out.count > 60 { break }; i += 3 } else { i += 1 }
            }
            return out
        }
    }
}
