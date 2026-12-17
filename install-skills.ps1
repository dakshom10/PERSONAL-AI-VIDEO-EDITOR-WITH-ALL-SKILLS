<#
.SYNOPSIS
  AI Video Editor Workspace Setup + 6 GitHub Skill Packs Installer (Windows PowerShell)
.DESCRIPTION
  Creates standard folders (`sources/`, `output/`, `.agents/skills/`), downloads the 6 verified
  video-editing GitHub repositories using fast `curl.exe` (avoiding Invoke-WebRequest hangs),
  installs 34 repo skills cleanly (alongside your core `ai-reel-editor` skill), wraps
  `faster-whisper` and `herk-edit-kit`, and validates every SKILL.md frontmatter.
.EXAMPLE
  .\install-skills.ps1 -Workspace "C:\Users\YourName\Desktop\ai_video_editor"
#>

param(
  [string]$Workspace = (Get-Location).Path
)

$ErrorActionPreference = "Stop"

Write-Host "=== 1. Creating Workspace Folders in: $Workspace ===" -ForegroundColor Cyan
$sourcesDir = Join-Path $Workspace "sources"
$outputDir  = Join-Path $Workspace "output"
$skillsDest = Join-Path $Workspace ".agents\skills"
$tempRoot   = Join-Path $env:TEMP ("ai_editor_install_" + [guid]::NewGuid().ToString("N").Substring(0,8))
$zipDir     = Join-Path $tempRoot "zips"
$extDir     = Join-Path $tempRoot "extracted"

New-Item -ItemType Directory -Force -Path $sourcesDir, $outputDir, $skillsDest, $zipDir, $extDir | Out-Null

# Check curl.exe availability
if (-not (Get-Command "curl.exe" -ErrorAction SilentlyContinue)) {
  throw "curl.exe not found. Please run on Windows 10/11 or install curl."
}

$repos = @(
  @{ Owner = "SYSTRAN";          Name = "faster-whisper";       Branch = "master" },
  @{ Owner = "browser-use";      Name = "video-use";            Branch = "main"   },
  @{ Owner = "Vibha-Ramprakash"; Name = "claude-video-effects"; Branch = "main"   },
  @{ Owner = "Leonxlnx";         Name = "earshot";              Branch = "main"   },
  @{ Owner = "nateherkai";       Name = "herk-edit-kit";        Branch = "main"   },
  @{ Owner = "heygen-com";       Name = "hyperframes";          Branch = "main"   }
)

Write-Host "`n=== 2. Downloading 6 GitHub Repositories via curl.exe ===" -ForegroundColor Cyan
foreach ($r in $repos) {
  $url = "https://codeload.github.com/$($r.Owner)/$($r.Name)/zip/refs/heads/$($r.Branch)"
  $zip = Join-Path $zipDir "$($r.Name).zip"
  Write-Host "Downloading $($r.Owner)/$($r.Name)..."
  & curl.exe -fL --silent --show-error -o $zip $url
  if ($LASTEXITCODE -ne 0) { throw "Failed to download $url" }
  $mb = [math]::Round((Get-Item $zip).Length / 1MB, 2)
  Write-Host "  OK -> $($r.Name).zip ($mb MB)" -ForegroundColor Green

  Write-Host "  Extracting $($r.Name)..."
  Expand-Archive -Path $zip -DestinationPath $extDir -Force
}

function Copy-CleanSkill($src, $targetName) {
  $dst = Join-Path $skillsDest $targetName
  if (Test-Path $dst) { Remove-Item $dst -Recurse -Force }
  Copy-Item $src $dst -Recurse -Force
  Write-Host "  Installed: $targetName" -ForegroundColor DarkGreen
}

Write-Host "`n=== 3. Installing & Organizing Skills into .agents/skills/ ===" -ForegroundColor Cyan

# 1) claude-video-effects
Copy-CleanSkill (Join-Path $extDir "claude-video-effects-main") "claude-video-effects"

# 2) video-use + vendored manim-video
Copy-CleanSkill (Join-Path $extDir "video-use-main") "video-use"
$mvSrc = Join-Path $extDir "video-use-main\skills\manim-video"
if (Test-Path $mvSrc) { Copy-CleanSkill $mvSrc "manim-video" }

# 3) earshot + real-sound (keeping earshot source under repo/ for offline pip install)
Copy-CleanSkill (Join-Path $extDir "earshot-main\skills\earshot") "earshot"
$esRepo = Join-Path $skillsDest "earshot\repo"
New-Item -ItemType Directory -Force -Path $esRepo | Out-Null
foreach ($item in @("earshot", "docs", "pyproject.toml", "README.md", "LICENSE")) {
  $p = Join-Path $extDir "earshot-main\$item"
  if (Test-Path $p) { Copy-Item $p $esRepo -Recurse -Force }
}
Copy-CleanSkill (Join-Path $extDir "earshot-main\skills\real-sound") "real-sound"

# 4) heygen-com/hyperframes core (9) + craft (.agents/skills, 6)
Get-ChildItem (Join-Path $extDir "hyperframes-main\skills") -Directory | ForEach-Object {
  Copy-CleanSkill $_.FullName $_.Name
}
Get-ChildItem (Join-Path $extDir "hyperframes-main\.agents\skills") -Directory | ForEach-Object {
  Copy-CleanSkill $_.FullName $_.Name
}

# 5) nateherkai/herk-edit-kit specialist skills + shared bundle (406 cards)
Get-ChildItem (Join-Path $extDir "herk-edit-kit-main\.agents\skills") -Directory | ForEach-Object {
  if ($_.Name -in @("hyperframes", "hyperframes-cli", "hyperframes-registry")) {
    # Preserve Nate's house-style/visual-styles guides alongside upstream hyperframes
    $refDir = Join-Path $skillsDest "$($_.Name)\references\herk-edit-kit"
    New-Item -ItemType Directory -Force -Path $refDir | Out-Null
    Get-ChildItem $_.FullName -Filter "*.md" | ForEach-Object {
      Copy-Item $_.FullName $refDir -Force
    }
  } else {
    Copy-CleanSkill $_.FullName $_.Name
  }
}

$hek = Join-Path $skillsDest "herk-edit-kit"
if (Test-Path $hek) { Remove-Item $hek -Recurse -Force }
New-Item -ItemType Directory -Force -Path $hek | Out-Null
foreach ($item in @("style-library", "style-templates", "scripts", "docs", "assets", "MOTION_PHILOSOPHY.md", "AGENTS.md", "CLAUDE.md", "package.json", "README.md", "LICENSE")) {
  $src = Join-Path $extDir "herk-edit-kit-main\$item"
  if (Test-Path $src) { Copy-Item $src (Join-Path $hek $item) -Recurse -Force }
}

@"
---
name: herk-edit-kit
description: >-
  Master guide and shared asset bundle for Nate Herk's Edit Kit: transcript-driven
  talking-head cutting, narrative storytelling, 406 reusable motion-graphics cards
  (style-library), style templates, and HyperFrames rendering.
---

# Herk Edit Kit

Shared bundle located at `.agents/skills/herk-edit-kit/`:
- Motion & pacing rules: [MOTION_PHILOSOPHY.md](./MOTION_PHILOSOPHY.md)
- Reusable 406-card library: [style-library/GUIDE.md](./style-library/GUIDE.md)
- Whole-scene templates: [style-templates/README.md](./style-templates/README.md)
- Tools & API keys guide: [docs/TOOLS-AND-API-KEYS.md](./docs/TOOLS-AND-API-KEYS.md)
"@ | Set-Content (Join-Path $hek "SKILL.md") -Encoding UTF8
Write-Host "  Installed: herk-edit-kit (406 cards + bundle)" -ForegroundColor DarkGreen

# 6) SYSTRAN/faster-whisper skill wrapper
$fw = Join-Path $skillsDest "faster-whisper"
if (Test-Path $fw) { Remove-Item $fw -Recurse -Force }
New-Item -ItemType Directory -Force -Path (Join-Path $fw "resources"), (Join-Path $fw "references"), (Join-Path $fw "scripts") | Out-Null
Copy-Item (Join-Path $extDir "faster-whisper-master\faster_whisper") (Join-Path $fw "resources\faster_whisper") -Recurse -Force
Copy-Item (Join-Path $extDir "faster-whisper-master\README.md") (Join-Path $fw "references\README.md") -Force
Copy-Item (Join-Path $extDir "faster-whisper-master\LICENSE") (Join-Path $fw "LICENSE") -Force

@"
---
name: faster-whisper
description: >-
  Fast local speech-to-text transcription with word-level timestamps and Silero VAD
  using CTranslate2 (faster-whisper). Use when transcribing Hinglish/English audio locally.
---

# Faster Whisper

Setup once (requires Python 3.9+):
``````powershell
pip install faster-whisper
``````

Transcribe with word-level timestamps:
``````powershell
python .agents/skills/faster-whisper/scripts/transcribe.py <input-media> --model medium --out transcript.json --srt captions.srt
``````
"@ | Set-Content (Join-Path $fw "SKILL.md") -Encoding UTF8

@'
#!/usr/bin/env python3
"""Transcribe audio or video into word-level JSON (and optional SRT) using faster-whisper."""
import argparse, json
from pathlib import Path

def fmt_srt(seconds: float) -> str:
    ms_total = max(0, int(round(seconds * 1000)))
    h, rem = divmod(ms_total, 3_600_000)
    m, rem = divmod(rem, 60_000)
    s, ms = divmod(rem, 1000)
    return f"{h:02d}:{m:02d}:{s:02d},{ms:03d}"

def main():
    p = argparse.ArgumentParser()
    p.add_argument("input", type=Path)
    p.add_argument("--model", default="medium")
    p.add_argument("--device", default="auto", choices=["auto", "cpu", "cuda"])
    p.add_argument("--compute-type", default="auto")
    p.add_argument("--language", default=None)
    p.add_argument("--prompt", default=None)
    p.add_argument("--no-vad", action="store_true")
    p.add_argument("--out", type=Path, default=None)
    p.add_argument("--srt", type=Path, default=None)
    args = p.parse_args()

    from faster_whisper import WhisperModel
    ct = "int8" if (args.compute_type == "auto" and args.device == "cpu") else args.compute_type
    model = WhisperModel(args.model, device=args.device, compute_type=ct)
    segs, info = model.transcribe(
        str(args.input), language=args.language, initial_prompt=args.prompt,
        word_timestamps=True, vad_filter=not args.no_vad
    )
    words, chunks = [], []
    for seg in segs:
        chunks.append({"start": round(seg.start, 3), "end": round(seg.end, 3), "text": seg.text.strip()})
        for w in (seg.words or []):
            words.append({"text": w.word.strip(), "start": round(w.start, 3), "end": round(w.end, 3)})
    out_json = args.out or args.input.with_suffix(".transcript.json")
    out_json.write_text(json.dumps({"language": info.language, "duration": info.duration, "segments": chunks, "words": words}, ensure_ascii=False, indent=2), encoding="utf-8")
    if args.srt:
        lines = [f"{i}\n{fmt_srt(c['start'])} --> {fmt_srt(c['end'])}\n{c['text']}\n" for i, c in enumerate(chunks, 1)]
        args.srt.write_text("\n".join(lines), encoding="utf-8")
    print(f"Saved {len(words)} words -> {out_json}")

if __name__ == "__main__":
    main()
'@ | Set-Content (Join-Path $fw "scripts\transcribe.py") -Encoding UTF8
Write-Host "  Installed: faster-whisper" -ForegroundColor DarkGreen

Write-Host "`n=== 4. Verifying SKILL.md Frontmatter ===" -ForegroundColor Cyan
$ok = 0; $bad = 0
Get-ChildItem $skillsDest -Directory | Sort-Object Name | ForEach-Object {
  $sm = Join-Path $_.FullName "SKILL.md"
  if ((Test-Path $sm) -and ((Get-Content $sm -Raw -Encoding UTF8) -match '(?s)^---\r?\n.*?name:\s*\S+.*?description:\s*.+?---\r?\n')) {
    $ok++
  } else {
    Write-Host "  MISSING/INVALID: $($_.Name)" -ForegroundColor Red
    $bad++
  }
}

Remove-Item $tempRoot -Recurse -Force -ErrorAction SilentlyContinue
Write-Host "`nDONE: $ok skills verified, $bad issues. Ready inside $skillsDest" -ForegroundColor Green
Write-Host "Note: Python 3.12+ (winget install Python.Python.3.12) is required for Python-backed skills (faster-whisper, earshot, real-sound, video-use, claude-video-effects)." -ForegroundColor Yellow
