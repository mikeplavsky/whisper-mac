import AVFoundation
import SwiftUI

struct ContentView: View {
    private static let defaultProofreadSystemMessage =
        "You are a proofreader. Check the provided text for errors and provide the revised version . Return only the improved text without any explanations."

    @State private var isRecording = false
    @State private var audioRecorder: AVAudioRecorder?
    @State private var microphonePermissionGranted = false
    @State private var transcription: String = ""
    @State private var isTranscribing = false
    @State private var isProofreadEnabled = false
    @State private var errorMessage: String?
    private func updateCredentials(forAzure: Bool) {
        if forAzure {
            if let azureEndpoint = UserDefaults.standard.string(forKey: "AZURE_OPENAI_ENDPOINT") {
                serviceURL = azureEndpoint
                apiKey = KeychainManager.shared.azureOpenAIKey ?? ""
            }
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
            return UserDefaults.standard.string(forKey: "AZURE_OPENAI_ENDPOINT") ?? "https://api.openai.com/v1/audio/transcriptions"
        }
        return UserDefaults.standard.string(forKey: "TRANSCRIPTION_SERVICE_URL") ?? "https://api.openai.com/v1/audio/transcriptions"
    }()
    @State private var proofreadSystemMessage: String =
        UserDefaults.standard.string(forKey: "PROOFREAD_SYSTEM_MESSAGE")
        ?? ContentView.defaultProofreadSystemMessage
    @State private var showApiKeyInput: Bool = false
    @State private var tempApiKey: String = ""
    @State private var showProofreadMessageInput: Bool = false
    @State private var tempProofreadMessage: String = ""
    @State private var showEndpointInput: Bool = false
    @State private var tempEndpoint: String = ""

    private let keyboardMonitor = KeyboardMonitor()
    private let statusBarManager = StatusBarManager()

    init() {
        statusBarManager.setShowWindowCallback {
            if let window = NSApplication.shared.windows.first {
                window.makeKeyAndOrderFront(nil)
                NSApplication.shared.activate(ignoringOtherApps: true)
            }
        }
    }

    var body: some View {
        VStack(spacing: 20) {
            Toggle("Use Azure OpenAI", isOn: Binding(
                get: { isUsingAzure },
                set: { newValue in
                    isUsingAzure = newValue
                    UserDefaults.standard.set(newValue, forKey: "IS_USING_AZURE")
                    
                    updateCredentials(forAzure: newValue)
                }
            ))
            .padding()
            
            if showApiKeyInput || showProofreadMessageInput || showEndpointInput {
                if showApiKeyInput {
                    VStack(spacing: 10) {
                        TextField("Service URL", text: $serviceURL)
                            .textFieldStyle(.roundedBorder)
                            .padding()

                        SecureField("API Key", text: $tempApiKey)
                            .textFieldStyle(.roundedBorder)
                            .textContentType(.password)
                            .privacySensitive(true)
                            .padding()

                        Button("Save") {
                            apiKey = tempApiKey
                            KeychainManager.shared.openAIKey = apiKey
                            UserDefaults.standard.set(serviceURL, forKey: "TRANSCRIPTION_SERVICE_URL")
                            showApiKeyInput = false
                            tempApiKey = ""
                        }
                        .disabled(tempApiKey.isEmpty || serviceURL.isEmpty)
                    }
                }

                if showProofreadMessageInput {
                    VStack(spacing: 10) {
                        TextEditor(text: $tempProofreadMessage)
                            .frame(height: 100)
                            .textFieldStyle(.roundedBorder)
                            .padding()

                        Button("Save") {
                            proofreadSystemMessage = tempProofreadMessage
                            UserDefaults.standard.set(
                                proofreadSystemMessage,
                                forKey: "PROOFREAD_SYSTEM_MESSAGE")
                            showProofreadMessageInput = false
                            tempProofreadMessage = ""
                        }
                        .disabled(tempProofreadMessage.isEmpty)
                    }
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
        }
        .padding()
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
            showApiKeyInput = apiKey.isEmpty

            statusBarManager.setClearAPIKeyCallback {
                DispatchQueue.main.async {
                    apiKey = ""
                    tempApiKey = ""
                    KeychainManager.shared.openAIKey = nil
                    KeychainManager.shared.azureOpenAIKey = nil
                    UserDefaults.standard.removeObject(forKey: "TRANSCRIPTION_SERVICE_URL")
                    showApiKeyInput = true
                }
            }

            statusBarManager.setEditProofreadMessageCallback {
                DispatchQueue.main.async {
                    tempProofreadMessage = proofreadSystemMessage
                    showProofreadMessageInput = true
                }
            }
        }
    }

    @State private var isProofreadingMode = false

    private func setupKeyboardMonitor() {
        keyboardMonitor.onGlobeKeyPress = { isGlobePressed, isControlPressed in
            guard microphonePermissionGranted && !apiKey.isEmpty else { return }

            if isRecording && !isGlobePressed {
                isRecording = false
                stopRecording()
            } else if !isRecording && isGlobePressed {
                isRecording = true
                isProofreadingMode = isControlPressed
                startRecording()
            }

            statusBarManager.setRecording(isRecording)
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
        let fileName = "recording.m4a"
        let directory = FileManager.default.homeDirectoryForCurrentUser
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

        isTranscribing = true
        statusBarManager.setTranscribing(true)

        let config = TranscriptionConfig(
            url: serviceURL,
            apiKey: apiKey
        )
        let transcriptionService = TranscriptionService(config: config)

        Task {
            defer {
                Task { @MainActor in
                    resetRecordingState()
                }
            }

            do {
                var transcriptionText =
                    try await transcriptionService.transcribe(
                        audioFileURL: fileURL)

                if isProofreadingMode {
                    // Always use OpenAI key for completion service since Azure support isn't implemented yet
                    let openAIKey = KeychainManager.shared.openAIKey ?? ""
                    let completionService = CompletionService(apiKey: openAIKey)
                    transcriptionText = try await completionService.complete(
                        systemMessage: proofreadSystemMessage,
                        userMessage: transcriptionText
                    )
                }

                await MainActor.run {
                    transcription = transcriptionText
                    errorMessage = nil
                    KeyboardManager.typeText(transcriptionText)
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
