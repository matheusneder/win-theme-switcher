# Removes the "ThemeSwitcher" scheduled task.
Unregister-ScheduledTask -TaskName 'ThemeSwitcher' -Confirm:$false
Write-Host "Task 'ThemeSwitcher' removed."
