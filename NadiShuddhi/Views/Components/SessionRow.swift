import SwiftUI

/// A clean bento row representing a completed practice session in the history list.
public struct SessionRow: View {
    public let session: PracticeSession
    public let sanskritMode: Bool
    
    public init(session: PracticeSession, sanskritMode: Bool) {
        self.session = session
        self.sanskritMode = sanskritMode
    }
    
    // MARK: - Formatters
    private var formattedDate: String {
        let calendar = Calendar.current
        let formatter = DateFormatter()
        
        if calendar.isDateInToday(session.date) {
            formatter.dateStyle = .none
            formatter.timeStyle = .short
            return "Today, \(formatter.string(from: session.date))"
        } else if calendar.isDateInYesterday(session.date) {
            formatter.dateStyle = .none
            formatter.timeStyle = .short
            return "Yesterday, \(formatter.string(from: session.date))"
        } else {
            formatter.dateFormat = "MMM d • h:mm a"
            return formatter.string(from: session.date)
        }
    }
    
    private var formattedDuration: String {
        let minutes = session.totalDuration / 60
        let seconds = session.totalDuration % 60
        
        if minutes == 0 {
            return "\(seconds)s"
        } else if seconds == 0 {
            return "\(minutes)m"
        } else {
            return "\(minutes)m \(seconds)s"
        }
    }
    
    private var ratioString: String {
        if session.holdOutDuration == 0 {
            return "\(session.inhaleDuration):\(session.holdInDuration):\(session.exhaleDuration)"
        } else {
            return "\(session.inhaleDuration):\(session.holdInDuration):\(session.exhaleDuration):\(session.holdOutDuration)"
        }
    }
    
    // MARK: - Body
    public var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(session.practiceType.accentColor.opacity(0.12))
                    .frame(width: 44, height: 44)
                
                Image(systemName: session.practiceType.iconName)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(session.practiceType.accentColor)
            }
            
            VStack(alignment: .leading, spacing: 3) {
                Text(session.practiceType.displayName(sanskritMode: sanskritMode))
                    .font(.system(.subheadline, design: .rounded))
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                Text(formattedDate)
                    .font(.system(.caption, design: .rounded))
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(formattedDuration)
                    .font(.system(.subheadline, design: .rounded))
                    .fontWeight(.bold)
                    .monospacedDigit()
                    .foregroundColor(.primary)
                
                Text("\(session.rounds) rds · \(ratioString)")
                    .font(.system(.caption2, design: .rounded))
                    .fontWeight(.medium)
                    .monospacedDigit()
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(NadiTheme.tertiarySurface)
                    .clipShape(Capsule())
            }
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 14)
        .nadiCard(cornerRadius: 18)
    }
}

#Preview {
    ZStack {
        NadiTheme.groupedBackground.ignoresSafeArea()
        VStack(spacing: 10) {
            SessionRow(
                session: PracticeSession(
                    practiceType: .nadiShodhana,
                    rounds: 6,
                    inhaleDuration: 4,
                    holdInDuration: 4,
                    exhaleDuration: 4,
                    holdOutDuration: 2,
                    totalDuration: 336
                ),
                sanskritMode: false
            )
            SessionRow(
                session: PracticeSession(
                    practiceType: .suryaBhedi,
                    rounds: 8,
                    inhaleDuration: 4,
                    holdInDuration: 4,
                    exhaleDuration: 6,
                    holdOutDuration: 2,
                    totalDuration: 128
                ),
                sanskritMode: true
            )
        }
        .padding()
    }
}
