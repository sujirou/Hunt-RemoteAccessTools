# Hunt-RemoteAccessTools

A lightweight, read-only PowerShell triage script for incident response and helpdesk investigations when unauthorized remote access is suspected on a Windows endpoint.

It audits active processes, installed Windows services, and Terminal Services event logs in a single pass—without modifying system state or requiring external modules.

---

## What It Checks

1. **Active Remote & RMM Processes**
   Scans running processes (and checks `code.exe` command-line arguments for active VS Code Remote Tunnels) against common remote access tools:
   * **Built-in Windows Tools:** Quick Assist (`QuickAssist.exe`), RDP (`mstsc.exe`, `TermService`), Remote Assistance (`msra.exe`)
   * **Consumer & Ad-Hoc Support:** AnyDesk, TeamViewer (including QuickSupport), Chrome Remote Desktop, Splashtop, GoTo Assist / Resolve, LogMeIn, Zoho Assist, RustDesk, Parsec, UltraViewer, AeroAdmin, AMMYY Admin, Supremo, Iperius Remote, ISL Light, FixMe.IT, Getscreen, RemotePC, Remote Utilities
   * **Commercial RMM Agents:** ScreenConnect / ConnectWise Control, NinjaOne, Datto RMM, N-able (N-sight / N-central / Take Control), Atera, Syncro, Action1, Pulseway, Kaseya VSA, ManageEngine Endpoint Central, BeyondTrust / Bomgar, NetSupport Manager, Dameware, Itarian / Comodo
   * **Open-Source RMMs, VNC & Reverse Tunnels:** MeshCentral, Tactical RMM, DWService, TightVNC, RealVNC, UltraVNC, Cloudflare Tunnel (`cloudflared`), VS Code Remote Tunnels, Tailscale, Twingate, ngrok

2. **Installed Remote & RMM Services**
   Lists matching services with full executable paths (`PathName`) and startup types—especially useful for verifying **ScreenConnect instance IDs** (`ScreenConnect Client (<16-char-hex-ID>)`) and spotting rogue secondary RMM installations.

3. **Recent RDP Session Activity**
   Pulls the latest session events from `Microsoft-Windows-TerminalServices-LocalSessionManager/Operational`:
   * **Event ID 21:** Session logon
   * **Event ID 24:** Session disconnect
   * **Event ID 25:** Session reconnect

---

## Requirements

* Windows 10 / 11 or Windows Server
* PowerShell 5.1 or later
* **Administrator privileges** (recommended so full binary paths and session logs are visible)

---

## Usage

### Option 1: Run from an Elevated PowerShell Window
An elevated PowerShell window opens in `C:\WINDOWS\system32` by default, while downloaded or transferred files land in folders like `Downloads` or `Documents\ScreenConnect\Files`. Running `.\Hunt-RemoteAccess.ps1` from the wrong working directory will return a file-not-found error—use whichever method below fits best:

* **Navigate (`cd`) to the script's directory first:**
  ```powershell
  cd "C:\Path\To\Folder"
  powershell -ExecutionPolicy Bypass -File .\Hunt-RemoteAccess.ps1
