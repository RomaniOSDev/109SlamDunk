import SwiftUI

struct ShotRow: View {
    let shot: Shot

    var body: some View {
        HStack {
            Image(systemName: shot.result.icon)
                .foregroundColor(shot.result.color)
                .font(.title2)

            VStack(alignment: .leading) {
                Text(shot.zone.rawValue)
                    .foregroundColor(.black)
                    .font(.headline)

                Text("\(shot.zone.points) pts")
                    .font(.caption)
                    .foregroundColor(.gray)
            }

            Spacer()

            Text(formattedTime(shot.date))
                .font(.caption)
                .foregroundColor(.gray)

            if shot.isGameShot {
                Text("Game")
                    .font(.caption2)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.slamAccent.opacity(0.1))
                    .foregroundColor(.slamAccent)
                    .cornerRadius(4)
            }
        }
        .padding()
        .slamCardStyle()
    }
}
