import AVFoundation
import SwiftUI
import SwiftData

struct ContentView: View {
    let keyboardMonitor: KeyboardMonitor
    let statusBarManager: StatusBarManager

    @Environment(\.modelContext) private var modelContext

    @State private var isRecording = false
    @State private var audioRecorder: AVAudioRecorder?
    @State private var microphonePermissionGranted = false
    @State private var transcription: String = ""
    @State private var isTranscribing = false
    @State private var errorMessage: String?
    @State private var showHistory = false
    private func updateCredentials(forAzure: Bool) {
        if forAzure {
            serviceURL = UserDefaults.standard.string(forKey: "AZURE_OPENAI_ENDPOINT") ?? ""
            apiKey = KeychainManager.shared.azureOpenAIKey ?? ""
        } else {
            serviceURL = UserDefaults.standard.string(forKey: "TRANSCRIPTION_SERVICE_URL") ?? "https://api.openai.com/v1/audio/transcriptions"
            apiKey = KeychainManager.shared.openAIKey ?? ""
        }
    }
    
    @State private var isUsingAzure: Bool = UserDefaults.standard.bool(forKey: "IS_USING_AZURE")
    @State private var apiKey: String = {
        let isUsingAzure = UserDefaults.standard.bool(forKey: "IS_USING_AZURE")
        if isUsingAzure {
            return KeychainManager.shared.azureOpenAIKey ?? ""
        }
        return KeychainManager.shared.openAIKey ?? ""
    }()
    @State private var serviceURL: String = {
        let isUsingAzure = UserDefaults.standard.bool(forKey: "IS_USING_AZURE")
        if isUsingAzure {
            return UserDefaults.standard.string(forKey: "AZURE_OPENAI_ENDPOINT") ?? ""
        }
        return UserDefaults.standard.string(forKey: "TRANSCRIPTION_SERVICE_URL") ?? "https://api.openai.com/v1/audio/transcriptions"
    }()
    @State private var showSettings: Bool = false
    @State private var tempApiKey: String = ""

    init(keyboardMonitor: KeyboardMonitor, statusBarManager: StatusBarManager) {
        self.keyboardMonitor = keyboardMonitor
        self.statusBarManager = statusBarManager
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                Button(action: { showHistory.toggle() }) {
                    Image(systemName: showHistory ? "mic" : "clock.arrow.circlepath")
                }
                .buttonStyle(.borderless)
                .accessibilityLabel(showHistory ? "Show recorder" : "Show history")
                .help(showHistory ? "Show recorder" : "Show history")
            }
            .padding(.horizontal)
            .padding(.top, 8)

            if showHistory {
                HistoryView()
            } else {
                mainContentView
            }
        }
        .padding()
        .background(
            WindowAccessor { window in
                guard let window else { return }
                DispatchQueue.main.async {
                    (NSApplication.shared.delegate as? AppDelegate)?.attachWindowIfNeeded(window)
                }
            }
        )
        .onAppear {
            // Migrate API keys from UserDefaults to Keychain on first run
            KeychainManager.shared.migrateFromUserDefaults()

            setupKeyboardMonitor()
            checkMicrophonePermission()

            // Re-check apiKey after migration
            if apiKey.isEmpty {
                let isAzure = UserDefaults.standard.bool(forKey: "IS_USING_AZURE")
                apiKey = isAzure ? (KeychainManager.shared.azureOpenAIKey ?? "") : (KeychainManager.shared.openAIKey ?? "")
            }
            showSettings = apiKey.isEmpty || serviceURL.isEmpty

            statusBarManager.setClearAPIKeyCallback {
                DispatchQueue.main.async {
                    apiKey = ""
                    tempApiKey = ""
                    KeychainManager.shared.openAIKey = nil
                    KeychainManager.shared.azureOpenAIKey = nil
                    UserDefaults.standard.removeObject(forKey: "TRANSCRIPTION_SERVICE_URL")
                    UserDefaults.standard.removeObject(forKey: "AZURE_OPENAI_ENDPOINT")
                    serviceURL = UserDefaults.standard.bool(forKey: "IS_USING_AZURE") ? "" : "https://api.openai.com/v1/audio/transcriptions"
                    showSettings = true
                }
            }
        }
    }

    private var mainContentView: some View {
        VStack(spacing: 20) {
            Toggle("Use Azure OpenAI", isOn: Binding(
                get: { isUsingAzure },
                set: { newValue in
                    isUsingAzure = newValue
                    UserDefaults.standard.set(newValue, forKey: "IS_USING_AZURE")
                    
                    updateCredentials(forAzure: newValue)
                    showSettings = apiKey.isEmpty || serviceURL.isEmpty
                }
            ))
            .padding()
            
            if showSettings {
                VStack(spacing: 10) {
                    TextField(isUsingAzure ? "Azure Endpoint URL" : "Service URL", text: $serviceURL)
                        .textFieldStyle(.roundedBorder)
                        .padding()

                    SecureField(isUsingAzure ? "Azure API Key" : "OpenAI API Key", text: $tempApiKey)
                        .textFieldStyle(.roundedBorder)
                        .textContentType(.password)
                        .privacySensitive(true)
                        .padding()

                    Button("Save") {
                        apiKey = tempApiKey
                        if isUsingAzure {
                            KeychainManager.shared.azureOpenAIKey = apiKey
                            UserDefaults.standard.set(serviceURL, forKey: "AZURE_OPENAI_ENDPOINT")
                        } else {
                            KeychainManager.shared.openAIKey = apiKey
                            UserDefaults.standard.set(serviceURL, forKey: "TRANSCRIPTION_SERVICE_URL")
                        }
                        showSettings = false
                        tempApiKey = ""
                    }
                    .disabled(tempApiKey.isEmpty || serviceURL.isEmpty)
                }
            }

            Image(systemName: isRecording ? "mic.fill" : "mic")
                .imageScale(.large)
                .foregroundStyle(.tint)

            if !microphonePermissionGranted {
                Button("Request Microphone Access") {
                    requestMicrophoneAccess()
                }
                .padding()
            } else {
                if !transcription.isEmpty && !isTranscribing {
                    Text(transcription)
                        .padding()
                        .background(Color.gray.opacity(0.2))
                        .cornerRadius(8)
                        .textSelection(.enabled)
                }

                if isTranscribing {
                    ProgressView("Transcribing...")
                }

                if let error = errorMessage {
                    Text(error)
                        .foregroundColor(.red)
                        .padding()
                }
            }

            Spacer()
            Text("v\(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "?") (\(Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "?"))")
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }

    private func setupKeyboardMonitor() {
        keyboardMonitor.onGlobeKeyPress = { isGlobePressed, _ in
            Task { @MainActor in
                guard microphonePermissionGranted && !apiKey.isEmpty && !serviceURL.isEmpty else { return }

                if isRecording && !isGlobePressed {
                    isRecording = false
                    stopRecording()
                } else if !isRecording && isGlobePressed {
                    isRecording = true
                    startRecording()
                }

                statusBarManager.setRecording(isRecording)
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
        let fileName = "whisperer-recording-\(UUID().uuidString).m4a"
        let directory = FileManager.default.temporaryDirectory
        let fileURL = directory.appendingPathComponent(fileName)
        let settings =
            [
                AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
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
        } catch {
            Task { @MainActor in
                errorMessage =
                    "Failed to start recording: \(error.localizedDescription)"
                resetRecordingState()
            }
        }
    }

    private func resetRecordingState() {
        isTranscribing = false
        statusBarManager.setTranscribing(false)
    }

    func stopRecording() {
        print("Stopping recording...")
        let duration = audioRecorder?.currentTime ?? 0
        audioRecorder?.stop()
        let recordingURL = audioRecorder?.url
        audioRecorder = nil

        guard let fileURL = recordingURL else {
            Task { @MainActor in
                errorMessage = "No recording file found"
                resetRecordingState()
            }
            return
        }

        guard !apiKey.isEmpty else {
            Task { @MainActor in
                errorMessage = "API key not set"
                resetRecordingState()
            }
            return
        }
        
        guard !serviceURL.isEmpty else {
            Task { @MainActor in
                errorMessage = "Service URL not set"
                resetRecordingState()
            }
            return
        }

        isTranscribing = true
        statusBarManager.setTranscribing(true)

        let config = TranscriptionConfig(
            url: serviceURL,
            apiKey: apiKey
        )
        let transcriptionService = TranscriptionService(config: config)

        Task {
            defer {
                try? FileManager.default.removeItem(at: fileURL)
                Task { @MainActor in
                    resetRecordingState()
                }
            }

            do {
                let transcriptionText = try await transcriptionService.transcribe(
                    audioFileURL: fileURL)

                await MainActor.run {
                    transcription = transcriptionText
                    errorMessage = nil
                    KeyboardManager.typeText(transcriptionText)

                    let record = TranscriptionRecord(text: transcriptionText, durationSeconds: duration)
                    modelContext.insert(record)
                    do {
                        try modelContext.save()
                    } catch {
                        print("Failed to save transcription record: \(error.localizedDescription)")
                    }
                }
            } catch TranscriptionError.invalidAPIKey {
                await MainActor.run {
                    errorMessage =
                        "Invalid API key. Please check your API key."
                    KeyboardManager.typeText(errorMessage!)
                }
            } catch TranscriptionError.serverError(let errorString) {
                await MainActor.run {
                    errorMessage =
                        "Server error: \(errorString)"
                    KeyboardManager.typeText(errorMessage!)
                }
            } catch TranscriptionError.timeout {
                await MainActor.run {
                    errorMessage = "Request timed out. Please try again."
                    KeyboardManager.typeText(errorMessage!)
                }
            } catch TranscriptionError.networkError(let error) {
                await MainActor.run {
                    errorMessage =
                        "Network error: \(error.localizedDescription)"
                    KeyboardManager.typeText(errorMessage!)
                }
            } catch {
                await MainActor.run {
                    errorMessage =
                        "Transcription failed: \(error.localizedDescription)"
                    KeyboardManager.typeText(errorMessage!)
                }
            }
        }
    }
}
