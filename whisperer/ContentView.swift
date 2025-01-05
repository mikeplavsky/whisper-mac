import AVFoundation
import SwiftUI

struct ContentView: View {
    @State private var isRecording = false
    @State private var audioRecorder: AVAudioRecorder?
    @State private var microphonePermissionGranted = false
    @State private var systemEventsPermissionGranted = false
    @State private var transcription: String = ""
    @State private var isTranscribing = false
    @State private var errorMessage: String?
    @State private var apiKey: String =
        UserDefaults.standard.string(forKey: "OPENAI_API_KEY") ?? ""
    @State private var showApiKeyInput: Bool = false
    @State private var tempApiKey: String = ""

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

            if !microphonePermissionGranted {
                Button("Request Microphone Access") {
                    requestMicrophoneAccess()
                }
                .padding()
            } else if !systemEventsPermissionGranted {
                VStack(spacing: 10) {
                    Text("Accessibility Permission Required")
                        .font(.headline)
                    Text("To type out transcribed text, Whisperer needs permission to control your computer.")
                        .multilineTextAlignment(.center)
                        .foregroundColor(.secondary)
                    Button("Open System Settings") {
                        requestSystemEventsAccess()
                    }
                }
                .padding()
            } else {
                Button(action: {
                    if isRecording {
                        stopRecording()
                    } else {
                        startRecording()
                    }
                    isRecording.toggle()
                }) {
                    Text(isRecording ? "Stop Recording" : "Start Recording")
                        .foregroundColor(.white)
                        .padding()
                        .background(isRecording ? Color.red : Color.blue)
                        .cornerRadius(10)
                }
                .disabled(apiKey.isEmpty)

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
            checkPermissions()
            showApiKeyInput = apiKey.isEmpty
        }
    }

    private func checkPermissions() {
        // Check microphone permission
        switch AVCaptureDevice.authorizationStatus(for: .audio) {
        case .authorized:
            microphonePermissionGranted = true
        case .notDetermined, .denied, .restricted:
            microphonePermissionGranted = false
        @unknown default:
            microphonePermissionGranted = false
        }
        
        // Check System Events permission
        let trusted = AXIsProcessTrusted()
        systemEventsPermissionGranted = trusted
    }

    private func requestMicrophoneAccess() {
        AVCaptureDevice.requestAccess(for: .audio) { granted in
            DispatchQueue.main.async {
                microphonePermissionGranted = granted
            }
        }
    }
    
    private func requestSystemEventsAccess() {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
        AXIsProcessTrustedWithOptions(options)
    }

    func startRecording() {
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
        } catch {
            errorMessage =
                "Failed to start recording: \(error.localizedDescription)"
        }
    }

    private func runAppleScript(with text: String) {
        // Check System Events permission before running the script
        guard systemEventsPermissionGranted else {
            errorMessage = "System Events permission not granted"
            return
        }
        
        let script = """
            set originalClipboard to (the clipboard)
            set the clipboard to "\(text.replacingOccurrences(of: "\"", with: "\\\""))"
            tell application "System Events"
                keystroke "v" using command down
            end tell
            delay 0.1
            set the clipboard to originalClipboard
        """
        
        var error: NSDictionary?
        if let scriptObject = NSAppleScript(source: script) {
            scriptObject.executeAndReturnError(&error)
            if let error = error {
                DispatchQueue.main.async {
                    errorMessage = "AppleScript error: \(error["NSAppleScriptErrorMessage"] as? String ?? "Unknown error")"
                }
            }
        }
    }

    func stopRecording() {
        audioRecorder?.stop()
        let recordingURL = audioRecorder?.url
        audioRecorder = nil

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
                    runAppleScript(with: transcriptionText)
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
