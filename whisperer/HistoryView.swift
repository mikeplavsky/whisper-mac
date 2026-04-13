import SwiftUI
import SwiftData

struct HistoryView: View {
    @Query(sort: \TranscriptionRecord.createdAt, order: .reverse)
    private var records: [TranscriptionRecord]

    @Environment(\.modelContext) private var modelContext

    @State private var selectedRecord: TranscriptionRecord?

    var body: some View {
        Group {
            if let record = selectedRecord {
                TranscriptionDetailView(record: record) {
                    selectedRecord = nil
                }
            } else if records.isEmpty {
                ContentUnavailableView(
                    "No Transcriptions",
                    systemImage: "text.bubble",
                    description: Text("Your transcription history will appear here.")
                )
            } else {
                List {
                    ForEach(records) { record in
                        Button {
                            selectedRecord = record
                        } label: {
                            TranscriptionRowView(record: record)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .contextMenu {
                            Button("Copy") {
                                NSPasteboard.general.clearContents()
                                NSPasteboard.general.setString(record.text, forType: .string)
                            }
                            Divider()
                            Button("Delete", role: .destructive) {
                                modelContext.delete(record)
                                do {
                                    try modelContext.save()
                                } catch {
                                    print("Failed to delete transcription record: \(error.localizedDescription)")
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

struct TranscriptionDetailView: View {
    let record: TranscriptionRecord
    let onBack: () -> Void
    @State private var copyCount = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Button(action: onBack) {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                        Text("Back")
                    }
                }
                .buttonStyle(.borderless)

                Spacer()

                Button {
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.setString(record.text, forType: .string)
                    copyCount += 1
                } label: {
                    Label(copyCount > 0 ? "Copied" : "Copy", systemImage: copyCount > 0 ? "checkmark" : "doc.on.doc")
                }
                .buttonStyle(.borderless)
            }
            .padding(.bottom, 8)

            HStack {
                Text(formattedDate(record.createdAt))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Text("\u{00B7}")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Text(formatDuration(record.durationSeconds))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding(.bottom, 8)

            ScrollView {
                Text(record.text)
                    .font(.body)
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding()
        .task(id: copyCount) {
            guard copyCount > 0 else { return }
            try? await Task.sleep(for: .seconds(2))
            copyCount = 0
        }
    }
}

struct TranscriptionRowView: View {
    let record: TranscriptionRecord

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(record.text)
                .lineLimit(2)
                .font(.body)

            HStack {
                Text(formattedDate(record.createdAt))
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Text("\u{00B7}")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Text(formatDuration(record.durationSeconds))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 2)
    }
}

private func formattedDate(_ date: Date) -> String {
    if Calendar.current.isDateInToday(date) {
        return date.formatted(date: .omitted, time: .shortened)
    } else if Calendar.current.isDateInYesterday(date) {
        return "Yesterday, " + date.formatted(date: .omitted, time: .shortened)
    } else {
        return date.formatted(date: .abbreviated, time: .shortened)
    }
}

private func formatDuration(_ seconds: TimeInterval) -> String {
    let mins = Int(seconds) / 60
    let secs = Int(seconds) % 60
    if mins > 0 {
        return "\(mins)m \(secs)s"
    }
    return "\(secs)s"
}
