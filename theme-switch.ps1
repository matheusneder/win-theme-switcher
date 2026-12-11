# Applies light mode from 07:00 to 18:59 and dark mode from 19:00 to 06:59.
# Manual use: .\theme-switch.ps1 [-Mode Auto|Light|Dark]
param([ValidateSet('Auto', 'Light', 'Dark')][string]$Mode = 'Auto')

$LightStart = 7
$DarkStart = 19

if ($Mode -eq 'Auto') {
    $hour = (Get-Date).Hour
    $Mode = if ($hour -ge $LightStart -and $hour -lt $DarkStart) { 'Light' } else { 'Dark' }
}
$value = [int]($Mode -eq 'Light')

$key = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'
$current = Get-ItemProperty -Path $key
if ($current.AppsUseLightTheme -eq $value -and $current.SystemUsesLightTheme -eq $value) { return }

Set-ItemProperty -Path $key -Name AppsUseLightTheme -Value $value -Type DWord
Set-ItemProperty -Path $key -Name SystemUsesLightTheme -Value $value -Type DWord

# Notify Windows and open apps so the change applies immediately.
Add-Type -Namespace Win32 -Name Native -MemberDefinition @'
[DllImport("user32.dll", CharSet = CharSet.Unicode)]
public static extern IntPtr SendMessageTimeout(IntPtr hWnd, uint msg, UIntPtr wParam, string lParam, uint flags, uint timeout, out UIntPtr result);
'@
$result = [UIntPtr]::Zero
# HWND_BROADCAST, WM_SETTINGCHANGE, SMTO_ABORTIFHUNG
[Win32.Native]::SendMessageTimeout([IntPtr]0xffff, 0x1A, [UIntPtr]::Zero, 'ImmersiveColorSet', 2, 5000, [ref]$result) | Out-Null
