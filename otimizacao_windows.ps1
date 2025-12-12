<# 
===========================================================
 SCRIPT DE OTIMIZAÇÃO E MANUTENÇÃO DO WINDOWS
 Autor: Fernando Junior Batistela de Sousa
 Versão: 1.0
 Descrição:
     Script modular para otimizar, limpar e ajustar o Windows.
===========================================================
#>

# -----------------------------------------------------------
# 1) Verificar privilégios de administrador
# -----------------------------------------------------------
function Test-Admin {
    if (-not ([Security.Principal.WindowsPrincipal] `
        [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(`
        [Security.Principal.WindowsBuiltInRole]::Administrator)) {

        Write-Warning "Este script precisa ser executado como administrador!"
        Pause
        exit
    }
}

Test-Admin


# -----------------------------------------------------------
# 2) Desabilitar serviços desnecessários
# -----------------------------------------------------------
function Disable-Services {
    $services = @(
        "DiagTrack",
        "MapsBroker",
        "WSearch",     # Windows Search
        "SysMain"      # Superfetch
    )

    foreach ($s in $services) {
        try {
            Set-Service -Name $s -StartupType Disabled -ErrorAction Stop
            Write-Host "[OK] Serviço $s desativado." -ForegroundColor Green
        }
        catch {
            Write-Host "[ERRO] Não foi possível alterar o serviço $s." -ForegroundColor Red
        }
    }
}


# -----------------------------------------------------------
# 3) Limpeza de arquivos temporários
# -----------------------------------------------------------
function Clear-TempFiles {
    $paths = @(
        "$env:TEMP\*",
        "C:\Windows\Temp\*"
    )

    foreach ($p in $paths) {
        try {
            Remove-Item $p -Recurse -Force -ErrorAction Stop
            Write-Host "[OK] Temp limpo: $p" -ForegroundColor Green
        }
        catch {
            Write-Host "[ERRO] Não foi possível limpar: $p" -ForegroundColor Red
        }
    }
}


# -----------------------------------------------------------
# 4) Ajustes de desempenho
# -----------------------------------------------------------
function Performance-Tweaks {

    # Desabilitar efeitos visuais
    try {
        Set-ItemProperty `
            -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" `
            -Name VisualFXSetting `
            -Value 2

        Write-Host "[OK] Efeitos visuais ajustados." -ForegroundColor Green
    }
    catch {
        Write-Host "[ERRO] Falha ao aplicar ajustes visuais." -ForegroundColor Red
    }
}


# -----------------------------------------------------------
# 5) Restaurar pontos (opcional)
# -----------------------------------------------------------
function Create-RestorePoint {
    try {
        Checkpoint-Computer -Description "Pré-otimização" -RestorePointType MODIFY_SETTINGS
        Write-Host "[OK] Ponto de restauração criado." -ForegroundColor Green
    }
    catch {
        Write-Host "[ERRO] Não foi possível criar o ponto de restauração." -ForegroundColor Red
    }
}


# -----------------------------------------------------------
# 6) Menu principal (interface simples)
# -----------------------------------------------------------
function Show-Menu {
    Clear-Host
    Write-Host "============================================"
    Write-Host "     OTIMIZAÇÃO DO WINDOWS - MENU"
    Write-Host "============================================"
    Write-Host "1) Desabilitar serviços"
    Write-Host "2) Limpar arquivos temporários"
    Write-Host "3) Aplicar ajustes de desempenho"
    Write-Host "4) Criar ponto de restauração"
    Write-Host "5) Executar TUDO"
    Write-Host "0) Sair"
    Write-Host "============================================"
}

function Execute-All {
    Disable-Services
    Clear-TempFiles
    Performance-Tweaks
    Create-RestorePoint
}



# -----------------------------------------------------------
# 7) Loop do menu
# -----------------------------------------------------------
do {
    Show-Menu
    $op = Read-Host "Escolha uma opção"

    switch ($op) {
        1 { Disable-Services }
        2 { Clear-TempFiles }
        3 { Performance-Tweaks }
        4 { Create-RestorePoint }
        5 { Execute-All }
        0 { Write-Host "Saindo..." }
        default { Write-Warning "Opção inválida!" }
    }

    if ($op -ne 0) { Pause }

} until ($op -eq 0)
