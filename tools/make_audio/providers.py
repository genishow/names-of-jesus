"""Voice providers for make_audio. Each one has one job: text and voice in, sound file out.

A provider is a class with `name` and `speak(text, voice, hint, out_wav) -> bool`.
It writes a WAV file (any rate, any channels) and returns True, or returns False when it
cannot make that clip. Keys are read from environment variables and never written here.
"""
import json
import math
import os
import shutil
import struct
import subprocess
import time
import urllib.request
import wave


class Placeholder:
    """Plain test clips, so the whole app can be tested before real sound exists.

    Uses the free `espeak-ng` speaker when it is installed (robot speech, good enough to hear
    which name is which). Without it, each clip is a soft tone as long as the text would take.
    """
    name = "placeholder"
    ESPEAK = {"Greek": "el", "Latin": "la", "Hebrew": "he", "Arabic": "ar", "Ge'ez": "am", "Amharic": "am",
              "English": "en", "Armenian": "hy", "Georgian": "ka", "Chinese": "cmn"}

    def __init__(self):
        self.espeak = shutil.which("espeak-ng")

    def speak(self, text, voice, hint, out_wav):
        code = self.ESPEAK.get(voice)
        if self.espeak and code:
            r = subprocess.run([self.espeak, "-v", code, "-s", "135", "-w", out_wav, text],
                               stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
            if r.returncode == 0 and os.path.exists(out_wav) and os.path.getsize(out_wav) > 2000:
                return True
        return self.tone(text, voice, out_wav)

    @staticmethod
    def tone(text, voice, out_wav):
        seconds = max(0.7, min(6.0, 0.35 + 0.075 * len(text)))
        # A different note for each voice, so that the parts of a prayer can be told apart.
        base = 196.0 * (2 ** ((sum(map(ord, voice)) % 12) / 12))
        rate = 22050
        n = int(seconds * rate)
        frames = bytearray()
        for i in range(n):
            t = i / rate
            edge = min(1.0, t / 0.05, (seconds - t) / 0.12)
            v = 0.22 * edge * (math.sin(2 * math.pi * base * t) + 0.3 * math.sin(2 * math.pi * base * 2 * t))
            frames += struct.pack("<h", int(max(-1, min(1, v)) * 32767))
        with wave.open(out_wav, "wb") as w:
            w.setnchannels(1); w.setsampwidth(2); w.setframerate(rate); w.writeframes(bytes(frames))
        return True


class OwnerAmharic:
    """The owner's own Amharic voice: Kinbir. Reads Amharic and Ge'ez letters.

    Needs KINBIR_ACCESS_CODE in the environment. Each clip is one Kinbir voiceover and uses
    Kinbir credits, so `make` only calls this provider when it is named with --provider.
    Optional: KINBIR_API (default https://api.kinbir.com), KINBIR_VOICE, KINBIR_PACE (default slow).
    Written from the Kinbir app's own requests and not yet run against the live server.
    """
    name = "owner_amharic"

    def __init__(self):
        self.base = os.environ.get("KINBIR_API", "https://api.kinbir.com").rstrip("/")
        self.code = os.environ.get("KINBIR_ACCESS_CODE", "")

    def ready(self):
        return bool(self.code)

    def _call(self, path, body=None):
        data = None
        # The Kinbir server turns away requests that do not say who they are.
        headers = {"X-Access-Code": self.code, "User-Agent": "names-of-jesus-make-audio/1.0"}
        if body is not None:
            data = json.dumps(dict(body, access_code=self.code)).encode("utf-8")
            headers["Content-Type"] = "application/json"
        req = urllib.request.Request(self.base + path, data=data, headers=headers)
        with urllib.request.urlopen(req, timeout=120) as r:
            return r.read()

    def speak(self, text, voice, hint, out_wav):
        if not self.ready():
            return False
        body = {"text": text, "pace": os.environ.get("KINBIR_PACE", "slow")}
        if os.environ.get("KINBIR_VOICE"):
            body["kinbir_voice"] = os.environ["KINBIR_VOICE"]
        job = json.loads(self._call("/generate", body))["job_id"]
        for _ in range(180):
            status = json.loads(self._call("/jobs/" + job)).get("status")
            if status == "done":
                break
            if status == "failed":
                return False
            time.sleep(2)
        else:
            return False
        raw = out_wav + ".download"
        with open(raw, "wb") as f:
            f.write(self._call("/jobs/" + job + "/audio"))
        r = subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", raw, out_wav])
        os.remove(raw)
        return r.returncode == 0


class General:
    """Other languages: Greek, Latin, Hebrew, Arabic, English, Armenian, Georgian, Chinese.

    Empty on purpose. The owner or her coder fills in `speak` privately for the voice service
    she chooses, reading its key from an environment variable.
    """
    name = "general"

    def ready(self):
        return False

    def speak(self, text, voice, hint, out_wav):
        return False


PROVIDERS = {p.name: p for p in (Placeholder, OwnerAmharic, General)}
