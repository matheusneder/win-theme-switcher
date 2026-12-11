# Cria a tarefa agendada "ThemeSwitcher" para o usuario atual (nao precisa de admin).
# Dispara as 07:00, as 19:00 e no logon; se o PC estava desligado/suspenso no horario, roda assim que possivel.
$script = Join-Path $PSScriptRoot 'theme-switch.ps1'

# conhost --headless evita que uma janela de console pisque na tela.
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
    -Description 'Modo claro as 07:00, modo escuro as 19:00 e verificacao no logon.' | Out-Null

Write-Host "Tarefa 'ThemeSwitcher' instalada. Aplicando o tema do horario atual..."
Start-ScheduledTask -TaskName 'ThemeSwitcher'
