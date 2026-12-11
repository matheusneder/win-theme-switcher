# Aplica o modo claro das 07:00 às 18:59 e o modo escuro das 19:00 às 06:59.
# Uso manual: .\theme-switch.ps1 [-Mode Auto|Light|Dark]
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

# Avisa o Windows e os apps abertos para aplicarem a mudança na hora.
Add-Type -Namespace Win32 -Name Native -MemberDefinition @'
[DllImport("user32.dll", CharSet = CharSet.Unicode)]
public static extern IntPtr SendMessageTimeout(IntPtr hWnd, uint msg, UIntPtr wParam, string lParam, uint flags, uint timeout, out UIntPtr result);
'@
$result = [UIntPtr]::Zero
# HWND_BROADCAST, WM_SETTINGCHANGE, SMTO_ABORTIFHUNG
[Win32.Native]::SendMessageTimeout([IntPtr]0xffff, 0x1A, [UIntPtr]::Zero, 'ImmersiveColorSet', 2, 5000, [ref]$result) | Out-Null
