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

Add-Type -Namespace Win32 -Name Native -MemberDefinition @'
[DllImport("user32.dll", CharSet = CharSet.Unicode)]
public static extern IntPtr SendMessageTimeout(IntPtr hWnd, uint msg, UIntPtr wParam, string lParam, uint flags, uint timeout, out UIntPtr result);
[DllImport("user32.dll", CharSet = CharSet.Unicode)]
public static extern IntPtr FindWindow(string className, string windowName);
'@

# Notify Windows and open apps so the change applies immediately.
function Send-ColorChange {
    $result = [UIntPtr]::Zero
    # HWND_BROADCAST, WM_SETTINGCHANGE, SMTO_ABORTIFHUNG
    [Win32.Native]::SendMessageTimeout([IntPtr]0xffff, 0x1A, [UIntPtr]::Zero, 'ImmersiveColorSet', 2, 5000, [ref]$result) | Out-Null
}

# Taskbars on other monitors keep their old background after a mode change (Windows bug).
# Turning transparency off and back on makes Explorer redraw them with the new mode.
if ([Win32.Native]::FindWindow('Shell_SecondaryTrayWnd', $null) -ne [IntPtr]::Zero) {
    $transparency = if ($null -ne $current.EnableTransparency) { $current.EnableTransparency } else { 1 }
    Set-ItemProperty -Path $key -Name EnableTransparency -Value (1 - $transparency) -Type DWord
    Send-ColorChange
    Start-Sleep -Milliseconds 500
    Set-ItemProperty -Path $key -Name EnableTransparency -Value $transparency -Type DWord
}
Send-ColorChange
