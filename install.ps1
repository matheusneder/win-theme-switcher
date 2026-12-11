# Creates the "ThemeSwitcher" scheduled task for the current user (no admin needed).
# Runs at 07:00, at 19:00 and at logon; if the PC was off/asleep at switch time, it runs as soon as possible.
$script = Join-Path $PSScriptRoot 'theme-switch.ps1'

# conhost --headless keeps a console window from flashing on screen.
$action = New-ScheduledTaskAction -Execute 'conhost.exe' `
    -Argument "--headless powershell.exe -NoProfile -ExecutionPolicy Bypass -File `"$script`""

$triggers = @(
    New-ScheduledTaskTrigger -Daily -At '07:00'
    New-ScheduledTaskTrigger -Daily -At '19:00'
    New-ScheduledTaskTrigger -AtLogOn -User "$env:USERDOMAIN\$env:USERNAME"
)

$settings = New-ScheduledTaskSettingsSet -StartWhenAvailable -AllowStartIfOnBatteries `
    -DontStopIfGoingOnBatteries -ExecutionTimeLimit (New-TimeSpan -Minutes 5)

$principal = New-ScheduledTaskPrincipal -UserId "$env:USERDOMAIN\$env:USERNAME" -LogonType Interactive

Register-ScheduledTask -TaskName 'ThemeSwitcher' -Action $action -Trigger $triggers `
    -Settings $settings -Principal $principal -Force `
    -Description 'Light mode at 07:00, dark mode at 19:00, and a check at logon.' | Out-Null

Write-Host "Task 'ThemeSwitcher' installed. Applying the theme for the current time..."
Start-ScheduledTask -TaskName 'ThemeSwitcher'
