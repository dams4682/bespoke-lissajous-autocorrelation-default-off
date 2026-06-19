# BespokeSynth Lissajous Autocorrelation Default Off

Small Windows patch for one specific BespokeSynth build.

It changes the compiled default for the `lissajous` module option:

```json
"autocorrelation": false
```

This is useful if you prefer the Lissajous module to open in stereo-width mode by default instead of autocorrelation mode.

## Important

This patch is intentionally narrow.

- Target: `BespokeSynth.exe`
- Platform: Windows
- Tested build: BespokeSynth `1.3.0`
- Expected file size: `14401536` bytes
- Expected original SHA-256:
  `79BB2D5CC2EAF9842FD589CA3E3EE97A568B08FF9DF821C66BB360E5BB9521C0`
- Patch offset: `0x2410BA`
- Expected original bytes: `41 B1 01`
- Patched bytes: `41 B1 00`

If your executable is different, the script stops and does not patch it. This may not work on other BespokeSynth versions, nightly builds, debug builds, non-Windows builds, or repacked installers.

## What It Does

The upstream code uses `true` as the default for `autocorrelation` when the setting is not present in saved module data. This patch changes only that compiled default argument to `false`.

Existing projects that already saved `"autocorrelation": true` will keep their saved value. This affects newly created/default-loaded Lissajous module state where the option is not already stored.

## Usage

Open PowerShell as Administrator, then run:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\patch-lissajous-autocorrelation.ps1
```

By default the script patches:

```text
C:\Program Files\BespokeSynth\BespokeSynth.exe
```

To patch another path:

```powershell
.\patch-lissajous-autocorrelation.ps1 -Path "D:\Apps\BespokeSynth\BespokeSynth.exe"
```

The script creates a backup next to the executable before writing.

## Restore

To restore from a backup created by the patch script:

```powershell
.\restore-from-backup.ps1 -BackupPath "C:\Program Files\BespokeSynth\BespokeSynth.exe.bak-autocorrelation-YYYYMMDD-HHMMSS"
```

## Safety

This repository does not include a modified BespokeSynth executable. It only provides a transparent byte patch script with strict validation.

Do not publish patched application binaries unless you have verified the license and distribution requirements yourself.

## License

MIT for the scripts in this repository. BespokeSynth itself is not included here and remains under its own license.
