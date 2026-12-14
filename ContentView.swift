
import SwiftUI

enum Sport: String, CaseIterable {
    case nba = "NBA"
    case nfl = "NFL"
}

enum PickDirection: String, CaseIterable {
    case over = "Over"
    case under = "Under"
}

struct ParlayPick: Identifiable {
    let id = UUID()
    var player: String
    var matchup: String
    var market: String
    var line: Double
    var direction: PickDirection
    var probability: Double
}

struct ContentView: View {
    @State private var sport: Sport = .nba
    @State private var picks: [ParlayPick] = []
    @State private var selectedPicks: Set<UUID> = []

    @State private var player = ""
    @State private var matchup = ""
    @State private var market = "Points"
    @State private var line = ""
    @State private var probability = "55"
    @State private var direction: PickDirection = .over

    private let markets = [
        "Points", "Rebounds", "Assists",
        "Three Pointers", "Passing Yards",
        "Receiving Yards", "Rushing Yards",
        "Touchdowns"
    ]

    private var selected: [ParlayPick] {
        picks.filter { selectedPicks.contains($0.id) }
    }

    private var combinedProbability: Double {
        guard !selected.isEmpty else { return 0 }

        return selected.reduce(1.0) {
            $0 * ($1.probability / 100)
        } * 100
    }

    private var fairOdds: Double {
        guard combinedProbability > 0 else { return 0 }
        return 100 / combinedProbability
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.04, green: 0.06, blue: 0.10)
                    .ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 22) {
                        header
                        sportSelector
                        probabilityCard
                        addPickSection
                        pickList
                        parlaySection
                        disclaimer
                    }
                    .padding()
                }
            }
            .preferredColorScheme(.dark)
            .navigationBarHidden(true)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("PARLAY")
                    .font(.system(size: 30, weight: .black))
                    .foregroundColor(.white)

                Text("IQ")
                    .font(.system(size: 30, weight: .black))
                    .foregroundColor(.green)
            }

            Text("SPORTS ANALYTICS & PARLAY BUILDER")
                .font(.caption)
                .foregroundColor(.gray)
        }
        .padding(.top, 12)
    }

    private var sportSelector: some View {
        HStack(spacing: 12) {
            ForEach(Sport.allCases, id: \.self) { item in
                Button {
                    sport = item
                } label: {
                    Text(item.rawValue)
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            sport == item
                            ? Color.green
                            : Color.white.opacity(0.08)
                        )
                        .foregroundColor(
                            sport == item ? .black : .white
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
        }
    }

    private var probabilityCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("YOUR PARLAY ANALYSIS")
                .font(.caption)
                .foregroundColor(.gray)

            Text("\(selected.count) Selected Picks")
                .font(.title2.bold())

            HStack {
                VStack(alignment: .leading) {
                    Text("Combined Probability")
                        .font(.caption)
                        .foregroundColor(.gray)

                    Text(
                        selected.isEmpty
                        ? "--"
                        : String(format: "%.2f%%", combinedProbability)
                    )
                    .font(.system(size: 27, weight: .bold))
                    .foregroundColor(.green)
                }

                Spacer()

                VStack(alignment: .trailing) {
                    Text("Illustrative Fair Odds")
                        .font(.caption)
                        .foregroundColor(.gray)

                    Text(
                        selected.isEmpty
                        ? "--"
                        : String(format: "%.2fx", fairOdds)
                    )
                    .font(.title2.bold())
                }
            }
        }
        .padding()
        .background(Color.white.opacity(0.07))
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }

    private var addPickSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("ADD A PLAYER PROP")
                .font(.headline)

            Group {
                inputField("Player Name", text: $player)
                inputField("Matchup", text: $matchup)

                VStack(alignment: .leading, spacing: 6) {
                    Text("Market")
                        .font(.caption)
                        .foregroundColor(.gray)

                    Picker("Market", selection: $market) {
                        ForEach(markets, id: \.self) {
                            Text($0).tag($0)
                        }
                    }
                    .pickerStyle(.menu)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(8)
                    .background(Color.white.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }

                inputField("Prop Line", text: $line)
                    .keyboardType(.decimalPad)

                inputField(
                    "Your Estimated Probability (%)",
                    text: $probability
                )
                .keyboardType(.decimalPad)
            }

            Picker("Direction", selection: $direction) {
                ForEach(PickDirection.allCases, id: \.self) {
                    Text($0.rawValue).tag($0)
                }
            }
            .pickerStyle(.segmented)

            Button(action: addPick) {
                Text("ADD PICK")
                    .fontWeight(.bold)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.green)
                    .foregroundColor(.black)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
        .padding()
        .background(Color.white.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }

    private func inputField(
        _ title: String,
        text: Binding<String>
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption)
                .foregroundColor(.gray)

            TextField(title, text: text)
                .padding(12)
                .background(Color.white.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 10))
        }
    }

    private var pickList: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("YOUR PICKS")
                .font(.headline)

            if picks.isEmpty {
                Text("No picks added yet.")
                    .foregroundColor(.gray)
            }

            ForEach(picks) { pick in
                HStack(spacing: 10) {
                    Button {
                        togglePick(pick)
                    } label: {
                        Image(
                            systemName: selectedPicks.contains(pick.id)
                            ? "checkmark.circle.fill"
                            : "circle"
                        )
                        .foregroundColor(.green)
                        .font(.title2)
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text(pick.player)
                            .fontWeight(.bold)

                        Text(
                            "\(pick.matchup) • \(pick.market)"
                        )
                        .font(.caption)
                        .foregroundColor(.gray)

                        Text(
                            "\(pick.direction.rawValue) \(pick.line, specifier: "%.1f")"
                        )
                        .font(.caption)
                    }

                    Spacer()

                    Text(
                        "\(pick.probability, specifier: "%.1f")%"
                    )
                    .foregroundColor(.green)
                    .fontWeight(.bold)

                    Button {
                        deletePick(pick)
                    } label: {
                        Image(systemName: "trash")
                            .foregroundColor(.red)
                    }
                }
                .padding()
                .background(Color.white.opacity(0.06))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
    }

    private var parlaySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("PARLAY BUILDER")
                .font(.headline)

            Text("Selected legs: \(selected.count)")
                .foregroundColor(.gray)

            Button {
                selectedPicks.removeAll()
            } label: {
                Text("CLEAR PARLAY")
                    .fontWeight(.bold)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.red.opacity(0.8))
                    .foregroundColor(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
    }

    private var disclaimer: some View {
        Text("""
        PARLAYIQ EDUCATIONAL ESTIMATES

        Probabilities are user-entered estimates, not verified predictions.
        Multiplying individual probabilities assumes independent outcomes.
        Picks from the same game may be correlated, so actual combined
        probability can differ substantially. No outcome is guaranteed.
        """)
        .font(.caption2)
        .foregroundColor(.gray)
        .padding(.vertical)
    }

    private func addPick() {
        guard
            !player.trimmingCharacters(in: .whitespaces).isEmpty,
            !matchup.trimmingCharacters(in: .whitespaces).isEmpty,
            let parsedLine = Double(line),
            let parsedProbability = Double(probability),
            parsedProbability > 0,
            parsedProbability < 100
        else {
            return
        }

        let newPick = ParlayPick(
            player: player,
            matchup: matchup,
            market: market,
            line: parsedLine,
            direction: direction,
            probability: parsedProbability
        )

        picks.append(newPick)

        player = ""
        matchup = ""
        line = ""
        probability = "55"
    }

    private func togglePick(_ pick: ParlayPick) {
        if selectedPicks.contains(pick.id) {
            selectedPicks.remove(pick.id)
        } else {
            selectedPicks.insert(pick.id)
        }
    }

    private func deletePick(_ pick: ParlayPick) {
        picks.removeAll { $0.id == pick.id }
        selectedPicks.remove(pick.id)
    }
}
