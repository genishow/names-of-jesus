#!/usr/bin/env python3
"""Makes and checks the app's sound files. Python 3 standard library only; needs ffmpeg
(or afconvert on a Mac) to write .m4a files.

    python3 tools/make_audio/make_audio.py plan
    python3 tools/make_audio/make_audio.py make --provider placeholder
    python3 tools/make_audio/make_audio.py import recordings/ --kind original
    python3 tools/make_audio/make_audio.py check

Run from the project folder. See tools/make_audio/README.md.
"""
import argparse
import array
import csv
import math
import os
import re
import shutil
import subprocess
import sys
import tempfile
import wave

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from providers import PROVIDERS  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DATA = os.path.join(ROOT, "Resources", "names-of-jesus-v10.csv")
AUDIO = os.path.join(ROOT, "Resources", "audio")
JOBS = os.path.join(ROOT, "audio_jobs.csv")
RATE = 44100
TARGET_RMS_DB = -20.0
EDGE = 0.1          # silence kept at both ends, in seconds
LONGEST = 20.0      # a clip longer than this is reported by `check`

# Voices that need a person. Until a person has recorded the name, an English voice
# reads its Latin letters.
NEEDS_PERSON = {"Syriac", "Coptic", "Gothic", "Church Slavonic", "Old name in Latin letters", "Ge'ez name in Latin letters"}
JOB_COLUMNS = ["path", "kind", "id", "text", "voice", "spoken_by", "provider", "hint", "needs_person", "stand_in"]


def rows():
    with open(DATA, encoding="utf-8-sig", newline="") as f:
        return list(csv.DictReader(f))


def stand_in_text(latin):
    """The Latin letters as an English voice should read them: no "(?)", and the first of two spellings."""
    t = latin.replace("(?)", "")
    t = re.split(r",| or ", t)[0]
    return " ".join(t.split())


def jobs():
    """One line for each clip the data asks for."""
    out = []
    data = rows()
    for r in data:
        if r["voice"] == "none":
            continue
        person = r["voice"] in NEEDS_PERSON
        if person:
            text, spoken_by, provider = stand_in_text(r["latin_letters"]), "English", "general"
        elif r["voice"] == "Ge'ez":
            text, spoken_by, provider = r["original"], "Ge'ez", "owner_amharic"
        else:
            text, spoken_by, provider = r["original"], r["voice"], "general"
        out.append(dict(path=f"original/{r['id']}.m4a", kind="original", id=r["id"], text=text, voice=r["voice"],
                        spoken_by=spoken_by, provider=provider, hint=r["say_it"],
                        needs_person="yes" if person else "no", stand_in="yes" if person else "no"))
    for lang, col, spoken_by, provider in (("en", "short_en", "English", "general"), ("am", "short_am", "Amharic", "owner_amharic")):
        for r in data:
            if r["speak_meaning"] == "yes":
                out.append(dict(path=f"meaning_{lang}/{r['id']}.m4a", kind=f"meaning_{lang}", id=r["id"], text=r[col],
                                voice=spoken_by, spoken_by=spoken_by, provider=provider, hint="", needs_person="no", stand_in="no"))
    spoken = {r["theme_order"] for r in data if r["voice"] != "none"}
    themes = {}
    for r in data:
        themes[int(r["theme_order"])] = (r["theme"], r["theme_am"])
    for lang, i, spoken_by, provider in (("en", 0, "English", "general"), ("am", 1, "Amharic", "owner_amharic")):
        for order in sorted(themes):
            if str(order) in spoken:
                out.append(dict(path=f"category_{lang}/{order}.m4a", kind=f"category_{lang}", id=str(order), text=themes[order][i],
                                voice=spoken_by, spoken_by=spoken_by, provider=provider, hint="", needs_person="no", stand_in="no"))
    out.append(dict(path="common/amen_en.m4a", kind="common", id="amen", text="Amen", voice="English", spoken_by="English",
                    provider="general", hint="", needs_person="no", stand_in="no"))
    out.append(dict(path="common/amen_am.m4a", kind="common", id="amen", text="አሜን", voice="Amharic", spoken_by="Amharic",
                    provider="owner_amharic", hint="", needs_person="no", stand_in="no"))
    return out


# ---------- sound ----------

def read_wav(path):
    """Mono samples as floats between -1 and 1, at RATE."""
    tmp = None
    try:
        w = wave.open(path, "rb")
        ok = w.getsampwidth() == 2 and w.getframerate() == RATE and w.getnchannels() == 1
        if not ok:
            w.close()
            raise wave.Error("convert")
    except (wave.Error, EOFError):
        tmp = tempfile.NamedTemporaryFile(suffix=".wav", delete=False).name
        decode(path, tmp)
        w = wave.open(tmp, "rb")
    a = array.array("h")
    a.frombytes(w.readframes(w.getnframes()))
    w.close()
    if tmp:
        os.remove(tmp)
    return [s / 32768.0 for s in a]


def write_wav(path, samples):
    a = array.array("h", (int(max(-1.0, min(1.0, s)) * 32767) for s in samples))
    with wave.open(path, "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(RATE); w.writeframes(a.tobytes())


def decode(src, dst_wav):
    """Any sound file to a 16-bit mono WAV at RATE."""
    if shutil.which("ffmpeg"):
        cmd = ["ffmpeg", "-y", "-loglevel", "error", "-i", src, "-ac", "1", "-ar", str(RATE), "-sample_fmt", "s16", dst_wav]
    elif shutil.which("afconvert"):
        cmd = ["afconvert", "-f", "WAVE", "-d", f"LEI16@{RATE}", "-c", "1", src, dst_wav]
    else:
        sys.exit("Neither ffmpeg nor afconvert is installed.")
    subprocess.run(cmd, check=True)


def encode(src_wav, dst_m4a):
    """A WAV to AAC in an .m4a file, one channel."""
    os.makedirs(os.path.dirname(dst_m4a), exist_ok=True)
    if shutil.which("ffmpeg"):
        cmd = ["ffmpeg", "-y", "-loglevel", "error", "-i", src_wav, "-ac", "1", "-c:a", "aac", "-b:a", "64k", dst_m4a]
    elif shutil.which("afconvert"):
        cmd = ["afconvert", "-f", "m4af", "-d", "aac", "-b", "64000", "-c", "1", src_wav, dst_m4a]
    else:
        sys.exit("Neither ffmpeg nor afconvert is installed.")
    subprocess.run(cmd, check=True)


def rms_db(samples):
    if not samples:
        return -120.0
    r = math.sqrt(sum(s * s for s in samples) / len(samples))
    return 20 * math.log10(r) if r > 0 else -120.0


def trim(samples, threshold=0.012):
    """Cuts silence at both ends down to about a tenth of a second."""
    first = next((i for i, s in enumerate(samples) if abs(s) > threshold), None)
    if first is None:
        return samples
    last = len(samples) - next(i for i, s in enumerate(reversed(samples)) if abs(s) > threshold)
    pad = int(EDGE * RATE)
    body = samples[max(0, first - pad):min(len(samples), last + pad)]
    lead = max(0, pad - first)
    tail = max(0, pad - (len(samples) - last))
    return [0.0] * lead + body + [0.0] * tail


def level(samples):
    """Brings a clip to the common loudness without clipping."""
    voiced = [s for s in samples if abs(s) > 0.012] or samples
    gain = 10 ** ((TARGET_RMS_DB - rms_db(voiced)) / 20)
    peak = max((abs(s) for s in samples), default=0.0)
    if peak * gain > 0.97:
        gain = 0.97 / peak
    return [s * gain for s in samples]


def finish(src, dst_m4a):
    """Trims, levels and saves one clip in the app's format."""
    samples = level(trim(read_wav(src)))
    tmp = tempfile.NamedTemporaryFile(suffix=".wav", delete=False).name
    write_wav(tmp, samples)
    encode(tmp, dst_m4a)
    os.remove(tmp)


# ---------- the four jobs ----------

def cmd_plan(args):
    js = jobs()
    with open(JOBS, "w", encoding="utf-8-sig", newline="") as f:
        w = csv.DictWriter(f, fieldnames=JOB_COLUMNS)
        w.writeheader(); w.writerows(js)
    kinds = {}
    for j in js:
        kinds[j["kind"]] = kinds.get(j["kind"], 0) + 1
    print(f"{len(js)} clips written to {os.path.relpath(JOBS, ROOT)}")
    for k in sorted(kinds):
        distinct = len({(j["spoken_by"], j["text"]) for j in js if j["kind"] == k})
        print(f"  {k}: {kinds[k]} clips, {distinct} distinct texts")
    print(f"  stand-in readings: {sum(j['stand_in'] == 'yes' for j in js)}")


def cmd_make(args):
    provider = PROVIDERS[args.provider]()
    if hasattr(provider, "ready") and not provider.ready():
        sys.exit(f"The provider '{args.provider}' is not set up. See tools/make_audio/README.md.")
    todo = [j for j in jobs() if args.provider == "placeholder" or j["provider"] == args.provider]
    if args.kind:
        todo = [j for j in todo if j["kind"] == args.kind]
    if args.only:
        todo = [j for j in todo if j["spoken_by"] == args.only or j["voice"] == args.only]
    todo = [j for j in todo if args.force or not os.path.exists(os.path.join(args.out, j["path"]))]
    if args.limit:
        todo = todo[:args.limit]
    if args.dry_run:
        distinct = len({(j["spoken_by"], j["text"]) for j in todo})
        print(f"{len(todo)} clips to make with '{args.provider}', from {distinct} distinct texts.")
        return
    made, copied, failed = {}, 0, 0
    work = tempfile.mkdtemp()
    for n, j in enumerate(todo):
        dst = os.path.join(args.out, j["path"])
        key = (j["spoken_by"], j["text"])
        if key in made:                      # each distinct text is made once and copied
            os.makedirs(os.path.dirname(dst), exist_ok=True)
            shutil.copyfile(made[key], dst)
            copied += 1
            continue
        raw = os.path.join(work, "raw.wav")
        try:
            ok = provider.speak(j["text"], j["spoken_by"], j["hint"], raw)
            if ok:
                finish(raw, dst)
                made[key] = dst
            else:
                failed += 1
        except Exception as e:  # one bad clip does not stop the run
            failed += 1
            print(f"  could not make {j['path']}: {e}")
        if (n + 1) % 200 == 0:
            print(f"  {n + 1} of {len(todo)}")
    shutil.rmtree(work, ignore_errors=True)
    print(f"made {len(made)}, copied {copied}, failed {failed}, into {os.path.relpath(args.out, ROOT)}")


def cmd_import(args):
    """Recordings made by people, named by id (12.wav, 12.mp3 ...), into the right format and place."""
    known = {j["path"] for j in jobs()}
    done = 0
    for name in sorted(os.listdir(args.folder)):
        stem, ext = os.path.splitext(name)
        if ext.lower() not in (".wav", ".mp3", ".m4a", ".aac", ".aif", ".aiff", ".flac", ".ogg", ".caf"):
            continue
        rel = f"{args.kind}/{stem}.m4a"
        if rel not in known:
            print(f"  skipped {name}: no clip named {rel} in the data")
            continue
        finish(os.path.join(args.folder, name), os.path.join(args.out, rel))
        done += 1
    print(f"imported {done} recordings into {os.path.relpath(os.path.join(args.out, args.kind), ROOT)}")


def cmd_check(args):
    js = jobs()
    missing, problems, levels = {}, [], []
    have = 0
    for j in js:
        path = os.path.join(args.out, j["path"])
        if not os.path.exists(path):
            key = j["voice"] if j["kind"] == "original" else j["kind"]
            missing[key] = missing.get(key, 0) + 1
            continue
        have += 1
        if args.fast:
            continue
        samples = read_wav(path)
        seconds = len(samples) / RATE
        db = rms_db([s for s in samples if abs(s) > 0.012])
        if seconds > LONGEST:
            problems.append(f"too long ({seconds:.1f} s): {j['path']}")
        if db < -50:
            problems.append(f"silent: {j['path']}")
        else:
            levels.append((db, j["path"]))
    print(f"{have} of {len(js)} clips present")
    if missing:
        print("missing, by voice or kind:")
        for k in sorted(missing):
            print(f"  {k}: {missing[k]}")
    for db, path in levels:
        if abs(db - TARGET_RMS_DB) > 4:
            problems.append(f"loudness {db:.0f} dB, wanted {TARGET_RMS_DB:.0f}: {path}")
    for p in problems[:200]:
        print("PROBLEM", p)
    print(f"{len(problems)} problems")
    return 1 if problems else 0


def main():
    ap = argparse.ArgumentParser(description="Makes and checks the sound files of the Names of Jesus app.")
    sub = ap.add_subparsers(dest="cmd", required=True)
    sub.add_parser("plan", help="write audio_jobs.csv, one line for each clip")
    m = sub.add_parser("make", help="make the clips that are missing")
    m.add_argument("--provider", required=True, choices=sorted(PROVIDERS))
    m.add_argument("--kind", help="only this kind: original, meaning_en, meaning_am, category_en, category_am, common")
    m.add_argument("--only", help="only this voice, for example Greek")
    m.add_argument("--limit", type=int, help="make at most this many clips")
    m.add_argument("--force", action="store_true", help="make clips again even when they exist")
    m.add_argument("--dry-run", action="store_true", help="only count what would be made")
    i = sub.add_parser("import", help="bring in recordings made by people, named by id")
    i.add_argument("folder")
    i.add_argument("--kind", default="original")
    c = sub.add_parser("check", help="report missing, long, silent and uneven clips")
    c.add_argument("--fast", action="store_true", help="only count which clips are present")
    for p in (m, i, c):
        p.add_argument("--out", default=AUDIO, help="the audio folder (default: Resources/audio)")
    args = ap.parse_args()
    sys.exit({"plan": cmd_plan, "make": cmd_make, "import": cmd_import, "check": cmd_check}[args.cmd](args) or 0)


if __name__ == "__main__":
    main()
