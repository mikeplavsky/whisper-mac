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
    @State private var apiKey: String =
        UserDefaults.standard.string(forKey: "OPENAI_API_KEY") ?? ""
    @State private var transcriptionProvider: TranscriptionProvider =
        TranscriptionProvider(rawValue: UserDefaults.standard.string(forKey: "TRANSCRIPTION_PROVIDER") ?? "") ?? .openAI
    @State private var azureEndpoint: String =
        UserDefaults.standard.string(forKey: "AZURE_ENDPOINT") ?? ""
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
            if showApiKeyInput || showProofreadMessageInput || showEndpointInput {
                if showApiKeyInput {
                    VStack(spacing: 10) {
                        Picker("Provider", selection: $transcriptionProvider) {
                            Text("OpenAI").tag(TranscriptionProvider.openAI)
                            Text("Azure").tag(TranscriptionProvider.azure)
                        }
                        .pickerStyle(.segmented)
                        .padding()

                        SecureField(transcriptionProvider == .openAI ? "Enter OpenAI API Key" : "Enter Azure API Key", text: $tempApiKey)
                            .textFieldStyle(.roundedBorder)
                            .textContentType(.password)
                            .privacySensitive(true)
                            .padding()

                        if transcriptionProvider == .azure {
                            TextField("Enter Azure Endpoint URL", text: $azureEndpoint)
                                .textFieldStyle(.roundedBorder)
                                .padding()
                        }

                        Button("Save API Key") {
                            apiKey = tempApiKey
                            UserDefaults.standard.set(apiKey, forKey: "OPENAI_API_KEY")
                            UserDefaults.standard.set(transcriptionProvider.rawValue, forKey: "TRANSCRIPTION_PROVIDER")
                            if transcriptionProvider == .azure {
                                UserDefaults.standard.set(azureEndpoint, forKey: "AZURE_ENDPOINT")
                            }
                            showApiKeyInput = false
                            tempApiKey = ""
                        }
                        .disabled(tempApiKey.isEmpty || (transcriptionProvider == .azure && azureEndpoint.isEmpty))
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
            setupKeyboardMonitor()
            checkMicrophonePermission()
            showApiKeyInput = apiKey.isEmpty

            statusBarManager.setClearAPIKeyCallback {
                DispatchQueue.main.async {
                    apiKey = ""
                    tempApiKey = ""
                    UserDefaults.standard.removeObject(forKey: "OPENAI_API_KEY")
                    UserDefaults.standard.removeObject(forKey: "AZURE_ENDPOINT")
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

        let config: TranscriptionConfig
        switch transcriptionProvider {
        case .openAI:
            config = TranscriptionConfig(
                url: "https://api.openai.com/v1/audio/transcriptions",
                apiKey: apiKey,
                provider: .openAI
            )
        case .azure:
            config = TranscriptionConfig(
                url: azureEndpoint,
                apiKey: apiKey,
                provider: .azure
            )
        }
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
                    let completionService = CompletionService(apiKey: apiKey)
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
