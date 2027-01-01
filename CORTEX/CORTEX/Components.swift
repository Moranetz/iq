import SwiftUI

/// One egg in the carton. When you get something wrong it hatches.
struct Egg: View {
    let hatched: Bool
    @State private var up = false
    @Environment(\.accessibilityReduceMotion) private var still

    var body: some View {
        ZStack {
            if hatched {
                Image("ShellBack").resizable()
                Image("Cobra").resizable()
                    .scaleEffect(y: up || still ? 1 : 0.15, anchor: UnitPoint(x: 0.5, y: 0.9))
                Image("ShellFront").resizable()
            } else {
                Image("Egg").resizable()
            }
        }
        .aspectRatio(100 / 130, contentMode: .fit)
        .rotationEffect(.degrees(hatched && !up && !still ? -8 : 0))
        .onAppear { if hatched { rise() } }
        .onChange(of: hatched) { _, now in if now { rise() } else { up = false } }
    }

    private func rise() {
        withAnimation(.spring(response: 0.5, dampingFraction: 0.5)) { up = true }
    }
}

/// The lid carries the question. The tray carries your eggs.
struct Carton<Lid: View>: View {
    let cobras: Int
    let total: Int
    var big = false
    @ViewBuilder var lid: Lid

    var body: some View {
        VStack(spacing: -26) {
            VStack(spacing: 8) { lid }
                .multilineTextAlignment(.center)
                .foregroundStyle(P.ink)
                .frame(maxWidth: .infinity, minHeight: big ? 150 : 70)
                .padding(.horizontal, 16).padding(.top, 18).padding(.bottom, 26)
                .background {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(LinearGradient(stops: [.init(color: P.edge, location: 0), .init(color: P.lid, location: 0.08), .init(color: Color(hex: 0xF4CB4A), location: 1)], startPoint: .top, endPoint: .bottom))
                }
                .padding(12)
                .background(P.yellow, in: UnevenRoundedRectangle(topLeadingRadius: 16, bottomLeadingRadius: 4, bottomTrailingRadius: 4, topTrailingRadius: 16))
                .padding(.horizontal, 10)
            HStack(spacing: 0) {
                ForEach(0..<total, id: \.self) { i in
                    Egg(hatched: i < cobras).frame(maxWidth: 84).frame(maxWidth: .infinity)
                }
            }
            .padding(.horizontal, 12).padding(.bottom, 18)
            .background(alignment: .bottom) {
                VStack(spacing: 0) { P.yellow; P.edge.frame(height: 20) }
                    .clipShape(UnevenRoundedRectangle(topLeadingRadius: 4, bottomLeadingRadius: 18, bottomTrailingRadius: 18, topTrailingRadius: 4))
                    .padding(.top, 26)
            }
            .accessibilityElement()
            .accessibilityLabel("\(total - cobras) eggs, \(cobras) \(cobras == 1 ? "cobra" : "cobras")")
        }
    }
}

struct MainButton: View {
    let title: String
    var enabled = true
    let action: () -> Void

    init(_ title: String, enabled: Bool = true, action: @escaping () -> Void) {
        self.title = title; self.enabled = enabled; self.action = action
    }

    var body: some View {
        Button { HapticsManager.shared.light(); action() } label: {
            Text(title).font(.slab(22)).offset(y: 2).foregroundStyle(.white)
                .frame(maxWidth: .infinity, minHeight: 60)
                .background(P.ink, in: RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(Press())
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0.5)
    }
}

struct Press: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.offset(y: configuration.isPressed ? 3 : 0).animation(.easeOut(duration: 0.1), value: configuration.isPressed)
    }
}

enum Mark { case plain, on, right, wrong, faded
    var fill: Color {
        switch self {
        case .plain: P.cream
        case .on: P.yellow
        case .right: P.green
        case .wrong: P.red
        case .faded: P.faded
        }
    }
    var ink: Color { self == .right || self == .wrong ? .white : P.ink }
    /// Said aloud, so nobody needs the color.
    var spoken: String {
        switch self {
        case .right: "Right answer"
        case .wrong: "Your answer, wrong"
        default: ""
        }
    }
}

extension View {
    func card(_ mark: Mark = .plain) -> some View {
        foregroundStyle(mark.ink)
            .background {
                RoundedRectangle(cornerRadius: 16).fill(P.under).offset(y: 4)
                RoundedRectangle(cornerRadius: 16).fill(mark.fill)
            }
    }
}

/// A full-width answer you can tap.
struct Choice: View {
    let text: String
    var mark: Mark = .plain
    var number: Int? = nil
    var note: String? = nil
    var struck = false
    let action: () -> Void

    var body: some View {
        Button { SoundManager.shared.tap(); HapticsManager.shared.light(); action() } label: {
            HStack(spacing: 12) {
                if let number {
                    Text("\(number)").font(.slab(19)).offset(y: 2)
                        .foregroundStyle(mark == .right || mark == .wrong ? P.ink : .white)
                        .frame(width: 34, height: 34)
                        .background(mark == .right || mark == .wrong ? .white : P.red, in: RoundedRectangle(cornerRadius: 10))
                }
                Text(text).strikethrough(struck).multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                if let note { Text(note).fontWeight(.heavy).fixedSize() }
            }
            .font(.headline)
            .padding(.horizontal, 18).padding(.vertical, 12)
            .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
            .card(mark)
        }
        .buttonStyle(Press())
        .accessibilityValue(mark.spoken)
        .accessibilityAddTraits(mark == .on ? .isSelected : [])
    }
}

struct Ask: View {
    let text: String
    init(_ text: String) { self.text = text }
    var body: some View {
        Text(text).font(.slab(21)).multilineTextAlignment(.center).frame(maxWidth: .infinity)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Centers pieces on lines and starts a new line when one is full.
struct Wrap: Layout {
    var gap: CGFloat = 10

    private func lines(_ width: CGFloat, _ views: Subviews) -> [[(Int, CGSize)]] {
        var out: [[(Int, CGSize)]] = [[]], used: CGFloat = 0
        for i in views.indices {
            let size = views[i].sizeThatFits(.init(width: width, height: nil))
            if used > 0, used + gap + size.width > width { out.append([]); used = 0 }
            used += (used > 0 ? gap : 0) + size.width
            out[out.count - 1].append((i, size))
        }
        return out
    }
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? 320, rows = lines(width, subviews)
        let height = rows.reduce(0) { $0 + ($1.map(\.1.height).max() ?? 0) } + gap * CGFloat(rows.count - 1)
        return CGSize(width: width, height: height)
    }
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var y = bounds.minY
        for row in lines(bounds.width, subviews) {
            var x = bounds.midX - (row.reduce(0) { $0 + $1.1.width } + gap * CGFloat(row.count - 1)) / 2
            let high = row.map(\.1.height).max() ?? 0
            for (i, size) in row {
                subviews[i].place(at: CGPoint(x: x, y: y), proposal: .init(size))
                x += size.width + gap
            }
            y += high + gap
        }
    }
}
