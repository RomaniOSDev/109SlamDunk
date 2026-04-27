import SwiftUI

struct PlayerCard: View {
    let player: Player

    var body: some View {
        HStack {
            ZStack {
                Circle()
                    .fill(Color.slamAccent.opacity(0.1))
                    .frame(width: 50, height: 50)

                Text(String(player.name.prefix(1)).uppercased())
                    .foregroundColor(.slamAccent)
                    .font(.title2)
                    .bold()
            }

            VStack(alignment: .leading) {
                HStack {
                    Text(player.name)
                        .foregroundColor(.black)
                        .font(.headline)

                    if player.isFavorite {
                        Image(systemName: "star.fill")
                            .foregroundColor(.slamAccent)
                            .font(.caption)
                    }
                }

                if let number = player.number {
                    Text("#\(number)")
                        .font(.caption)
                        .foregroundColor(.gray)
                }

                if let position = player.position, !position.isEmpty {
                    Text(position)
                        .font(.caption)
                        .foregroundColor(.slamAccent)
                }
            }

            Spacer()

            VStack(alignment: .trailing) {
                Text(player.fieldGoalPercentage.slamPercentDisplay(fractionDigits: 1))
                    .foregroundColor(.slamAccent)
                    .font(.title3)
                    .bold()

                Text("\(player.totalShots) shots")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
        .padding()
        .slamCardStyle()
    }
}
