import SwiftUI
import AppKit
import FieldRenderer

struct RGB: Codable, Equatable {
    var r: Double; var g: Double; var b: Double
    init(_ hex: String) { let n = UInt32(hex.replacingOccurrences(of: "#", with: ""), radix: 16) ?? 0; r = Double((n >> 16) & 255)/255; g = Double((n >> 8) & 255)/255; b = Double(n & 255)/255 }
    init(_ c: Color) { let x = NSColor(c).usingColorSpace(.sRGB) ?? .black; r = Double(x.redComponent); g = Double(x.greenComponent); b = Double(x.blueComponent) }
    var color: Color { Color(.sRGB, red: r, green: g, blue: b) }
    var hex: String { String(format: "#%02X%02X%02X", Int((r*255).rounded()), Int((g*255).rounded()), Int((b*255).rounded())) }
}
struct Source: Codable, Equatable, Identifiable {
    var id = UUID(); var x: Double; var y: Double; var color: RGB
    var radius = 0.32; var strength = 1.0; var stretch = 1.0; var rotation = 0.0; var falloff = 2.5
}
enum Interpolation: Int, Codable, CaseIterable, Identifiable {
    case sRGB, linearRGB, okLab, okLCH
    var id: Int { rawValue }
    var label: String { ["sRGB", "Linear RGB", "OKLab", "OKLCH"][rawValue] }
}
enum Blend: Int, Codable, CaseIterable, Identifiable {
    case normal, screen, multiply, overlay, add, lighten
    var id: Int { rawValue }
    var label: String { ["Normal", "Screen", "Multiply", "Overlay", "Add", "Lighten"][rawValue] }
}
struct FieldLayer: Codable, Equatable, Identifiable {
    var id = UUID(); var name = "Color field"; var visible = true
    var nodes: [Source] = [.init(x: 0.14, y: 0.18, color: RGB("#202762")), .init(x: 0.78, y: 0.28, color: RGB("#E86F6C")), .init(x: 0.3, y: 0.79, color: RGB("#675EC0")), .init(x: 0.86, y: 0.89, color: RGB("#FBC39A"))]
    var space = Interpolation.okLab; var blend = Blend.normal; var opacity = 1.0; var softness = 0.45; var warp = 0.12
}
struct Weather: Codable, Equatable {
    var haze = 0.0; var fog = 0.0; var mist = 0.0; var shadow = 0.0; var scale = 3.0; var tint = RGB("#EAD6E3")
}
struct Project: Codable, Equatable {
    var version = 1; var width = 3840; var height = 2160
    var layers = [FieldLayer()]; var weather = Weather()
    var grain = 0.025; var grainSize = 1.0; var dither = 1.0; var seed: UInt32 = 42
}
struct RenderInputs {
    let nodes: [FRNode]; let layers: [FRLayer]; let settings: FRSettings
    init(_ p: Project) {
        var ns: [FRNode] = []; var ls: [FRLayer] = []
        for layer in p.layers where layer.visible && !layer.nodes.isEmpty {
            ls.append(FRLayer(first: Int32(ns.count), count: Int32(layer.nodes.count), space: Int32(layer.space.rawValue), blend: Int32(layer.blend.rawValue), opacity: Float(layer.opacity), softness: Float(layer.softness), warp: Float(layer.warp)))
            ns += layer.nodes.map { n in FRNode(x: Float(n.x), y: Float(n.y), r: Float(n.color.r), g: Float(n.color.g), b: Float(n.color.b), radius: Float(n.radius), strength: Float(n.strength), stretch: Float(n.stretch), rotation: Float(n.rotation), falloff: Float(n.falloff)) }
        }
        nodes = ns; layers = ls; let w = p.weather
        settings = FRSettings(haze: Float(w.haze), fog: Float(w.fog), mist: Float(w.mist), shadow: Float(w.shadow), weatherScale: Float(w.scale), weatherR: Float(w.tint.r), weatherG: Float(w.tint.g), weatherB: Float(w.tint.b), grain: Float(p.grain), grainSize: Float(p.grainSize), dither: Float(p.dither), seed: p.seed)
    }
    func rgba8(w: Int, h: Int) -> Data {
        var data = Data(count: w*h*4)
        nodes.withUnsafeBufferPointer { n in layers.withUnsafeBufferPointer { l in data.withUnsafeMutableBytes { out in fr_render8(n.baseAddress, l.baseAddress, Int32(l.count), settings, Int32(w), Int32(h), 0, Int32(h), out.bindMemory(to: UInt8.self).baseAddress) } } }
        return data
    }
    func rgb16(w: Int, h: Int, first: Int, rows: Int) -> Data {
        var data = Data(count: w*rows*6)
        nodes.withUnsafeBufferPointer { n in layers.withUnsafeBufferPointer { l in data.withUnsafeMutableBytes { out in fr_render16(n.baseAddress, l.baseAddress, Int32(l.count), settings, Int32(w), Int32(h), Int32(first), Int32(rows), out.bindMemory(to: UInt16.self).baseAddress) } } }
        return data
    }
    func image(w: Int, h: Int) -> CGImage? {
        guard let provider = CGDataProvider(data: rgba8(w: w, h: h) as CFData), let space = CGColorSpace(name: CGColorSpace.sRGB) else { return nil }
        return CGImage(width: w, height: h, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: w*4, space: space, bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.noneSkipLast.rawValue), provider: provider, decode: nil, shouldInterpolate: true, intent: .defaultIntent)
    }
}
