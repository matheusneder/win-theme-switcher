# Creates the "ThemeSwitcher" scheduled task for the current user (no admin needed).
# Runs at 07:00, at 19:00, at logon and on resume from sleep/hibernate;
# if the PC was off/asleep at switch time, it also runs as soon as possible.
$script = Join-Path $PSScriptRoot 'theme-switch.ps1'

# conhost --headless keeps a console window from flashing on screen.
$action = New-ScheduledTaskAction -Execute 'conhost.exe' `
    -Argument "--headless powershell.exe -NoProfile -ExecutionPolicy Bypass -File `"$script`""

# Resume from sleep/hibernate: "The system has returned from a low power state" (System log).
$resumeQuery = "<QueryList><Query Id='0' Path='System'><Select Path='System'>" +
    "*[System[Provider[@Name='Microsoft-Windows-Power-Troubleshooter'] and EventID=1]]" +
    "</Select></Query></QueryList>"
$eventTriggerClass = Get-CimClass -Namespace 'Root/Microsoft/Windows/TaskScheduler' -ClassName 'MSFT_TaskEventTrigger'
$resume = New-CimInstance -CimClass $eventTriggerClass -ClientOnly -Property @{ Enabled = $true; Subscription = $resumeQuery }

$triggers = @(
    New-ScheduledTaskTrigger -Daily -At '07:00'
    New-ScheduledTaskTrigger -Daily -At '19:00'
    New-ScheduledTaskTrigger -AtLogOn -User "$env:USERDOMAIN\$env:USERNAME"
    $resume
)

$settings = New-ScheduledTaskSettingsSet -StartWhenAvailable -AllowStartIfOnBatteries `
    -DontStopIfGoingOnBatteries -ExecutionTimeLimit (New-TimeSpan -Minutes 5)

$principal = New-ScheduledTaskPrincipal -UserId "$env:USERDOMAIN\$env:USERNAME" -LogonType Interactive

Register-ScheduledTask -TaskName 'ThemeSwitcher' -Action $action -Trigger $triggers `
    -Settings $settings -Principal $principal -Force `
    -Description 'Light mode at 07:00, dark mode at 19:00, and a check at logon and on resume from sleep.' | Out-Null

Write-Host "Task 'ThemeSwitcher' installed. Applying the theme for the current time..."
Start-ScheduledTask -TaskName 'ThemeSwitcher'
