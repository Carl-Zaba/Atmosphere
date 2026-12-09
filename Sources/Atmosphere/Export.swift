import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

enum ExportError: LocalizedError { case invalidSize, failed; var errorDescription: String? { self == .invalidSize ? "Choose dimensions between 1 and 16,384 (PNG: up to 8,192)." : "Unable to write the image." } }
func exportPNG(_ p: Project, to url: URL) throws {
    guard (1...8192).contains(p.width), (1...8192).contains(p.height) else { throw ExportError.invalidSize }
    guard let image = RenderInputs(p).image(w:p.width,h:p.height), let dest = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil) else { throw ExportError.failed }
    CGImageDestinationAddImage(dest,image,nil); guard CGImageDestinationFinalize(dest) else { throw ExportError.failed }
}
private extension Data {
    mutating func u16(_ x: UInt16) { var a=x.littleEndian; Swift.withUnsafeBytes(of:&a){ append(contentsOf:$0) } }
    mutating func u32(_ x: UInt32) { var a=x.littleEndian; Swift.withUnsafeBytes(of:&a){ append(contentsOf:$0) } }
}
// Classic TIFF, RGB 16-bit, uncompressed strips, sRGB ICC profile. 16K square fits <4 GiB.
func exportTIFF(_ p: Project, to url: URL, progress: (Double)->Void) throws {
    let w=p.width,h=p.height; guard (1...16384).contains(w),(1...16384).contains(h) else { throw ExportError.invalidSize }
    let rps=32, count=(h+rps-1)/rps, rowBytes=w*6
    let icc = CGColorSpace(name:CGColorSpace.sRGB)?.copyICCData() as Data? ?? Data()
    let tags: UInt16 = icc.isEmpty ? 11 : 12
    let base=8+2+Int(tags)*12+4; let bitsOffset=base
    let offsetsOffset=bitsOffset+6; let countsOffset=offsetsOffset+count*4; let profileOffset=countsOffset+count*4
    let pixelOffset=(profileOffset+icc.count+1)&(~1)
    var head=Data([0x49,0x49]); head.u16(42); head.u32(8); head.u16(tags)
    func entry(_ tag:UInt16,_ type:UInt16,_ n:UInt32,_ value:UInt32){head.u16(tag);head.u16(type);head.u32(n);head.u32(value)}
    entry(256,4,1,UInt32(w)); entry(257,4,1,UInt32(h)); entry(258,3,3,UInt32(bitsOffset)); entry(259,3,1,1); entry(262,3,1,2)
    entry(273,4,UInt32(count),UInt32(count==1 ? pixelOffset : offsetsOffset)); entry(274,3,1,1); entry(277,3,1,3); entry(278,4,1,UInt32(rps)); entry(279,4,UInt32(count),UInt32(count==1 ? rowBytes*h : countsOffset)); entry(284,3,1,1)
    if !icc.isEmpty { entry(34675,7,UInt32(icc.count),UInt32(profileOffset)) }; head.u32(0); head.u16(16);head.u16(16);head.u16(16)
    for i in 0..<count { head.u32(UInt32(pixelOffset+i*rps*rowBytes)) }; for i in 0..<count { head.u32(UInt32(min(rps,h-i*rps)*rowBytes)) }; head.append(icc); if head.count%2 != 0 { head.append(0) }
    let temp=url.deletingLastPathComponent().appendingPathComponent(".atmosphere-\(UUID().uuidString).tiff")
    defer { try? FileManager.default.removeItem(at:temp) }
    guard FileManager.default.createFile(atPath:temp.path,contents:nil) else { throw ExportError.failed }
    let f=try FileHandle(forWritingTo:temp); defer {try? f.close()}; try f.write(contentsOf:head)
    let renderer=RenderInputs(p)
    for i in 0..<count { try f.write(contentsOf:renderer.rgb16(w:w,h:h,first:i*rps,rows:min(rps,h-i*rps))); progress(Double(i+1)/Double(count)) }
    try f.close(); if FileManager.default.fileExists(atPath:url.path) { _ = try FileManager.default.replaceItemAt(url,withItemAt:temp) } else { try FileManager.default.moveItem(at:temp,to:url) }
}
