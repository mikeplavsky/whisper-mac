#!/usr/bin/env python3
import sys
import threading
import wave
import pyaudio

import logging
import os

# PyObjC / macOS frameworks
from ApplicationServices import (
    AXIsProcessTrusted,
)
from AppKit import (
    NSApplication,
    NSStatusBar,
    NSVariableStatusItemLength,
    NSMenu,
    NSMenuItem,
)
from pynput import keyboard
from Foundation import NSObject
from PyObjCTools import AppHelper

# For transcription
import openai
from dotenv import load_dotenv

import subprocess

from pynput.keyboard import Controller


def type_text(text):
    controller = Controller()
    for char in text:
        controller.type(char)


def get_current_input_language_code():
    try:
        output = subprocess.check_output(
            ["defaults", "read", "com.apple.HIToolbox", "AppleSelectedInputSources"],
            text=True,
        )

        # Look for the keyboard layout entry
        if "Russian" in output:
            return "ru"

        # If we can't find a specific layout, default to English
        return "en"

    except Exception as e:
        print(f"Error reading current input language: {e}")
        return "en"


# Configure logging: by default warn level, or debug if WHISPER_DEBUG is set
LOG_FILE_PATH = "whisper.log"
DEBUG_MODE = os.getenv("WHISPER_DEBUG", "0") == "1"
logging_level = logging.DEBUG if DEBUG_MODE else logging.WARNING
logging.basicConfig(
    filename=LOG_FILE_PATH,
    level=logging_level,
    format="%(asctime)s [%(levelname)s] %(message)s (%(filename)s:%(lineno)d)",
    datefmt="%Y-%m-%d %H:%M:%S",
)


class StatusMenuHandler(NSObject):
    """
    This helper class handles the menu bar actions.
    """

    _writer = None

    def setWriter_(self, writer):
        self._writer = writer

    def quit_(self, sender):
        logging.info("Quitting the app from the menu bar.")
        NSApplication.sharedApplication().terminate_(None)


class AccessibilityTextWriter:
    def __init__(self, status_item):
        # Check if accessibility is enabled
        if not self._check_accessibility_permissions():
            logging.error("Accessibility permissions are required.")
            logging.error(
                "Please enable them in System Preferences -> Security & Privacy -> Privacy -> Accessibility"
            )
            sys.exit(1)

        self.status_item = status_item  # Reference to the status bar item
        self.running = True

        # For the audio recording
        self.recording = False
        self.audio_thread = None
        self.frames = []
        self.p = None
        self.stream = None

        # Load env variables
        load_dotenv()
        openai.api_key = os.getenv("OPENAI_API_KEY")

        # The OpenAI client
        self.client = openai.OpenAI()

        # Configure auto-stop timer
        self.timer_duration_minutes = float(
            os.getenv("WHISPER_RECORDING_TIMER_MINUTES", 2.0)
        )
        self.recording_timer = None

    def _check_accessibility_permissions(self):
        """Check if the application has accessibility permissions."""
        return AXIsProcessTrusted()

    def start_recording(self):
        """Initialize PyAudio and begin recording in a background thread."""
        # Automatically get current system language
        self.language = get_current_input_language_code()
        logging.info(f"Detected system input language: {self.language}")

        logging.info("Starting audio recording...")
        self.recording = True
        self.frames = []

        def record():
            CHUNK = 1024
            FORMAT = pyaudio.paInt16
            CHANNELS = 1
            RATE = 16000

            self.p = pyaudio.PyAudio()
            self.stream = self.p.open(
                format=FORMAT,
                channels=CHANNELS,
                rate=RATE,
                input=True,
                frames_per_buffer=CHUNK,
            )

            while self.recording:
                data = self.stream.read(CHUNK)
                self.frames.append(data)

            # Cleanup
            self.stream.stop_stream()
            self.stream.close()
            self.p.terminate()

        # If a timer is already set for some reason, cancel it
        if self.recording_timer is not None:
            self.recording_timer.cancel()

        # Create a timer to auto-stop recording after the configured minutes
        self.recording_timer = threading.Timer(
            self.timer_duration_minutes * 60, self.stop_recording
        )
        self.recording_timer.start()

        self.audio_thread = threading.Thread(target=record, daemon=True)
        self.audio_thread.start()
        # Update icon
        AppHelper.callAfter(self.status_item.setTitle_, "🎙")

    def stop_recording(self):
        """Stop the recording thread and save the audio to a WAV file, then transcribe."""
        logging.info("Stopping audio recording and saving file...")

        # If user manually stops recording, cancel the timer so it doesn't call stop again
        if self.recording_timer is not None:
            self.recording_timer.cancel()
            self.recording_timer = None

        self.recording = False
        if self.audio_thread is not None:
            self.audio_thread.join()

        # Write recorded frames to a WAV file
        wf = wave.open("recording.wav", "wb")
        wf.setnchannels(1)
        wf.setsampwidth(self.p.get_sample_size(pyaudio.paInt16))
        wf.setframerate(16000)
        wf.writeframes(b"".join(self.frames))
        wf.close()

        logging.info("Audio saved to recording.wav")
        AppHelper.callAfter(self.status_item.setTitle_, "🔈")

        # Transcribe the audio using OpenAI
        try:
            logging.info("Converting audio to text...")
            with open("recording.wav", "rb") as audio_file:
                logging.info(f"Language: {self.language}")
                transcription = self.client.audio.transcriptions.create(
                    model="whisper-1", file=audio_file, language=self.language
                )

            type_text(transcription.text)

        except Exception as e:
            logging.error(f"Error transcribing audio: {e}")

    def on_press(self, key):
        """First Globe press: start recording. Second Globe press: stop recording."""
        try:
            # If it's the Globe key (keycode 179) - note: actual keycode may vary
            if isinstance(key, keyboard.KeyCode) and key.vk == 179:
                if not self.recording:
                    self.start_recording()
                else:
                    self.stop_recording()

        except AttributeError as e:
            logging.error(f"AttributeError in on_press: {e}")
        except Exception as e:
            logging.error(f"Error in on_press: {e}")

    def on_release(self, key):
        """We won't do anything special on release in this version."""
        pass


def main():
    # Prepare the NSApplication
    NSApplication.sharedApplication()

    # Create the status bar icon
    menuHandler = StatusMenuHandler.alloc().init()
    statusItem = NSStatusBar.systemStatusBar().statusItemWithLength_(
        NSVariableStatusItemLength
    )
    statusItem.setTitle_("🔈")
    statusItem.setToolTip_("Whisper is running.")

    # Create our main writer object
    writer = AccessibilityTextWriter(statusItem)

    # Let the menuHandler know about the writer
    menuHandler.setWriter_(writer)

    # Create the menu
    menu = NSMenu.alloc().init()

    # Quit item
    quitItem = NSMenuItem.alloc().initWithTitle_action_keyEquivalent_(
        "Quit", "quit:", ""
    )
    quitItem.setTarget_(menuHandler)
    menu.addItem_(quitItem)

    statusItem.setMenu_(menu)

    # Create the keyboard listener but don't block the main thread.
    # Instead, schedule on_press/on_release on the main thread using AppHelper.callAfter.
    def on_press(key):
        AppHelper.callAfter(writer.on_press, key)

    def on_release(key):
        AppHelper.callAfter(writer.on_release, key)

    listener = keyboard.Listener(on_press=on_press, on_release=on_release)
    listener.start()

    # Now enter the PyObjC event loop on the main thread
    AppHelper.runEventLoop()


if __name__ == "__main__":
    main()
