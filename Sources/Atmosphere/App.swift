import SwiftUI
import AppKit
import UniformTypeIdentifiers

@main struct AtmosphereApp: App {
    var body: some Scene { WindowGroup("Atmosphere") { Studio().frame(minWidth: 980,minHeight: 650) }.defaultSize(width: 1200,height: 800) }
}
struct Studio: View {
    @State private var project = Project()
    @State private var layerIndex = 0
    @State private var nodeIndex = 0
    @State private var preview: CGImage?
    @State private var pending: DispatchWorkItem?
    @State private var revision = 0
    @State private var busy = false
    @State private var progress = 0.0
    @State private var status = "Ready"
    @State private var showNodes = true
    @State private var advanced = true
    private var layer: Binding<FieldLayer> { $project.layers[layerIndex] }
    private var node: Binding<Source> { layer.nodes[nodeIndex] }
    var body: some View {
        HSplitView {
            VStack(spacing:0) {
                HStack {
                    Text("ATMOSPHERE").font(.system(size: 14,weight:.semibold,design:.monospaced)).tracking(3)
                    Spacer(); Toggle("Color points",isOn:$showNodes).toggleStyle(.checkbox)
                    Button("New") { project=Project(); layerIndex=0; nodeIndex=0 }
                    Button("Open…",action:openProject); Button("Save…",action:saveProject)
                    Menu("Export") { Button("PNG · 8-bit") { export(false) }; Button("TIFF · 16-bit") { export(true) } }.disabled(busy)
                }.padding(14)
                Divider()
                GeometryReader { g in
                    let ratio=CGFloat(max(1,project.width))/CGFloat(max(1,project.height))
                    let cw=min(max(1,g.size.width-40),max(1,g.size.height-40)*ratio), ch=cw/ratio
                    ZStack {
                        Color.black.opacity(0.25)
                        ZStack {
                            RoundedRectangle(cornerRadius:2).fill(Color.black)
                            if let preview { Image(decorative:preview,scale:1,orientation:.up).resizable().interpolation(.high) }
                            if showNodes && project.layers.indices.contains(layerIndex) {
                                ForEach(Array(project.layers[layerIndex].nodes.enumerated()),id:\.element.id) { i,n in
                                    Circle().fill(n.color.color).overlay(Circle().stroke(i==nodeIndex ? Color.white : Color.white.opacity(0.65),lineWidth:i==nodeIndex ? 3:1.5)).frame(width:20,height:20)
                                        .shadow(radius:3).position(x:n.x*cw,y:n.y*ch)
                                        .gesture(DragGesture(minimumDistance:0,coordinateSpace:.named("field")).onChanged { v in
                                            nodeIndex=i; project.layers[layerIndex].nodes[i].x=min(1,max(0,v.location.x/cw)); project.layers[layerIndex].nodes[i].y=min(1,max(0,v.location.y/ch))
                                        })
                                }
                            }
                        }.frame(width:cw,height:ch).coordinateSpace(name:"field").clipped().shadow(radius:10)
                    }.frame(maxWidth:.infinity,maxHeight:.infinity)
                }
                Divider()
                HStack { Text("\(project.width) × \(project.height) px · sRGB"); Spacer(); if busy { ProgressView(value:progress).frame(width:100) }; Text(status) }.font(.caption).foregroundStyle(.secondary).padding(10)
            }.frame(minWidth: 570)
            ScrollView {
                VStack(alignment:.leading,spacing:16) {
                    heading("Canvas")
                    HStack { TextField("Width",value:$project.width,format:.number.grouping(.never)); Text("×"); TextField("Height",value:$project.height,format:.number.grouping(.never)) }
                    HStack { Button("4K") { project.width=3840;project.height=2160 }; Button("5K") { project.width=5120;project.height=2880 }; Button("8K") { project.width=7680;project.height=4320 }; Button("Portrait") { project.width=2160;project.height=3840 } }.controlSize(.small)
                    Divider(); heading("Weather")
                    knob("Haze",$project.weather.haze,0...1,"Broad luminous veil")
                    knob("Fog",$project.weather.fog,0...1,"Low-frequency cloud density")
                    knob("Mist",$project.weather.mist,0...1,"Fine, elongated diffuse texture")
                    knob("Shadows",$project.weather.shadow,0...1,"Soft procedural occlusion")
                    colorControl("Atmospheric tint",$project.weather.tint)
                    knob("Weather scale",$project.weather.scale,0.2...12,"Higher = smaller structures")
                    Divider(); heading("Layers")
                    ForEach(Array(project.layers.enumerated()),id:\.element.id) { i,l in
                        HStack { Button {layerIndex=i;nodeIndex=0} label: { HStack {Image(systemName:i==layerIndex ? "circle.inset.filled":"circle");Text(l.name)} }.buttonStyle(.plain); Spacer(); Toggle("",isOn:$project.layers[i].visible).labelsHidden().toggleStyle(.checkbox) }
                    }
                    HStack { Button("+ Layer") { var l=FieldLayer();l.name="Field \(project.layers.count+1)";l.opacity=0.5;project.layers.append(l);layerIndex=project.layers.count-1;nodeIndex=0 }; Button("− Layer") { let old=layerIndex;layerIndex=0;nodeIndex=0;project.layers.remove(at:old) }.disabled(project.layers.count<=1); Spacer() }
                    if project.layers.indices.contains(layerIndex) {
                        TextField("Layer name",text:layer.name)
                        Picker("Blend",selection:layer.blend) {ForEach(Blend.allCases){Text($0.label).tag($0)}}
                        knob("Opacity",layer.opacity,0...1)
                        Picker("Interpolation",selection:layer.space){ForEach(Interpolation.allCases){Text($0.label).tag($0)}}
                        knob("Softness",layer.softness,0...1)
                        knob("Domain warp",layer.warp,0...1)
                        Divider(); heading("Color sources")
                        LazyVGrid(columns:[GridItem(.adaptive(minimum:38))],spacing:8) { ForEach(Array(project.layers[layerIndex].nodes.enumerated()),id:\.element.id){i,n in Button {nodeIndex=i} label:{RoundedRectangle(cornerRadius:5).fill(n.color.color).frame(height:30).overlay(RoundedRectangle(cornerRadius:5).stroke(i==nodeIndex ? Color.primary:Color.clear,lineWidth:2))}.buttonStyle(.plain)} }
                        HStack {Button("+ Point"){project.layers[layerIndex].nodes.append(Source(x:0.5,y:0.5,color:RGB("#D8A5C3")));nodeIndex=project.layers[layerIndex].nodes.count-1};Button("− Point"){let old=nodeIndex;nodeIndex=0;project.layers[layerIndex].nodes.remove(at:old)}.disabled(project.layers[layerIndex].nodes.count<=1)}
                        if project.layers[layerIndex].nodes.indices.contains(nodeIndex) {
                            colorControl("Color",node.color)
                            DisclosureGroup("Advanced source controls",isExpanded:$advanced){VStack(alignment:.leading,spacing:8){knob("X",node.x,0...1);knob("Y",node.y,0...1);knob("Diffusion radius",node.radius,0.025...2);knob("Strength",node.strength,0.01...5);knob("Stretch",node.stretch,0.15...6);knob("Rotation °",node.rotation,-180...180);knob("Falloff",node.falloff,0.25...8)}}
                        }
                    }
                    Divider();heading("Surface")
                    knob("Grain",$project.grain,0...1)
                    knob("Grain size (px)",$project.grainSize,1...16)
                    knob("Dither (LSB)",$project.dither,0...4)
                    HStack {TextField("Seed",value:$project.seed,format:.number.grouping(.never));Button("Randomize") {project.seed=UInt32.random(in:0...UInt32.max)}}
                }.padding(16)
            }.frame(minWidth:310,idealWidth:355,maxWidth:430)
        }.onAppear{requestPreview()}.onChange(of:project){_ in requestPreview()}
    }
    func heading(_ text:String)->some View {Text(text.uppercased()).font(.caption.weight(.semibold)).tracking(1.6).foregroundStyle(.secondary)}
    func knob(_ title:String,_ value:Binding<Double>,_ range:ClosedRange<Double>,_ hint:String?=nil)->some View {
        VStack(alignment:.leading,spacing:3) {HStack{Text(title);Spacer();TextField("Value",value:Binding(get:{value.wrappedValue},set:{value.wrappedValue=min(range.upperBound,max(range.lowerBound,$0))}),format:.number.precision(.fractionLength(0...3))).monospacedDigit().multilineTextAlignment(.trailing).frame(width:72)};Slider(value:value,in:range);if let hint {Text(hint).font(.caption2).foregroundStyle(.secondary)}}
    }
    func colorControl(_ title:String,_ value:Binding<RGB>)->some View { HexColorControl(title:title,value:value) }
    func requestPreview() {
        pending?.cancel();revision += 1;let id=revision;let p=project
        let ratio=Double(max(1,p.width))/Double(max(1,p.height));let w=max(1,Int(min(850,850*ratio))),h=max(1,Int(Double(w)/ratio))
        let job=DispatchWorkItem {let image=RenderInputs(p).image(w:w,h:h);DispatchQueue.main.async{if id==revision{preview=image}}}
        pending=job;DispatchQueue.global(qos:.userInitiated).asyncAfter(deadline:.now()+0.08,execute:job)
    }
    func openProject(){let panel=NSOpenPanel();panel.allowedContentTypes=[.json];if panel.runModal() == .OK,let url=panel.url{do{let p=try JSONDecoder().decode(Project.self,from:Data(contentsOf:url));guard !p.layers.isEmpty,p.layers.allSatisfy({!$0.nodes.isEmpty}),p.width>0,p.height>0 else{throw ExportError.invalidSize};layerIndex=0;nodeIndex=0;project=p;status="Project opened"}catch{status=error.localizedDescription}}}
    func saveProject(){let panel=NSSavePanel();panel.allowedContentTypes=[.json];panel.nameFieldStringValue="Atmosphere.json";if panel.runModal() == .OK,let url=panel.url{do{let encoder=JSONEncoder();encoder.outputFormatting=[.prettyPrinted,.sortedKeys];try encoder.encode(project).write(to:url,options:.atomic);status="Project saved"}catch{status=error.localizedDescription}}}
    func export(_ tiff:Bool){let panel=NSSavePanel();panel.allowedContentTypes=[tiff ? .tiff:.png];panel.nameFieldStringValue=tiff ? "Atmosphere.tiff":"Atmosphere.png";guard panel.runModal() == .OK,let url=panel.url else{return};let p=project;busy=true;progress=0;status="Rendering…";DispatchQueue.global(qos:.userInitiated).async{do{if tiff{try exportTIFF(p,to:url){v in DispatchQueue.main.async{progress=v}}}else{try exportPNG(p,to:url)};DispatchQueue.main.async{busy=false;progress=1;status="Export complete"}}catch{DispatchQueue.main.async{busy=false;status=error.localizedDescription}}}}
}

struct HexColorControl: View {
    let title: String; @Binding var value: RGB; @State private var hex = ""
    var body: some View { HStack { ColorPicker(title,selection:Binding(get:{value.color},set:{value=RGB($0)}),supportsOpacity:false);TextField("Hex",text:$hex).font(.system(.body,design:.monospaced)).frame(width:95).onSubmit { let h=hex.trimmingCharacters(in:.whitespacesAndNewlines).replacingOccurrences(of:"#",with:"");if h.count==6 && UInt32(h,radix:16) != nil {value=RGB(h)};hex=value.hex } }.onAppear{hex=value.hex}.onChange(of:value){v in hex=v.hex} }
}
