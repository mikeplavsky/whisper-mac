<!-- wiki:sources: whisperer/KeyboardManager.swift, whisperer/ContentView.swift -->

# Text Injection

## What It Does

After transcription completes, the resulting text is automatically typed into whichever application was active before the user started recording. Error messages are also typed this way.

## User Journey

1. Transcription completes (or fails with an error)
2. A 100ms delay allows the previously-focused app to regain focus
3. Each character of the result is injected as a synthetic keystroke
4. The text appears in the active app's text field as if the user typed it

## Implementation

| Component | File | Role |
|-----------|------|------|
| Keystroke Simulation | [[whisperer/KeyboardManager.swift\|KeyboardManager.swift]] | `typeText()` posts `CGEvent` key-down/key-up pairs per character |
| Trigger | [[whisperer/ContentView.swift\|ContentView.swift]] | Calls `KeyboardManager.typeText()` after successful transcription or on error |

Key modules: [[wiki/modules/text-injection]], [[wiki/modules/ui]]

## Architecture Decisions

- **CGEvent with Unicode override**: Rather than mapping characters to virtual key codes (which is keyboard-layout-dependent), the implementation creates events with virtual key `0` and overrides the Unicode string. This makes it work with any keyboard layout and any Unicode character.
- **Character-by-character injection**: Text is typed one character at a time rather than using clipboard paste. This is more compatible with different text fields and doesn't overwrite the user's clipboard, but is slower for long texts.
- **100ms initial delay**: The `usleep(100000)` before typing gives time for app focus to return after the Globe key release. Without it, keystrokes could be lost or sent to the wrong app.

## Flow

See [[wiki/flows/record-transcribe-type]] for the full sequence diagram.

## Open Questions

- Error messages are also typed into the active app, which may be confusing if the user isn't looking at the Whisperer window. The user sees "Server error: ..." appear in their text field.
