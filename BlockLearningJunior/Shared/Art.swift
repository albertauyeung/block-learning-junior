import Foundation

/// 像素插畫：調色盤同所有圖，由 Shared/Resources/art.json 讀入（用 tools/make_art.py 生成）
struct Art {
    let w: Int                // 場景大細（像素）
    let h: Int
    let ground: Int           // 地面開始嗰行
    let palette: [Character: UInt32]
    let backgrounds: [String: [UInt32]]
    let sprites: [String: [[Character]]]

    private struct Raw: Decodable {
        let w: Int
        let h: Int
        let ground: Int
        let palette: [String: String]
        let backgrounds: [String: [String]]
        let sprites: [String: [String]]
    }

    init(data: Data) throws {
        let raw = try JSONDecoder().decode(Raw.self, from: data)
        w = raw.w
        h = raw.h
        ground = raw.ground
        var pal: [Character: UInt32] = [:]
        for (k, v) in raw.palette {
            if let ch = k.first, let hex = UInt32(v, radix: 16) { pal[ch] = hex }
        }
        palette = pal
        backgrounds = raw.backgrounds.mapValues { $0.compactMap { UInt32($0, radix: 16) } }
        sprites = raw.sprites.mapValues { $0.map(Array.init) }
    }

    static let shared: Art = {
        guard let url = Bundle.main.url(forResource: "art", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let art = try? Art(data: data) else {
            fatalError("art.json 讀唔到")
        }
        return art
    }()
}
