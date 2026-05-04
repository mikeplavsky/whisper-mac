<!-- wiki:sources: whisperer/KeyboardManager.swift -->

# Text Injection

## Responsibility

Simulates keyboard input to type transcribed text into whatever application is currently focused. This is the final step of the voice-to-text pipeline — the transcription result appears as if the user typed it.

## Where It Lives

`whisperer/`

## Key Files

| File | Purpose |
|------|---------|
| [[whisperer/KeyboardManager.swift\|KeyboardManager.swift]] | Static `typeText` method that posts `CGEvent` keystroke pairs |

## Public Interfaces

- **`KeyboardManager.typeText(_ text: String)`** — static method. Iterates over each character, creates a `CGEvent` key-down/key-up pair with the character's UTF-16 representation, and posts both to `.cghidEventTap`.

## How It Works

1. Creates a `CGEventSource` from `.hidSystemState`.
2. Sleeps 100ms (`usleep(100000)`) to allow the previously-active app to regain focus after the Globe key release.
3. For each character in the input string:
   - Converts to a UTF-16 array.
   - Creates a key-down `CGEvent` with virtual key `0`, then overwrites the Unicode string via `keyboardSetUnicodeString`.
   - Posts the key-down event.
   - Creates and posts a matching key-up event.

The virtual key code `0` is irrelevant — the Unicode string override makes the event carry the intended character regardless of keyboard layout.

## Features Supported

This module implements:
- [[wiki/features/text-injection]] — types transcription results (and error messages) into the active app

## Dependencies

- `Cocoa`, `Carbon.HIToolbox` (system frameworks)
- Requires **Accessibility** permission in System Settings > Privacy & Security

## Used By

- [[wiki/modules/ui]] — `ContentView.stopRecording()` calls `KeyboardManager.typeText()` with the transcription result or error message

## Error Handling

If `CGEventSource` creation fails, the method returns silently. If individual `CGEvent` creation fails for a character, that character is skipped via `continue`.

## Tests

No dedicated tests for this module (requires Accessibility permissions to test).

## Related Pages

- [[wiki/architecture/overview]]
- [[wiki/flows/record-transcribe-type]]
