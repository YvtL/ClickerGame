import SwiftUI
#if canImport(UIKit)
import UIKit   // for haptics on device
#endif


struct Achievement: Identifiable, Hashable, Equatable {
    let id = UUID()
    let threshold: Int
    let title: String
    let message: String
    let badgeEmoji: String   // swap to asset name later if you prefer images
    let color: Color
}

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


struct ContentView: View {
    // Game state
    @State private var count: Int = 0
    @AppStorage("highScore") private var highScore: Int = 0
    @State private var showAwardBanner: Bool = false
    @State private var lastUnlocked: Achievement? = nil
    @State private var showConfetti: Bool = false
    @State private var tapBounce: Bool = false
    @State private var unlocked: Set<Achievement> = []

    // Achievements
    private let achievements: [Achievement] = [
        Achievement(threshold: 10,  title: "Seedling",  message: "First sprouts! 🌱", badgeEmoji: "🪴", color: .green),
        Achievement(threshold: 25,  title: "Sapling",   message: "It’s taking root! 🌿", badgeEmoji: "🌿", color: .mint),
        Achievement(threshold: 50,  title: "Grove",     message: "A tiny grove appears! 🌳", badgeEmoji: "🌳", color: .teal),
        Achievement(threshold: 100, title: "Forest",    message: "You’ve grown a forest! 🌲", badgeEmoji: "🌲", color: .blue)
    ]

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color.green.opacity(0.12), Color.blue.opacity(0.12)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()

            VStack(spacing: 24) {
                header
                VStack(spacing: 10) {
                    tapTarget
                    Text("tap to grow")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                counters
                controlButtons
            }
            .padding(.horizontal, 24)

            if showAwardBanner, let award = lastUnlocked {
                awardBanner(award)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .zIndex(1)
            }

            if showConfetti {
                ConfettiView()
                    .transition(.opacity)
                    .zIndex(2)
            }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.7), value: tapBounce)
        .animation(.easeInOut, value: showAwardBanner)
    }

    // Subviews
    private var header: some View {
        HStack {
            Text("🌱 Garden Tapper").font(.largeTitle.bold())
            Spacer()
            HStack(spacing: 6) {
                ForEach(achievements) { a in
                    Text(unlocked.contains(a) ? a.badgeEmoji : "◻️")
                        .accessibilityLabel(a.title)
                }
            }
        }
    }

    private var tapTarget: some View {
        ZStack {
            Circle().fill(.ultraThinMaterial).frame(width: 180, height: 180)

            // Swap to Image("sprout") later if you add the PNG
            Text("🌱")
                .font(.system(size: 96))
                .scaleEffect(tapBounce ? 1.1 : 1.0)
                .onTapGesture { handleTap() }
                .accessibilityAddTraits(.isButton)
        }
        .shadow(radius: 12, y: 6)
    }

    private var counters: some View {
        VStack(spacing: 8) {
            Text("sprout level").font(.headline).foregroundStyle(.secondary)
            Text("\(count)").font(.system(size: 60, weight: .heavy, design: .rounded)).monospacedDigit()
            Text("high score: \(highScore)").font(.subheadline).foregroundStyle(.secondary)
        }
    }

    private var controlButtons: some View {
        HStack(spacing: 12) {
            Button { reset() } label: { labelCapsule(system: "arrow.counterclockwise", text: "reset") }
            Button { showHint() } label: { labelCapsule(system: "lightbulb", text: "hint") }
        }
        .padding(.top, 8)
    }

    private func labelCapsule(system: String, text: String) -> some View {
        HStack(spacing: 8) { Image(systemName: system); Text(text.capitalized) }
            .font(.headline)
            .padding(.horizontal, 16).padding(.vertical, 10)
            .background(Capsule().fill(Color.primary.opacity(0.08)))
    }

    private func awardBanner(_ a: Achievement) -> some View {
        HStack(spacing: 14) {
            Text(a.badgeEmoji).font(.title2)
            VStack(alignment: .leading, spacing: 2) {
                Text(a.title).font(.headline)
                Text(a.message).font(.subheadline)
            }
            Spacer()
        }
        .padding()
        .background(.regularMaterial)
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(a.color.opacity(0.5), lineWidth: 2))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal, 20)
        .padding(.top, 20)
    }

    // Game Logic
    private func handleTap() {
        count += 1
        tapBounce.toggle()
        if count > highScore { highScore = count }
        checkForAchievements()
    }

    private func checkForAchievements() {
        if let newly = achievements.first(where: { $0.threshold == count }) {
            unlocked.insert(newly)
            lastUnlocked = newly
            triggerAwardUI()
        }
    }

    private func triggerAwardUI() {
        #if canImport(UIKit)
        let g = UINotificationFeedbackGenerator()
        g.notificationOccurred(.success)
        #endif

        withAnimation {
            showAwardBanner = true
            showConfetti = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
            withAnimation { showAwardBanner = false }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
            withAnimation { showConfetti = false }
        }
    }

    private func reset() {
        count = 0
        lastUnlocked = nil
        unlocked.removeAll()
        showAwardBanner = false
        showConfetti = false
    }

    private func showHint() {
        lastUnlocked = Achievement(
            threshold: 0,
            title: "Tip",
            message: "Awards at 10, 25, 50, 100. Keep tapping!",
            badgeEmoji: "💡",
            color: .yellow
        )
        withAnimation { showAwardBanner = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.3) {
            withAnimation { showAwardBanner = false }
        }
    }
}

// MARK: - Preview

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .previewDisplayName("Garden Tapper")
    }
}
