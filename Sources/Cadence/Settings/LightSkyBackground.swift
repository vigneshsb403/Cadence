import SwiftUI

struct LightSkyBackground: View {
    var body: some View {
        ZStack {
            skyGradient
            sunGlow
            CloudLayer(spec: .far)
            CloudLayer(spec: .mid)
            CloudLayer(spec: .near)
            horizonMist
        }
        .ignoresSafeArea()
    }

    private var skyGradient: some View {
        LinearGradient(
            stops: [
                .init(color: Color(red: 0x0f/255, green: 0x6b/255, blue: 0xc4/255), location: 0.00),
                .init(color: Color(red: 0x1e/255, green: 0x8d/255, blue: 0xe0/255), location: 0.22),
                .init(color: Color(red: 0x3d/255, green: 0xa8/255, blue: 0xf5/255), location: 0.48),
                .init(color: Color(red: 0x7e/255, green: 0xce/255, blue: 0xf9/255), location: 0.70),
                .init(color: Color(red: 0xb8/255, green: 0xe8/255, blue: 0xff/255), location: 0.86),
                .init(color: Color(red: 0xdf/255, green: 0xf4/255, blue: 0xff/255), location: 1.00),
            ],
            startPoint: UnitPoint(x: 0.5 - sin(.pi * 5 / 180) / 2, y: 0),
            endPoint: UnitPoint(x: 0.5 + sin(.pi * 5 / 180) / 2, y: 1)
        )
    }

    private var sunGlow: some View {
        GeometryReader { geo in
            RadialGradient(
                stops: [
                    .init(color: Color(red: 1, green: 248/255, blue: 180/255).opacity(0.70), location: 0),
                    .init(color: Color(red: 1, green: 230/255, blue: 100/255).opacity(0.22), location: 0.45),
                    .init(color: Color.clear, location: 0.72),
                ],
                center: .center,
                startRadius: 0,
                endRadius: 50
            )
            .frame(width: 100, height: 100)
            .position(x: geo.size.width - 38 - 50, y: -22 + 50)
        }
        .allowsHitTesting(false)
    }

    private var horizonMist: some View {
        GeometryReader { geo in
            LinearGradient(
                stops: [
                    .init(color: Color.white.opacity(0.65), location: 0),
                    .init(color: Color(red: 220/255, green: 242/255, blue: 1).opacity(0.20), location: 0.40),
                    .init(color: Color.clear, location: 1),
                ],
                startPoint: .bottom,
                endPoint: .top
            )
            .frame(height: geo.size.height * 0.36)
            .position(x: geo.size.width / 2, y: geo.size.height - geo.size.height * 0.18)
        }
        .allowsHitTesting(false)
    }
}

private struct CloudEllipse: Identifiable {
    let id = UUID()
    let cx: CGFloat
    let cy: CGFloat
    let rx: CGFloat
    let ry: CGFloat
    let opacity: Double
    let blurred: Bool
}

private struct CloudLayerSpec {
    let layerWidth: CGFloat
    let layerHeight: CGFloat
    let bottomFraction: CGFloat
    let driftPeak: CGFloat
    let driftSeconds: Double
    let baseBlur: CGFloat
    let extraBlur: CGFloat
    let ellipses: [CloudEllipse]

    static let far = CloudLayerSpec(
        layerWidth: 475, layerHeight: 60,
        bottomFraction: 0.14,
        driftPeak: 20, driftSeconds: 16,
        baseBlur: 0, extraBlur: 2.5,
        ellipses: [
            CloudEllipse(cx: 50,  cy: 44, rx: 68,  ry: 20, opacity: 0.78, blurred: true),
            CloudEllipse(cx: 174, cy: 40, rx: 91,  ry: 26, opacity: 0.85, blurred: true),
            CloudEllipse(cx: 311, cy: 42, rx: 80,  ry: 22, opacity: 0.80, blurred: true),
            CloudEllipse(cx: 430, cy: 43, rx: 67,  ry: 20, opacity: 0.76, blurred: true),
        ]
    )

    static let mid = CloudLayerSpec(
        layerWidth: 502, layerHeight: 95,
        bottomFraction: 0.27,
        driftPeak: -16, driftSeconds: 22,
        baseBlur: 0, extraBlur: 3.5,
        ellipses: [
            CloudEllipse(cx: 28,  cy: 73, rx: 56,  ry: 24, opacity: 0.65, blurred: false),
            CloudEllipse(cx: 130, cy: 65, rx: 100, ry: 35, opacity: 0.88, blurred: true),
            CloudEllipse(cx: 268, cy: 67, rx: 110, ry: 33, opacity: 0.90, blurred: true),
            CloudEllipse(cx: 400, cy: 68, rx: 91,  ry: 31, opacity: 0.82, blurred: true),
            CloudEllipse(cx: 474, cy: 71, rx: 60,  ry: 22, opacity: 0.68, blurred: false),
            CloudEllipse(cx: 125, cy: 43, rx: 58,  ry: 31, opacity: 0.92, blurred: true),
            CloudEllipse(cx: 167, cy: 33, rx: 35,  ry: 22, opacity: 0.85, blurred: false),
            CloudEllipse(cx: 262, cy: 41, rx: 67,  ry: 33, opacity: 0.95, blurred: true),
            CloudEllipse(cx: 305, cy: 30, rx: 41,  ry: 26, opacity: 0.88, blurred: false),
            CloudEllipse(cx: 400, cy: 45, rx: 51,  ry: 28, opacity: 0.84, blurred: true),
        ]
    )

    static let near = CloudLayerSpec(
        layerWidth: 528, layerHeight: 100,
        bottomFraction: 0.42,
        driftPeak: 26, driftSeconds: 29,
        baseBlur: 0, extraBlur: 5,
        ellipses: [
            CloudEllipse(cx: 84,  cy: 77, rx: 104, ry: 38, opacity: 0.50, blurred: false),
            CloudEllipse(cx: 83,  cy: 52, rx: 64,  ry: 34, opacity: 0.72, blurred: true),
            CloudEllipse(cx: 47,  cy: 40, rx: 38,  ry: 24, opacity: 0.62, blurred: false),
            CloudEllipse(cx: 358, cy: 75, rx: 122, ry: 40, opacity: 0.48, blurred: false),
            CloudEllipse(cx: 354, cy: 47, rx: 77,  ry: 36, opacity: 0.68, blurred: true),
            CloudEllipse(cx: 396, cy: 34, rx: 47,  ry: 26, opacity: 0.60, blurred: false),
        ]
    )
}

private struct CloudLayer: View {
    let spec: CloudLayerSpec
    @State private var phase: CGFloat = 0

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(spec.ellipses) { e in
                    Ellipse()
                        .fill(Color.white.opacity(e.opacity))
                        .frame(width: e.rx * 2, height: e.ry * 2)
                        .blur(radius: e.blurred ? spec.extraBlur : spec.baseBlur)
                        .position(x: e.cx, y: e.cy)
                }
            }
            .frame(width: spec.layerWidth, height: spec.layerHeight)
            .offset(x: phase)
            .position(
                x: geo.size.width / 2,
                y: geo.size.height - (geo.size.height * spec.bottomFraction) - spec.layerHeight / 2
            )
        }
        .allowsHitTesting(false)
        .onAppear {
            phase = 0
            withAnimation(.easeInOut(duration: spec.driftSeconds).repeatForever(autoreverses: true)) {
                phase = spec.driftPeak
            }
        }
    }
}
