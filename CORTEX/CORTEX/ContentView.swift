import SwiftUI

struct ContentView: View {
    @State private var game = GameState()

    var body: some View {
        Group {
            if game.screen == .home { HomeView(game: game) }
            else if game.isDone { ResultsView(game: game) }
            else { GameView(game: game) }
        }
        .foregroundStyle(.white)
        .background { LinearGradient(colors: [P.field, P.fieldLow], startPoint: .top, endPoint: .bottom).ignoresSafeArea() }
    }
}

/// Every screen scrolls and stays a readable width on iPad.
struct Page<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        ScrollView {
            VStack(spacing: 18) { content }
                .padding(.horizontal, 16).padding(.top, 8).padding(.bottom, 32)
                .frame(maxWidth: 640).frame(maxWidth: .infinity)
        }
        .scrollIndicators(.hidden)
        .safeAreaInset(edge: .top, spacing: 0) { Color.clear.frame(height: 0).background(P.field) } // nothing scrolls behind the clock
    }
}

struct HomeView: View {
    let game: GameState
    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        Page {
            Carton(cobras: 0, total: 5, big: true) {
                Text("Cortex").font(.slab(54)).foregroundStyle(P.red).accessibilityAddTraits(.isHeader)
                Text("Ten questions about bad reasoning. Every mistake hatches a cobra.").font(.headline)
            }
            MainButton("Play") { game.startGame(filter: "all") }
            Button { SoundManager.shared.tap(); game.startDailyChallenge() } label: {
                VStack(spacing: 3) {
                    Text(game.dailyChallengeCompletedToday ? "Today's five are done" : "Today's five").font(.slab(20)).foregroundStyle(P.red)
                    Text(game.dailyChallengeCompletedToday ? "More tomorrow" : "Five questions, three eggs, one try").font(.headline)
                }
                .frame(maxWidth: .infinity).padding(.vertical, 14).card(.on)
            }
            .buttonStyle(Press())
            .disabled(game.dailyChallengeCompletedToday)
            if !game.allConceptsLearned.isEmpty {
                Text("\(game.allConceptsLearned.count) of \(GameState.totalConceptCount) ideas learned" + (game.dailyStreak > 1 ? "\n\(game.dailyStreak) days in a row" : ""))
                    .font(.headline).multilineTextAlignment(.center)
            }
            Ask("Or just one kind")
            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(RoundType.allCases.dropLast(), id: \.self) { kindButton($0) }
            }
            kindButton(.persuade)
        }
    }

    private func kindButton(_ kind: RoundType) -> some View {
        Button { SoundManager.shared.tap(); game.startGame(filter: kind.rawValue) } label: {
            VStack(alignment: .leading, spacing: 3) {
                Text(kind.menuName).font(.slab(18)).foregroundStyle(P.red)
                Text(kind.menuDesc).font(.subheadline.weight(.semibold))
                Spacer(minLength: 0)
            }
            .multilineTextAlignment(.leading)
            .padding(14).frame(maxWidth: .infinity, minHeight: 80, maxHeight: .infinity, alignment: .topLeading).card()
        }
        .buttonStyle(Press())
    }
}

struct GameView: View {
    let game: GameState
    @Environment(\.accessibilityReduceMotion) private var still

    var body: some View {
        let round = game.currentRound
        ScrollViewReader { scroll in
            Page {
                HStack {
                    Button("Leave") { game.goHome() }.frame(minWidth: 60, minHeight: 44, alignment: .leading)
                    Spacer()
                    Text("\(game.roundIndex + 1) of \(game.deck.count)")
                    Spacer()
                    Text("\(game.xp) points").frame(minWidth: 60, alignment: .trailing)
                }
                .font(.headline)
                Carton(cobras: game.eggs - game.hearts, total: game.eggs) {
                    Text(round.type == .classic ? round.q : round.setup).font(.slab(25)).foregroundStyle(P.red)
                        .accessibilityAddTraits(.isHeader)
                    if let under = round.detail.isEmpty ? (round.name.isEmpty ? nil : round.name) : round.detail { Text(under).font(.headline) }
                }
                QuestionView(round: round, done: game.feedback != nil) { game.onResult(correct: $0) }
                if let right = game.feedback { told(round, right).id("told") }
            }
            .onChange(of: game.feedback) { _, now in
                guard now != nil else { return }
                DispatchQueue.main.async { withAnimation(still ? nil : .easeInOut(duration: 0.35)) { scroll.scrollTo("told", anchor: .bottom) } }
            }
        }
        .id(game.roundIndex) // each question starts fresh, at the top
    }

    private func told(_ round: Round, _ right: Bool) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(!right ? "A cobra hatched" : game.streak > 1 ? "Right, \(game.streak) in a row" : "Right")
                .font(.slab(23)).foregroundStyle(right ? P.green : P.red)
            Text("\(Text(round.concept + ".").bold()) \(round.explain.isEmpty ? round.lesson : round.explain)").font(.headline.weight(.medium))
            if round.type == .persuade {
                ForEach(round.blocks.sorted { $0.order < $1.order }) { b in
                    Text("\(Text("\(b.order + 1). \(b.tag.capitalized):").bold()) \(b.text)").font(.callout)
                }
            }
            MainButton(game.isLast ? "See how you did" : "Next") { game.nextRound() }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(18).frame(maxWidth: .infinity, alignment: .leading).card()
        .padding(.bottom, 8)
    }
}

struct ResultsView: View {
    let game: GameState

    var body: some View {
        let cobras = game.eggs - game.hearts
        Page {
            Carton(cobras: cobras, total: game.eggs, big: true) {
                Text(game.hearts == 0 ? "You run a cobra farm" : cobras == 0 ? "No cobras" : cobras == 1 ? "1 cobra" : "\(cobras) cobras")
                    .font(.slab(game.hearts == 0 ? 36 : 46)).foregroundStyle(P.red).accessibilityAddTraits(.isHeader)
                Text("\(game.totalCorrect) of \(game.totalAttempted) right").font(.headline)
            }
            .padding(.top, 20)
            Text("\(game.xp) points" + (game.bestStreak > 1 ? ". Longest run: \(game.bestStreak)" : "")).font(.title3.weight(.semibold))
            if game.isDailyChallenge {
                MainButton("Done for today") { game.goHome() }
            } else {
                MainButton("Play again") { game.playAgain() }
            }
            if !game.conceptsLearned.isEmpty {
                Ask("What you got right")
                Wrap(gap: 8) {
                    ForEach(game.conceptsLearned, id: \.self) {
                        Text($0).font(.callout.weight(.semibold)).foregroundStyle(P.ink)
                            .padding(.horizontal, 12).padding(.vertical, 7).background(P.cream, in: RoundedRectangle(cornerRadius: 10))
                    }
                }
            }
            if !game.isDailyChallenge {
                Button("Pick another game") { game.goHome() }.font(.headline).underline().frame(minHeight: 44)
            }
        }
    }
}

#Preview { ContentView() }
