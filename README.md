# win-theme-switcher

Switches the Windows 11 color mode (apps and system): **light at 07:00**, **dark at 19:00**.
At logon and on resume from sleep or hibernate, the current time is checked and the right mode is
applied. If the PC was off at switch time, the switch happens as soon as possible after it is back.

It runs as a Scheduled Task (`ThemeSwitcher`) for the current user, with no admin rights needed.

## Install / uninstall

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

```powershell
powershell -ExecutionPolicy Bypass -File .\uninstall.ps1
```

The task points to `theme-switch.ps1` in this folder: if you move the folder, run `install.ps1` again.

## Manual use

```powershell
powershell -ExecutionPolicy Bypass -File .\theme-switch.ps1 -Mode Light   # or Dark / Auto
```

The switch times are `$LightStart` and `$DarkStart` at the top of `theme-switch.ps1`.
