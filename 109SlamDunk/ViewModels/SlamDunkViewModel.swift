import Foundation
import Combine

final class SlamDunkViewModel: ObservableObject {
    @Published var players: [Player] = []
    @Published var sessions: [ShootingSession] = []
    @Published var challenges: [Challenge] = []
    @Published var records: [Record] = []
    @Published var selectedPlayerID: UUID?

    var selectedPlayer: Player? {
        players.first(where: { $0.id == selectedPlayerID })
    }

    var totalShots: Int { players.reduce(0) { $0 + $1.totalShots } }

    var totalPoints: Int {
        players.flatMap(\.shots)
            .filter { $0.result == .made }
            .reduce(0) { $0 + $1.zone.points }
    }

    var overallPercentage: Double {
        let total = totalShots
        let made = players.reduce(0) { $0 + $1.madeShots }
        guard total > 0 else { return 0 }
        return Double(made) / Double(total) * 100
    }

    var globalBestStreak: Int {
        var maxStreak = 0
        var currentStreak = 0
        for shot in players.flatMap(\.shots).sorted(by: { $0.date < $1.date }) {
            if shot.result == .made {
                currentStreak += 1
                maxStreak = max(maxStreak, currentStreak)
            } else {
                currentStreak = 0
            }
        }
        return maxStreak
    }

    struct WeeklyProgress: Identifiable {
        let id = UUID()
        let day: String
        let percentage: Double
    }

    struct TopPlayer: Identifiable {
        let id: UUID
        let name: String
        let percentage: Double
        let shots: Int
    }

    var weeklyProgress: [WeeklyProgress] {
        let calendar = Calendar.current
        let today = Date()
        let weekDays = (0..<7)
            .compactMap { calendar.date(byAdding: .day, value: -$0, to: today) }
            .reversed()

        return weekDays.map { date in
            let dayShots = players.flatMap(\.shots).filter { calendar.isDate($0.date, inSameDayAs: date) }
            let made = dayShots.filter { $0.result == .made }.count
            let total = dayShots.count
            let percentage = total > 0 ? Double(made) / Double(total) * 100 : 0

            let formatter = DateFormatter()
            formatter.dateFormat = "E"
            return WeeklyProgress(day: formatter.string(from: date), percentage: percentage)
        }
    }

    var topPlayers: [TopPlayer] {
        players
            .filter { $0.totalShots > 0 }
            .map { TopPlayer(id: $0.id, name: $0.name, percentage: $0.fieldGoalPercentage, shots: $0.totalShots) }
            .sorted { $0.percentage > $1.percentage }
            .prefix(5)
            .map { $0 }
    }

    func shotStats(for player: Player?, zone: ShotZone) -> (total: Int, made: Int, percentage: Double) {
        guard let player else { return (0, 0, 0) }
        let zoneShots = player.shots.filter { $0.zone == zone }
        let total = zoneShots.count
        let made = zoneShots.filter { $0.result == .made }.count
        let percentage = total > 0 ? Double(made) / Double(total) * 100 : 0
        return (total, made, percentage)
    }

    func recentShots(for player: Player?) -> [Shot] {
        guard let player else { return [] }
        return Array(player.shots.sorted { $0.date > $1.date }.prefix(20))
    }

    func bestStreak(for player: Player?) -> Int {
        guard let player else { return 0 }
        var maxStreak = 0
        var currentStreak = 0

        for shot in player.shots.sorted(by: { $0.date < $1.date }) {
            if shot.result == .made {
                currentStreak += 1
                maxStreak = max(maxStreak, currentStreak)
            } else {
                currentStreak = 0
            }
        }

        return maxStreak
    }

    func selectPlayer(_ player: Player?) {
        selectedPlayerID = player?.id
    }

    func addPlayer(name: String, number: Int?, position: String?) {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return }

        let newPlayer = Player(
            id: UUID(),
            name: trimmedName,
            number: number,
            position: position,
            isFavorite: false,
            createdAt: Date(),
            shots: []
        )

        players.append(newPlayer)
        if selectedPlayerID == nil {
            selectedPlayerID = newPlayer.id
        }
        saveToUserDefaults()
    }

    func deletePlayer(_ player: Player) {
        players.removeAll { $0.id == player.id }
        if selectedPlayerID == player.id {
            selectedPlayerID = players.first?.id
        }
        saveToUserDefaults()
    }

    func toggleFavoritePlayer(_ player: Player) {
        guard let index = players.firstIndex(where: { $0.id == player.id }) else { return }
        players[index].isFavorite.toggle()
        saveToUserDefaults()
    }

    func addShot(to playerId: UUID, zone: ShotZone, result: ShotResult, isGameShot: Bool, notes: String?) {
        guard let playerIndex = players.firstIndex(where: { $0.id == playerId }) else { return }

        let cleanNotes = notes?.trimmingCharacters(in: .whitespacesAndNewlines)
        let shot = Shot(
            id: UUID(),
            date: Date(),
            zone: zone,
            result: result,
            playerName: players[playerIndex].name,
            isGameShot: isGameShot,
            notes: cleanNotes?.isEmpty == true ? nil : cleanNotes
        )

        players[playerIndex].shots.append(shot)
        updateChallenges(with: shot)
        checkRecords(for: playerId, with: shot)
        saveToUserDefaults()
    }

    func deleteShot(_ shot: Shot) {
        for index in players.indices {
            players[index].shots.removeAll { $0.id == shot.id }
        }
        saveToUserDefaults()
    }

    func addSession(_ session: ShootingSession) {
        sessions.append(session)
        for shot in session.shots {
            addShot(to: session.playerId, zone: shot.zone, result: shot.result, isGameShot: false, notes: shot.notes)
        }
        saveToUserDefaults()
    }

    func deleteSession(_ session: ShootingSession) {
        sessions.removeAll { $0.id == session.id }
        saveToUserDefaults()
    }

    func addChallenge(_ challenge: Challenge) {
        challenges.append(challenge)
        saveToUserDefaults()
    }

    func deleteChallenge(_ challenge: Challenge) {
        challenges.removeAll { $0.id == challenge.id }
        saveToUserDefaults()
    }

    func completeChallenge(_ challenge: Challenge) {
        guard let index = challenges.firstIndex(where: { $0.id == challenge.id }) else { return }
        challenges[index].isCompleted = true
        saveToUserDefaults()
    }

    private func updateChallenges(with shot: Shot) {
        for index in challenges.indices where !challenges[index].isCompleted {
            if let zone = challenges[index].zone, shot.zone != zone {
                continue
            }
            if shot.result == .made {
                challenges[index].progress += 1
                if challenges[index].progress >= challenges[index].target {
                    challenges[index].isCompleted = true
                }
            }
        }
    }

    private func checkRecords(for playerId: UUID, with shot: Shot) {
        guard let player = players.first(where: { $0.id == playerId }) else { return }

        let zoneShots = player.shots.filter { $0.zone == shot.zone }.sorted { $0.date < $1.date }
        var currentStreak = 0

        for zoneShot in zoneShots.reversed() {
            if zoneShot.result == .made {
                currentStreak += 1
            } else {
                break
            }
        }

        let existingRecord = records.first { $0.playerId == playerId && $0.zone == shot.zone }

        if currentStreak > (existingRecord?.consecutiveMade ?? 0) {
            let newRecord = Record(
                id: existingRecord?.id ?? UUID(),
                playerId: playerId,
                playerName: player.name,
                zone: shot.zone,
                consecutiveMade: currentStreak,
                totalMade: zoneShots.filter { $0.result == .made }.count,
                date: Date()
            )

            if let existingRecord {
                if let index = records.firstIndex(where: { $0.id == existingRecord.id }) {
                    records[index] = newRecord
                }
            } else {
                records.append(newRecord)
            }
        }
    }

    private let playersKey = "slamdunk_players"
    private let sessionsKey = "slamdunk_sessions"
    private let challengesKey = "slamdunk_challenges"
    private let recordsKey = "slamdunk_records"

    func saveToUserDefaults() {
        if let encoded = try? JSONEncoder().encode(players) {
            UserDefaults.standard.set(encoded, forKey: playersKey)
        }
        if let encoded = try? JSONEncoder().encode(sessions) {
            UserDefaults.standard.set(encoded, forKey: sessionsKey)
        }
        if let encoded = try? JSONEncoder().encode(challenges) {
            UserDefaults.standard.set(encoded, forKey: challengesKey)
        }
        if let encoded = try? JSONEncoder().encode(records) {
            UserDefaults.standard.set(encoded, forKey: recordsKey)
        }
    }

    func loadFromUserDefaults() {
        if let data = UserDefaults.standard.data(forKey: playersKey),
           let decoded = try? JSONDecoder().decode([Player].self, from: data) {
            players = decoded
        }

        if let data = UserDefaults.standard.data(forKey: sessionsKey),
           let decoded = try? JSONDecoder().decode([ShootingSession].self, from: data) {
            sessions = decoded
        }

        if let data = UserDefaults.standard.data(forKey: challengesKey),
           let decoded = try? JSONDecoder().decode([Challenge].self, from: data) {
            challenges = decoded
        }

        if let data = UserDefaults.standard.data(forKey: recordsKey),
           let decoded = try? JSONDecoder().decode([Record].self, from: data) {
            records = decoded
        }

        selectedPlayerID = players.first?.id
    }
}
