import SwiftUI

struct SessionCard: View {
    let session: ShootingSession

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(session.playerName)
                    .foregroundColor(.black)
                    .font(.headline)

                Spacer()

                Text(formattedDate(session.date))
                    .font(.caption)
                    .foregroundColor(.gray)
            }

            HStack {
                Label("\(session.totalShots) shots", systemImage: "basketball.fill")
                    .font(.caption)
                    .foregroundColor(.gray)

                Spacer()

                Label("\(session.madeShots) made", systemImage: "checkmark.circle.fill")
                    .font(.caption)
                    .foregroundColor(.slamAccent)
            }

            ProgressView(value: session.percentage / 100)
                .tint(.slamAccent)

            Text("Accuracy: \(session.percentage.slamPercentDisplay(fractionDigits: 1))")
                .font(.caption)
                .foregroundColor(.slamAccent)

            if let notes = session.notes, !notes.isEmpty {
                Text(notes)
                    .font(.caption)
                    .foregroundColor(.gray)
                    .lineLimit(1)
            }
        }
        .padding()
        .slamCardStyle()
    }
}
