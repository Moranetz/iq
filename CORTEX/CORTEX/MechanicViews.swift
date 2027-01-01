import SwiftUI

/// One question of any kind. It calls `answer` once, then shows what was right.
struct QuestionView: View {
    let round: Round
    let done: Bool
    let answer: (Bool) -> Void

    var body: some View {
        switch round.type {
        case .highlight: HighlightView(round: round, done: done, answer: answer)
        case .scale: ScaleView(round: round, done: done, answer: answer)
        case .chain: OrderView(ask: round.chainPrompt, items: round.steps.map { .init(text: $0.text, order: $0.order) }, pass: round.steps.count, done: done, answer: answer)
        case .persuade: OrderView(ask: "Tap them in the most persuasive order", items: round.blocks.map { .init(text: $0.text, order: $0.order) }, pass: Int((Double(round.blocks.count) * 0.65).rounded(.up)), done: done, answer: answer)
        case .slider: SliderView(round: round, done: done, answer: answer)
        case .rewrite: RewriteView(round: round, done: done, answer: answer)
        case .classic: ClassicView(round: round, done: done, answer: answer)
        }
    }
}

/// Tap the parts that break the argument.
struct HighlightView: View {
    let round: Round
    let done: Bool
    let answer: (Bool) -> Void
    @State private var on: Set<Int> = []

    private func mark(_ i: Int) -> Mark {
        guard done else { return on.contains(i) ? .on : .plain }
        return round.flawIdx.contains(i) ? .right : on.contains(i) ? .wrong : .faded
    }

    var body: some View {
        let need = round.flawIdx.count
        VStack(spacing: 14) {
            Ask(need == 1 ? "Tap the part that breaks it" : "Tap the two parts that break it")
            Wrap {
                ForEach(round.text.indices, id: \.self) { i in
                    Button {
                        SoundManager.shared.tap(); HapticsManager.shared.light()
                        if on.contains(i) { on.remove(i) } else { on.insert(i) }
                    } label: {
                        Text(round.text[i]).font(.title3.weight(.semibold)).multilineTextAlignment(.center)
                            .padding(.horizontal, 16).padding(.vertical, 12).frame(minHeight: 52)
                            .card(mark(i))
                    }
                    .buttonStyle(Press())
                    .accessibilityValue(mark(i).spoken)
                    .accessibilityAddTraits(on.contains(i) ? .isSelected : [])
                }
            }
            .allowsHitTesting(!done)
            if !done { MainButton("Check", enabled: on.count == need) { answer(on == Set(round.flawIdx)) } }
        }
    }
}

/// Put each piece of evidence on a side.
struct ScaleView: View {
    let round: Round
    let done: Bool
    let answer: (Bool) -> Void
    @State private var side: [Int: String] = [:]
    @Environment(\.accessibilityReduceMotion) private var still

    private func weight(_ s: String) -> Int {
        round.cards.indices.reduce(0) { side[$1] == s ? $0 + round.cards[$1].weight : $0 }
    }
    private func mark(_ i: Int, _ s: String) -> Mark {
        guard done else { return side[i] == s ? .on : .plain }
        return round.cards[i].side == s ? .right : side[i] == s ? .wrong : .plain
    }

    var body: some View {
        VStack(spacing: 12) {
            VStack(spacing: 4) {
                Beam(tilt: max(-14, min(14, Double(weight("right") - weight("left")) * 2.4)))
                    .animation(still ? nil : .spring(response: 0.5, dampingFraction: 0.55), value: side)
                HStack { Text(round.leftLabel); Spacer(); Text(round.rightLabel) }.font(.headline)
            }
            .accessibilityHidden(true)
            ForEach(round.cards.indices, id: \.self) { i in
                VStack(alignment: .leading, spacing: 10) {
                    Text(round.cards[i].text).font(.headline)
                    HStack(spacing: 8) {
                        ForEach(["left", "right"], id: \.self) { s in
                            let m = mark(i, s)
                            Button {
                                SoundManager.shared.tap(); HapticsManager.shared.light(); side[i] = s
                            } label: {
                                Text(s == "left" ? round.leftLabel : round.rightLabel)
                                    .font(.callout.weight(.semibold)).foregroundStyle(m.ink)
                                    .frame(maxWidth: .infinity, minHeight: 44)
                                    .background(m == .plain ? Color(hex: 0xF6E2C0) : m.fill, in: RoundedRectangle(cornerRadius: 10))
                                    .overlay { if m == .on { RoundedRectangle(cornerRadius: 10).strokeBorder(P.ink, lineWidth: 3) } }
                            }
                            .buttonStyle(Press())
                            .accessibilityLabel("\(round.cards[i].text): \(s == "left" ? round.leftLabel : round.rightLabel)")
                            .accessibilityValue(m.spoken)
                            .accessibilityAddTraits(m == .on ? .isSelected : [])
                        }
                    }
                }
                .padding(12).frame(maxWidth: .infinity, alignment: .leading).card()
            }
            .allowsHitTesting(!done)
            if !done {
                MainButton("Weigh it", enabled: side.count == round.cards.count) {
                    let right = round.cards.indices.filter { side[$0] == round.cards[$0].side }.count
                    answer(right >= Int((Double(round.cards.count) * 0.6).rounded(.up)))
                }
            }
        }
    }
}

struct Beam: View {
    let tilt: Double
    var body: some View {
        ZStack(alignment: .top) {
            Path { $0.move(to: .init(x: 130, y: 20)); $0.addLine(to: .init(x: 152, y: 92)); $0.addLine(to: .init(x: 108, y: 92)) }
                .fill(Color(hex: 0x8C0070))
            ZStack {
                Capsule().fill(P.yellow).frame(width: 236, height: 10)
                ForEach([-106.0, 106.0], id: \.self) { x in
                    ZStack(alignment: .top) {
                        Path { $0.move(to: .init(x: 40, y: 0)); $0.addLine(to: .init(x: 8, y: 34)); $0.move(to: .init(x: 40, y: 0)); $0.addLine(to: .init(x: 72, y: 34)) }
                            .stroke(Color(hex: 0xFFE894), lineWidth: 3)
                        UnevenRoundedRectangle(bottomLeadingRadius: 15, bottomTrailingRadius: 15).fill(P.yellow).frame(width: 78, height: 16).offset(y: 34)
                    }
                    .frame(width: 80, height: 50).offset(x: x, y: 26)
                }
            }
            .frame(width: 260, height: 40)
            .rotationEffect(.degrees(tilt))
        }
        .frame(width: 260, height: 94)
    }
}

/// Put the pieces in order. Used for consequences and for arguments.
struct OrderView: View {
    struct Item { let text: String; let order: Int }
    let ask: String
    let items: [Item]
    let pass: Int
    let done: Bool
    let answer: (Bool) -> Void
    @State private var order: [Int] = []
    @State private var put: [Int] = []

    var body: some View {
        VStack(spacing: 12) {
            Ask(ask)
            ForEach(Array(put.enumerated()), id: \.element) { at, i in
                let ok = items[i].order == at
                Choice(text: items[i].text, mark: !done ? .on : ok ? .right : .wrong, number: at + 1, note: done && !ok ? "goes \(items[i].order + 1)" : nil) {
                    put.removeAll { $0 == i }
                }
                .accessibilityHint(done ? "" : "Takes it back out")
            }
            if !done {
                ForEach(order.filter { !put.contains($0) }, id: \.self) { i in
                    Choice(text: items[i].text) { put.append(i) }
                }
                if put.count == items.count {
                    MainButton("Check") { answer(put.enumerated().filter { items[$1].order == $0 }.count >= pass) }
                }
            }
        }
        .allowsHitTesting(!done)
        .onAppear { if order.isEmpty { order = items.indices.shuffled() } }
    }
}

/// Guess a number, then see the real one.
struct SliderView: View {
    let round: Round
    let done: Bool
    let answer: (Bool) -> Void
    @State private var value = 75.0 // no answer sits here

    private var unit: String { round.shown == nil ? "%" : "" }

    var body: some View {
        VStack(spacing: 14) {
            Ask(round.question)
            Text("\(Int(value))\(unit)").font(.slab(76)).contentTransition(.numericText())
                .accessibilityHidden(true)
            VStack(spacing: 2) {
                EggSlider(value: $value)
                    .accessibilityElement()
                    .accessibilityLabel("Your guess").accessibilityValue("\(Int(value))\(unit)")
                    .accessibilityAdjustableAction { value = max(0, min(100, value + ($0 == .increment ? 5 : -5))) }
                HStack { Text("0\(unit)"); Spacer(); Text("100\(unit)") }.font(.subheadline.weight(.semibold)).accessibilityHidden(true)
            }
            .allowsHitTesting(!done)
            if done { Ask("You said \(Int(value))\(unit). It's \(round.shown ?? "about \(round.answer)%").") }
            else { MainButton("That's my guess") { answer(abs(Int(value) - round.answer) <= round.tolerance) } }
        }
    }
}

struct EggSlider: View {
    @Binding var value: Double
    var body: some View {
        GeometryReader { g in
            let room = g.size.width - 44
            ZStack(alignment: .leading) {
                Capsule().fill(P.yellow).frame(height: 16)
                Image("EggKnob").resizable().frame(width: 44, height: 56).offset(x: room * value / 100)
            }
            .frame(maxHeight: .infinity)
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0).onChanged { value = (max(0, min(1, ($0.location.x - 22) / room)) * 100).rounded() })
        }
        .frame(height: 58)
    }
}

/// Here is the repair. Which part does it replace?
struct RewriteView: View {
    let round: Round
    let done: Bool
    let answer: (Bool) -> Void
    @State private var pick: Int?

    var body: some View {
        VStack(spacing: 12) {
            Ask("Which part should this replace?")
            Text(round.fixTo).font(.title3.weight(.semibold)).multilineTextAlignment(.center)
                .padding(.horizontal, 16).padding(.vertical, 12).card(done ? .right : .on).padding(.bottom, 4)
            ForEach(round.original.indices, id: \.self) { i in
                let bad = i == round.fixFrom
                Choice(text: round.original[i], mark: !done ? .plain : pick == i && !bad ? .wrong : .faded, struck: done && bad) { pick = i; answer(bad) }
                    .accessibilityHint(done && bad ? "This is the part to replace" : "")
            }
            .allowsHitTesting(!done)
        }
    }
}

struct ClassicView: View {
    let round: Round
    let done: Bool
    let answer: (Bool) -> Void
    @State private var pick: Int?
    @State private var order: [Int] = []

    var body: some View {
        VStack(spacing: 12) {
            Ask(round.prompt)
            ForEach(order, id: \.self) { i in
                let right = i == round.correctAnswer
                Choice(text: round.options[i], mark: !done ? .plain : right ? .right : pick == i ? .wrong : .faded) { pick = i; answer(right) }
            }
            .allowsHitTesting(!done)
        }
        // The right answer is written first in the data, so the four are shown in a new order each time.
        .onAppear { if order.isEmpty { order = round.options.indices.shuffled() } }
    }
}
