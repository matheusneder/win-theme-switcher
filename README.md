# win-theme-switcher

Alterna o modo de cor do Windows 11 (apps e sistema): **claro às 07:00**, **escuro às 19:00**.
No logon, o horário é verificado e o modo certo é aplicado. Se o PC estava desligado ou suspenso
no horário da troca, ela acontece assim que ele voltar.

Funciona com uma Tarefa Agendada (`ThemeSwitcher`) no usuário atual, sem precisar de admin.

## Instalar / remover

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

```powershell
powershell -ExecutionPolicy Bypass -File .\uninstall.ps1
```

A tarefa aponta para `theme-switch.ps1` nesta pasta: se mover a pasta, rode `install.ps1` de novo.

## Uso manual

```powershell
powershell -ExecutionPolicy Bypass -File .\theme-switch.ps1 -Mode Light   # ou Dark / Auto
```

Os horários ficam em `$LightStart` e `$DarkStart` no topo de `theme-switch.ps1`.
