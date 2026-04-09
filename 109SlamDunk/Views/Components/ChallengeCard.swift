import SwiftUI

struct ChallengeCard: View {
    let challenge: Challenge

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(challenge.name)
                    .foregroundColor(.black)
                    .font(.headline)

                Spacer()

                if challenge.isCompleted {
                    Text("Completed")
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.slamAccent.opacity(0.1))
                        .foregroundColor(.slamAccent)
                        .cornerRadius(8)
                }
            }

            if let zone = challenge.zone {
                Text("Zone: \(zone.rawValue)")
                    .font(.caption)
                    .foregroundColor(.gray)
            }

            HStack {
                Text("Progress:")
                    .font(.caption)
                    .foregroundColor(.gray)

                Text("\(challenge.progress)/\(challenge.target)")
                    .font(.caption)
                    .foregroundColor(.slamAccent)
                    .bold()
            }

            ProgressView(value: Double(challenge.progress), total: Double(max(challenge.target, 1)))
                .tint(.slamAccent)

            if let deadline = challenge.deadline {
                Text("Until \(formattedShortDate(deadline))")
                    .font(.caption2)
                    .foregroundColor(.gray)
            }
        }
        .padding()
        .slamCardStyle()
    }
}
