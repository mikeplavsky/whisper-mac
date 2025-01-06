import AVFoundation
import SwiftUI

struct ContentView: View {
    @State private var isRecording = false
    @State private var audioRecorder: AVAudioRecorder?
    @State private var microphonePermissionGranted = false
    @State private var transcription: String = ""
    @State private var isTranscribing = false
    @State private var errorMessage: String?
    @State private var apiKey: String =
        UserDefaults.standard.string(forKey: "OPENAI_API_KEY") ?? ""
    @State private var showApiKeyInput: Bool = false
    @State private var tempApiKey: String = ""

    private let keyboardMonitor = KeyboardMonitor()
    private let statusBarManager = StatusBarManager()

    var body: some View {
        VStack(spacing: 20) {
            if showApiKeyInput {
                VStack(spacing: 10) {
                    SecureField("Enter OpenAI API Key", text: $tempApiKey)
                        .textFieldStyle(.roundedBorder)
                        .textContentType(.password)
                        .privacySensitive(true)
                        .padding()

                    Button("Save API Key") {
                        apiKey = tempApiKey
                        UserDefaults.standard.set(
                            apiKey, forKey: "OPENAI_API_KEY")
                        showApiKeyInput = false
                        tempApiKey = ""
                    }
                    .disabled(tempApiKey.isEmpty)
                }
            }

            Image(systemName: isRecording ? "mic.fill" : "mic")
                .imageScale(.large)
                .foregroundStyle(.tint)
            Text("Whisperer")
            Text("Press the Globe key (fn) to start/stop recording")
                .font(.caption)
                .foregroundColor(.secondary)

            if !microphonePermissionGranted {
                Button("Request Microphone Access") {
                    requestMicrophoneAccess()
                }
                .padding()
            } else {
                if !transcription.isEmpty {
                    Text("Transcription:")
                        .font(.headline)
                    Text(transcription)
                        .padding()
                        .background(Color.gray.opacity(0.2))
                        .cornerRadius(8)
                }

                if isTranscribing {
                    ProgressView("Transcribing...")
                }

                if let error = errorMessage {
                    Text(error)
                        .foregroundColor(.red)
                        .padding()
                }

                if !apiKey.isEmpty {
                    Button("Clear API Key") {
                        apiKey = ""
                        tempApiKey = ""
                        UserDefaults.standard.removeObject(
                            forKey: "OPENAI_API_KEY")
                        showApiKeyInput = true
                    }
                    .padding()
                } else {
                    Button("Set API Key") {
                        showApiKeyInput = true
                    }
                    .padding()
                }
            }
        }
        .padding()
        .onAppear {
            checkMicrophonePermission()
            showApiKeyInput = apiKey.isEmpty
            setupKeyboardMonitor()
        }
    }

    private func setupKeyboardMonitor() {
        keyboardMonitor.onGlobeKeyPress = {
            guard microphonePermissionGranted && !apiKey.isEmpty else { return }

            // Bring window to front without activating it
            if let window = NSApplication.shared.windows.first {
                window.level = .floating
                window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
                window.orderFrontRegardless()
                
                // Ensure the previous app stays active
                if let previousApp = NSWorkspace.shared.frontmostApplication, 
                   previousApp.bundleIdentifier != NSRunningApplication.current.bundleIdentifier {
                    previousApp.activate(options: [])
                }
            }

            if isRecording {
                stopRecording()
            } else {
                startRecording()
            }
        }
    }

    private func checkMicrophonePermission() {
        switch AVCaptureDevice.authorizationStatus(for: .audio) {
        case .authorized:
            microphonePermissionGranted = true
        case .notDetermined, .denied, .restricted:
            microphonePermissionGranted = false
        @unknown default:
            microphonePermissionGranted = false
        }
    }

    private func requestMicrophoneAccess() {
        AVCaptureDevice.requestAccess(for: .audio) { granted in
            DispatchQueue.main.async {
                microphonePermissionGranted = granted
            }
        }
    }

    func startRecording() {
        print("Starting recording...")
        let fileName = "recording.wav"
        let directory = FileManager.default.homeDirectoryForCurrentUser
        let fileURL = directory.appendingPathComponent(fileName)
        let settings =
            [
                AVFormatIDKey: Int(kAudioFormatLinearPCM),
                AVSampleRateKey: 16000,
                AVNumberOfChannelsKey: 1,
                AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue,
            ] as [String: Any]

        do {
            audioRecorder = try AVAudioRecorder(
                url: fileURL, settings: settings)
            audioRecorder?.prepareToRecord()
            audioRecorder?.record()
            errorMessage = nil
            isRecording = true  // Update state immediately since we're already on main thread
            statusBarManager.setRecording(true)
        } catch {
            errorMessage =
                "Failed to start recording: \(error.localizedDescription)"
            isRecording = false  // Update state immediately since we're already on main thread
            statusBarManager.setRecording(false)
        }
    }

    func stopRecording() {
        print("Stopping recording...")
        audioRecorder?.stop()
        let recordingURL = audioRecorder?.url
        audioRecorder = nil
        isRecording = false  // Update state immediately since we're already on main thread
        statusBarManager.setRecording(false)

        guard let fileURL = recordingURL else {
            errorMessage = "No recording file found"
            return
        }

        guard !apiKey.isEmpty else {
            errorMessage = "OpenAI API key not set"
            return
        }

        isTranscribing = true
        let transcriptionService = TranscriptionService(apiKey: apiKey)

        Task {
            do {
                let transcriptionText =
                    try await transcriptionService.transcribe(
                        audioFileURL: fileURL)
                await MainActor.run {
                    transcription = transcriptionText
                    isTranscribing = false
                    errorMessage = nil
                    KeyboardManager.typeText(transcriptionText)
                }
            } catch TranscriptionError.invalidAPIKey {
                await MainActor.run {
                    errorMessage =
                        "Invalid API key. Please check your OpenAI API key."
                    isTranscribing = false
                }
            } catch {
                await MainActor.run {
                    errorMessage =
                        "Transcription failed: \(error.localizedDescription)"
                    isTranscribing = false
                }
            }
        }
    }
}
