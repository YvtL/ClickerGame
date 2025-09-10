import SwiftUI

struct ConfettiView: View {
    let emojis = ["🎉","🌸","🍃","✨","🌼","💫"]
    @State private var items: [Particle] = []

    struct Particle: Identifiable {
        let id = UUID()
        let emoji: String
        var x: CGFloat
        var y: CGFloat
        var scale: CGFloat
        var rotation: Double
        var opacity: Double
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(items) { item in
                    Text(item.emoji)
                        .rotationEffect(.degrees(item.rotation))
                        .scaleEffect(item.scale)
                        .position(x: item.x, y: item.y)
                        .opacity(item.opacity)
                        .animation(.easeOut(duration: 1.0), value: item.opacity)
                }
            }
            .onAppear {
                spawn(in: geo.size)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                    for i in items.indices { items[i].opacity = 0 }
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
                    items.removeAll()
                }
            }
        }
        .allowsHitTesting(false)
    }

    private func spawn(in size: CGSize) {
        var newItems: [Particle] = []
        for _ in 0..<18 {
            let x = CGFloat.random(in: 0...size.width)
            let y = CGFloat.random(in: (size.height*0.2)...(size.height*0.6))
            let scale = CGFloat.random(in: 0.8...1.4)
            let rotation = Double.random(in: -30...30)
            let emoji = emojis.randomElement()!
            newItems.append(Particle(emoji: emoji, x: x, y: y, scale: scale, rotation: rotation, opacity: 1))
        }
        items = newItems
    }
}
