#!/usr/bin/env python3
"""
Packages the standalone DEADBOLT: Noir Remaster for zero-asset-redistribution release.

Creates dist/DEADBOLT_Noir_Remaster/ AND dist/DEADBOLT_Noir_Remaster_v<VERSION>.zip containing:
  - Install_Noir_Remaster.bat    : 1-click Windows installer (zero Python needed, uses built-in PowerShell/.NET)
  - Uninstall_Noir_Remaster.bat  : 1-click restore back to vanilla data.win
  - installer/install.ps1        : PowerShell/.NET patcher (auto-finds Steam libraryfolders.vdf + drag-and-drop)
  - install_remaster.py          : Cross-platform Python 3 installer (Steam Deck / Linux / macOS; supports --uninstall)
  - noir_remaster.patch          : Compact GZip binary delta against vanilla/data.win (zero game assets redistributed)
  - README.md                    : Player & developer guide, controls, features
  - CHECKSUMS.txt                : Expected vanilla & remastered SHA256 hashes
  - deadbolt_noir_remaster.xdelta (if xdelta3 is installed on PATH)
"""
from __future__ import annotations
import gzip
import hashlib
import shutil
import struct
import subprocess
import sys
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
VANILLA = ROOT / "vanilla" / "data.win"
REMASTER = ROOT / "build" / "remaster_data.win"
README = ROOT / "remaster" / "README.md"
DIST = ROOT / "dist" / "DEADBOLT_Noir_Remaster"
VERSION = "1.0"
ZIP_OUT = ROOT / "dist" / f"DEADBOLT_Noir_Remaster_v{VERSION}.zip"

MAGIC = b"DBNRP002"
CHUNK = 4096


def sha256_bytes(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def make_delta(src: bytes, dst: bytes) -> bytes:
    """Deterministic zero-dependency binary delta using a 4 KiB chunk index + GZip stream."""
    src_hash = hashlib.sha256(src).digest()
    dst_hash = hashlib.sha256(dst).digest()

    index: dict[bytes, int] = {}
    for off in range(0, len(src) - CHUNK + 1, CHUNK):
        h = hashlib.blake2b(src[off : off + CHUNK], digest_size=12).digest()
        if h not in index:
            index[h] = off

    ops = bytearray()
    lit = bytearray()

    def flush_lit() -> None:
        if lit:
            ops.append(0)  # op 0: literal bytes
            ops.extend(struct.pack("<I", len(lit)))
            ops.extend(lit)
            lit.clear()

    i = 0
    n = len(dst)
    while i < n:
        if i + CHUNK <= n:
            h = hashlib.blake2b(dst[i : i + CHUNK], digest_size=12).digest()
            off = index.get(h)
            if off is not None and src[off : off + CHUNK] == dst[i : i + CHUNK]:
                mlen = CHUNK
                while i + mlen < n and off + mlen < len(src) and src[off + mlen] == dst[i + mlen]:
                    mlen += 1
                flush_lit()
                ops.append(1)  # op 1: copy from src
                ops.extend(struct.pack("<II", off, mlen))
                i += mlen
                continue
        adv = min(256, n - i)
        lit.extend(dst[i : i + adv])
        i += adv
    flush_lit()

    payload = gzip.compress(bytes(ops), compresslevel=9, mtime=0)
    header = MAGIC + struct.pack("<II", len(src), len(dst)) + src_hash + dst_hash
    return header + payload


def apply_delta(src: bytes, patch: bytes) -> bytes:
    if len(patch) < 80 or patch[:8] != MAGIC:
        raise ValueError("Invalid patch header")
    src_len, dst_len = struct.unpack("<II", patch[8:16])
    src_hash = patch[16:48]
    dst_hash = patch[48:80]
    if len(src) != src_len or hashlib.sha256(src).digest() != src_hash:
        raise ValueError("Input vanilla data.win does not match expected Steam DEADBOLT SHA256")
    ops = gzip.decompress(patch[80:])
    out = bytearray()
    pos = 0
    while pos < len(ops):
        op = ops[pos]
        pos += 1
        if op == 0:
            (ln,) = struct.unpack("<I", ops[pos : pos + 4])
            pos += 4
            out.extend(ops[pos : pos + ln])
            pos += ln
        elif op == 1:
            off, ln = struct.unpack("<II", ops[pos : pos + 8])
            pos += 8
            out.extend(src[off : off + ln])
        else:
            raise ValueError(f"Unknown patch opcode: {op}")
    res = bytes(out)
    if len(res) != dst_len or hashlib.sha256(res).digest() != dst_hash:
        raise ValueError("Patched output checksum mismatch")
    return res


INSTALL_BAT = r'''@echo off
title DEADBOLT: Noir Remaster - Installer
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0installer\install.ps1" -Action install -TargetPath "%~1"
echo.
pause
'''

UNINSTALL_BAT = r'''@echo off
title DEADBOLT: Noir Remaster - Uninstaller
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0installer\install.ps1" -Action uninstall -TargetPath "%~1"
echo.
pause
'''

INSTALL_PS1 = r'''param(
    [string]$Action = "install",
    [string]$TargetPath = ""
)
$ErrorActionPreference = "Stop"

function Get-Sha256Bytes([byte[]]$Bytes) {
    $sha = [System.Security.Cryptography.SHA256]::Create()
    try { return $sha.ComputeHash($Bytes) } finally { $sha.Dispose() }
}

function Compare-ByteArrays([byte[]]$A, [byte[]]$B) {
    if ($A.Length -ne $B.Length) { return $false }
    for ($i = 0; $i -lt $A.Length; $i++) {
        if ($A[$i] -ne $B[$i]) { return $false }
    }
    return $true
}

function Find-DeadboltDataWin([string]$Hint) {
    if ($Hint -and $Hint.Trim() -ne "") {
        $p = $Hint.Trim().Trim('"')
        if (Test-Path $p -PathType Container) { $p = Join-Path $p "data.win" }
        if (Test-Path $p -PathType Leaf) { return $p }
        throw "Path not found: $p"
    }

    $candidates = New-Object System.Collections.Generic.List[string]
    # 1. Check Steam Registry + libraryfolders.vdf
    $steamPaths = @()
    foreach ($rk in @("HKCU:\Software\Valve\Steam", "HKLM:\SOFTWARE\WOW6432Node\Valve\Steam", "HKLM:\SOFTWARE\Valve\Steam")) {
        if (Test-Path $rk) {
            $sp = (Get-ItemProperty $rk -ErrorAction SilentlyContinue).SteamPath
            if (-not $sp) { $sp = (Get-ItemProperty $rk -ErrorAction SilentlyContinue).InstallPath }
            if ($sp) { $steamPaths += ($sp -replace '/', '\') }
        }
    }
    foreach ($sp in ($steamPaths | Select-Object -Unique)) {
        $candidates.Add((Join-Path $sp "steamapps\common\DEADBOLT\data.win"))
        $vdf = Join-Path $sp "steamapps\libraryfolders.vdf"
        if (Test-Path $vdf) {
            $txt = Get-Content $vdf -Raw -ErrorAction SilentlyContinue
            foreach ($m in [regex]::Matches($txt, '"path"\s+"([^"]+)"')) {
                $lib = $m.Groups[1].Value -replace '\\\\', '\'
                $candidates.Add((Join-Path $lib "steamapps\common\DEADBOLT\data.win"))
            }
        }
    }
    # 2. Common fallback drives
    foreach ($drv in @("C", "D", "E", "F", "G")) {
        $candidates.Add("${drv}:\SteamLibrary\steamapps\common\DEADBOLT\data.win")
        $candidates.Add("${drv}:\Program Files (x86)\Steam\steamapps\common\DEADBOLT\data.win")
        $candidates.Add("${drv}:\Games\Steam\steamapps\common\DEADBOLT\data.win")
    }
    foreach ($c in ($candidates | Select-Object -Unique)) {
        if (Test-Path $c -PathType Leaf) { return $c }
    }
    throw "Could not auto-detect DEADBOLT's data.win. Drag and drop your DEADBOLT folder (or data.win) onto this .bat file!"
}

Write-Host "====================================================" -ForegroundColor Yellow
Write-Host "  DEADBOLT: Noir Remaster (Standalone Visual Mod)" -ForegroundColor Yellow
Write-Host "====================================================" -ForegroundColor Yellow

$target = Find-DeadboltDataWin $TargetPath
$backup = Join-Path (Split-Path $target -Parent) "data.win.vanilla.bak"
Write-Host "Found DEADBOLT: $target"

if ($Action -eq "uninstall") {
    if (-not (Test-Path $backup)) {
        throw "No vanilla backup found at: $backup`nUse Steam -> Verify Integrity of Game Files to restore vanilla DEADBOLT."
    }
    Copy-Item -Force $backup $target
    Write-Host "Restored vanilla DEADBOLT from backup!" -ForegroundColor Green
    exit 0
}

$rootDir = Split-Path (Split-Path $MyInvocation.MyCommand.Path -Parent) -Parent
$patchPath = Join-Path $rootDir "noir_remaster.patch"
if (-not (Test-Path $patchPath)) { throw "Missing patch file: $patchPath" }

$source = if (Test-Path $backup) { $backup } else { $target }
Write-Host "Reading vanilla data.win from: $source"
$srcBytes = [System.IO.File]::ReadAllBytes($source)
$patchBytes = [System.IO.File]::ReadAllBytes($patchPath)

if ($patchBytes.Length -lt 80) { throw "Patch file is truncated." }
$magic = [System.Text.Encoding]::ASCII.GetString($patchBytes, 0, 8)
if ($magic -ne "DBNRP002") { throw "Invalid patch header: $magic" }

$srcLen = [System.BitConverter]::ToUInt32($patchBytes, 8)
$dstLen = [System.BitConverter]::ToUInt32($patchBytes, 12)
$expSrcHash = $patchBytes[16..47]
$expDstHash = $patchBytes[48..79]

$actSrcHash = Get-Sha256Bytes $srcBytes
if ($srcBytes.Length -ne $srcLen -or -not (Compare-ByteArrays $actSrcHash $expSrcHash)) {
    throw "data.win does not match unmodded Steam DEADBOLT.`nVerify game files in Steam (or remove existing mods) and run again."
}

Write-Host "Applying Noir Remaster delta patch..."
$inMs = New-Object System.IO.MemoryStream($patchBytes, 80, ($patchBytes.Length - 80))
$gz = New-Object System.IO.Compression.GZipStream($inMs, [System.IO.Compression.CompressionMode]::Decompress)
$opsMs = New-Object System.IO.MemoryStream
$gz.CopyTo($opsMs)
$gz.Dispose()
$inMs.Dispose()
$ops = $opsMs.ToArray()
$opsMs.Dispose()

$outMs = New-Object System.IO.MemoryStream([int]$dstLen)
$pos = 0
while ($pos -lt $ops.Length) {
    $op = $ops[$pos]
    $pos++
    if ($op -eq 0) {
        $ln = [System.BitConverter]::ToInt32($ops, $pos)
        $pos += 4
        $outMs.Write($ops, $pos, $ln)
        $pos += $ln
    } elseif ($op -eq 1) {
        $off = [System.BitConverter]::ToInt32($ops, $pos)
        $ln = [System.BitConverter]::ToInt32($ops, $pos + 4)
        $pos += 8
        $outMs.Write($srcBytes, $off, $ln)
    } else {
        throw "Unknown patch opcode: $op"
    }
}
$outBytes = $outMs.ToArray()
$outMs.Dispose()

$actDstHash = Get-Sha256Bytes $outBytes
if ($outBytes.Length -ne $dstLen -or -not (Compare-ByteArrays $actDstHash $expDstHash)) {
    throw "Patched output SHA256 verification failed!"
}

if (-not (Test-Path $backup)) {
    Copy-Item -Force $target $backup
    Write-Host "Saved vanilla backup: $backup" -ForegroundColor Cyan
}

[System.IO.File]::WriteAllBytes($target, $outBytes)
$hex = ([System.BitConverter]::ToString($actDstHash) -replace '-', '').ToLower().Substring(0, 16)
Write-Host ""
Write-Host "SUCCESS! Installed DEADBOLT: Noir Remaster (SHA256: $hex)" -ForegroundColor Green
Write-Host "In-game controls:" -ForegroundColor White
Write-Host "  [F9]  Toggle Noir Remaster / Classic live"
Write-Host "  [F10] Open live Noir Remaster Config (Quality Tier, Presets, Sliders)"
Write-Host "  [F8]  Toggle Split-Screen Before/After Wipe (hold F8 + mouse or [ / ])"
'''

INSTALLER_PY = '''#!/usr/bin/env python3
"""Cross-platform zero-dependency installer for DEADBOLT: Noir Remaster (Linux / Steam Deck / macOS / Windows)."""
import gzip
import hashlib
import shutil
import struct
import sys
from pathlib import Path

MAGIC = b"DBNRP002"
DEFAULT_PATHS = [
    Path.home() / ".local/share/Steam/steamapps/common/DEADBOLT/data.win",
    Path.home() / ".steam/steam/steamapps/common/DEADBOLT/data.win",
    Path(r"C:/Program Files (x86)/Steam/steamapps/common/DEADBOLT/data.win"),
    Path(r"D:/SteamLibrary/steamapps/common/DEADBOLT/data.win"),
    Path(r"E:/SteamLibrary/steamapps/common/DEADBOLT/data.win"),
]


def apply_delta(src: bytes, patch: bytes) -> bytes:
    if len(patch) < 80 or patch[:8] != MAGIC:
        raise ValueError("Invalid noir_remaster.patch file")
    src_len, dst_len = struct.unpack("<II", patch[8:16])
    src_hash = patch[16:48]
    dst_hash = patch[48:80]
    if len(src) != src_len or hashlib.sha256(src).digest() != src_hash:
        raise ValueError(
            "data.win does not match unmodded Steam DEADBOLT.\\n"
            "Verify game files in Steam (or pass your vanilla data.win backup) and try again."
        )
    ops = gzip.decompress(patch[80:])
    out = bytearray()
    pos = 0
    while pos < len(ops):
        op = ops[pos]
        pos += 1
        if op == 0:
            (ln,) = struct.unpack("<I", ops[pos : pos + 4])
            pos += 4
            out.extend(ops[pos : pos + ln])
            pos += ln
        elif op == 1:
            off, ln = struct.unpack("<II", ops[pos : pos + 8])
            pos += 8
            out.extend(src[off : off + ln])
        else:
            raise ValueError(f"Unknown patch opcode: {op}")
    res = bytes(out)
    if len(res) != dst_len or hashlib.sha256(res).digest() != dst_hash:
        raise ValueError("Patched output SHA256 verification failed!")
    return res


def main() -> None:
    args = [a for a in sys.argv[1:] if a != "--uninstall"]
    uninstall = "--uninstall" in sys.argv[1:]
    patch_path = Path(__file__).resolve().parent / "noir_remaster.patch"

    if args:
        target = Path(args[0])
        if target.is_dir():
            target = target / "data.win"
    else:
        target = next((p for p in DEFAULT_PATHS if p.exists()), None)
        if target is None:
            sys.exit("Usage: python3 install_remaster.py [--uninstall] <path/to/DEADBOLT/data.win>")

    backup = target.with_name("data.win.vanilla.bak")
    if uninstall:
        if not backup.exists():
            sys.exit(f"No vanilla backup found at: {backup}")
        shutil.copy2(backup, target)
        print(f"Restored vanilla DEADBOLT from {backup}")
        return

    if not patch_path.exists():
        sys.exit(f"Missing patch file: {patch_path}")
    source = backup if backup.exists() else target
    if not source.exists():
        sys.exit(f"Not found: {source}")

    print(f"Reading vanilla data.win from: {source}")
    out_bytes = apply_delta(source.read_bytes(), patch_path.read_bytes())

    if not backup.exists():
        shutil.copy2(target, backup)
        print(f"Saved vanilla backup to: {backup}")

    target.write_bytes(out_bytes)
    print(f"Installed DEADBOLT: Noir Remaster to {target} (SHA256: {hashlib.sha256(out_bytes).hexdigest()[:16]})")
    print("Controls: [F9] Toggle Remaster | [F10] Live Config | [F8] Split-Screen Compare")


if __name__ == "__main__":
    main()
'''


def main() -> None:
    if not VANILLA.exists() or not REMASTER.exists():
        sys.exit("Run ./build_remaster.sh first so both vanilla/data.win and build/remaster_data.win exist.")

    src = VANILLA.read_bytes()
    dst = REMASTER.read_bytes()
    patch = make_delta(src, dst)

    # Round-trip self-test!
    rebuilt = apply_delta(src, patch)
    assert rebuilt == dst, "Round-trip delta verification failed!"

    if DIST.exists():
        shutil.rmtree(DIST)
    (DIST / "installer").mkdir(parents=True, exist_ok=True)

    (DIST / "noir_remaster.patch").write_bytes(patch)
    (DIST / "Install_Noir_Remaster.bat").write_text(INSTALL_BAT, encoding="utf-8", newline="\r\n")
    (DIST / "Uninstall_Noir_Remaster.bat").write_text(UNINSTALL_BAT, encoding="utf-8", newline="\r\n")
    (DIST / "installer" / "install.ps1").write_text(INSTALL_PS1, encoding="utf-8", newline="\r\n")
    (DIST / "install_remaster.py").write_text(INSTALLER_PY, encoding="utf-8", newline="\n")
    shutil.copy2(README, DIST / "README.md")

    v_sha = sha256_bytes(src)
    r_sha = sha256_bytes(dst)
    p_sha = sha256_bytes(patch)
    (DIST / "CHECKSUMS.txt").write_text(
        f"DEADBOLT: Noir Remaster v{VERSION} Standalone Release\n"
        f"vanilla/data.win      SHA256: {v_sha}\n"
        f"remaster_data.win     SHA256: {r_sha}\n"
        f"noir_remaster.patch   SHA256: {p_sha} ({len(patch):,} bytes)\n",
        encoding="utf-8",
    )

    xdelta_bin = shutil.which("xdelta3")
    if xdelta_bin:
        xd_out = DIST / "deadbolt_noir_remaster.xdelta"
        subprocess.run([xdelta_bin, "-f", "-e", "-s", str(VANILLA), str(REMASTER), str(xd_out)], check=True)

    # Create ready-to-upload zip archive
    if ZIP_OUT.exists():
        ZIP_OUT.unlink()
    with zipfile.ZipFile(ZIP_OUT, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=9) as zf:
        for fp in sorted(DIST.rglob("*")):
            if fp.is_file():
                arcname = Path("DEADBOLT_Noir_Remaster") / fp.relative_to(DIST)
                zf.write(fp, arcname.as_posix())

    print(f"Packaged standalone release -> {DIST}")
    print(f"  noir_remaster.patch : {len(patch):,} bytes (GZip delta, round-trip verified 100% bit-exact!)")
    print(f"  release zip         : {ZIP_OUT} ({ZIP_OUT.stat().st_size:,} bytes)")
    print(f"  remaster_data.win   : {r_sha[:16]}")


if __name__ == "__main__":
    main()
