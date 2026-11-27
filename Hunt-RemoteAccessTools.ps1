<#
.SYNOPSIS
    Comprehensive hunt for active remote access / RMM processes, installed services
    (including ScreenConnect instance IDs), and recent RDP session activity.
#>

$pattern = @(
    # Built-in Windows Remote Access
    'quickassist', 'termservice', 'mstsc', 'msra',
    # Consumer & Ad-Hoc Remote Support
    'anydesk', 'teamviewer', 'remoting_', 'splashtop', 'srfeature', 'srservice', 'strwinclt',
    'goto', 'g2ax_', 'g2svc', 'logmein', 'lmiguardian', 'zoho', 'rustdesk', 'parsec',
    'ultraviewer', 'aeroadmin', 'ammyy', 'supremo', 'iperius', 'isllight', 'fixmeit',
    'getscreen', 'remotepc', 'rutserv',
    # Commercial RMM Agents
    'screenconnect', 'ninja', 'cagservice', 'aemagent', 'winagent', 'basup', 'n-able', 'nable',
    'atera', 'syncro', 'action1', 'pcmontask', 'pulseway', 'agentmon', 'kaseya',
    'dcagent', 'manageengine', 'bomgar', 'beyondtrust', 'client32', 'netsupport',
    'dwrcs', 'dameware', 'itsmagent', 'itarian',
    # Open-Source RMMs, VNC & Reverse Tunnels
    'meshagent', 'tactical', 'dwagent', 'tvnserver', 'vnc', 'cloudflared', 'devtunnel',
    'tailscale', 'twingate', 'ngrok'
) -join '|'

Write-Host "=== 1. ACTIVE REMOTE / RMM PROCESSES ===" -ForegroundColor Cyan
$procs = Get-Process -ErrorAction SilentlyContinue | Where-Object {
    $_.ProcessName -match $pattern -or $_.Path -match $pattern
} | Select-Object ProcessName, Id, Path

# Also check if VS Code (code.exe) is actively running a Remote Tunnel
$vsCodeTunnels = Get-CimInstance Win32_Process -Filter "Name = 'code.exe'" -ErrorAction SilentlyContinue |
    Where-Object { $_.CommandLine -match '\btunnel\b' } |
    Select-Object @{N='ProcessName';E={$_.Name}}, @{N='Id';E={$_.ProcessId}}, @{N='Path';E={$_.CommandLine}}

$allProcs = @($procs) + @($vsCodeTunnels) | Where-Object { $_ }
if ($allProcs) {
    $allProcs | Format-Table -AutoSize -Wrap
} else {
    Write-Host "No matching processes running." -ForegroundColor Gray
}

Write-Host "`n=== 2. REMOTE / RMM SERVICES (CHECK SCREENCONNECT INSTANCE IDs) ===" -ForegroundColor Cyan
$svcs = Get-CimInstance Win32_Service -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -match $pattern -or $_.DisplayName -match $pattern -or $_.PathName -match $pattern } |
    Select-Object Name, DisplayName, State, StartMode, PathName
if ($svcs) {
    $svcs | Format-List
} else {
    Write-Host "No matching services installed." -ForegroundColor Gray
}

Write-Host "`n=== 3. RECENT RDP LOGON / RECONNECT EVENTS (IDs 21, 24, 25) ===" -ForegroundColor Cyan
$rdpEvents = Get-WinEvent -LogName 'Microsoft-Windows-TerminalServices-LocalSessionManager/Operational' -MaxEvents 25 -ErrorAction SilentlyContinue |
    Where-Object { $_.Id -in 21, 24, 25 } |
    Select-Object -First 15 TimeCreated, Id, Message
if ($rdpEvents) {
    $rdpEvents | Format-List
} else {
    Write-Host "No recent RDP session events found." -ForegroundColor Gray
}
