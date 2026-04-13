import Foundation
import SwiftData

@Model
final class TranscriptionRecord {
    var text: String
    var createdAt: Date
    var durationSeconds: TimeInterval

    init(text: String, createdAt: Date = .now, durationSeconds: TimeInterval) {
        self.text = text
        self.createdAt = createdAt
        self.durationSeconds = durationSeconds
    }
}
