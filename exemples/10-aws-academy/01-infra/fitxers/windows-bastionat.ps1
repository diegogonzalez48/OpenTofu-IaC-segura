<powershell>
# Bastionament bàsic de Windows Server 2025 a la primera arrencada (EC2Launch v2).
$ErrorActionPreference = 'Stop'
Start-Transcript -Path 'C:\ProgramData\bastionat-opentofu.log' -Append

# Tallafocs actiu a tots els perfils, entrada bloquejada per defecte.
Set-NetFirewallProfile -Profile Domain,Public,Private -Enabled True -DefaultInboundAction Block -DefaultOutboundAction Allow

# SMBv1 fora (vector clàssic de cucs com WannaCry) i signatura SMB obligatòria.
Disable-WindowsOptionalFeature -Online -FeatureName SMB1Protocol -NoRestart -ErrorAction SilentlyContinue
Set-SmbServerConfiguration -EnableSMB1Protocol $false -RequireSecuritySignature $true -Force

# RDP només amb autenticació a nivell de xarxa (NLA).
Set-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp' -Name 'UserAuthentication' -Value 1

# Microsoft Defender: protecció en temps real i actualització de signatures.
Set-MpPreference -DisableRealtimeMonitoring $false
Update-MpSignature -ErrorAction SilentlyContinue

# Auditoria d'inicis de sessió (per a l'anàlisi forense posterior).
auditpol /set /subcategory:"Logon" /success:enable /failure:enable

Stop-Transcript
</powershell>
<persist>false</persist>
