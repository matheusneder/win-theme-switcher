# Remove a tarefa agendada "ThemeSwitcher".
Unregister-ScheduledTask -TaskName 'ThemeSwitcher' -Confirm:$false
Write-Host "Tarefa 'ThemeSwitcher' removida."
