#Requires -Version 7.2
<#
.SYNOPSIS
    Checagem rápida de segurança de identidade no Microsoft Entra ID (versão free, somente leitura).

.DESCRIPTION
    3 checagens essenciais, com saída em tela e CSV:
      1. Usuários sem MFA registrado
      2. Quantidade de Administradores Globais
      3. Bloqueio de autenticação legada

    Nenhuma configuração é alterada.

.EXAMPLE
    .\Invoke-M365QuickCheck.ps1

.NOTES
    Permissões: AuditLog.Read.All, Directory.Read.All, Policy.Read.All, RoleManagement.Read.Directory
    Autor: André Ferreira — https://andre0silva.github.io — Licença MIT
#>
[CmdletBinding()]
param([string] $OutputFolder = (Join-Path (Get-Location) ("quickcheck_{0:yyyyMMdd_HHmm}" -f (Get-Date))))

$ErrorActionPreference = 'Stop'
if (-not (Get-MgContext)) {
    Connect-MgGraph -Scopes 'AuditLog.Read.All', 'Directory.Read.All', 'Policy.Read.All', 'RoleManagement.Read.Directory' -NoWelcome
}
New-Item -ItemType Directory -Path $OutputFolder -Force | Out-Null
$summary = [System.Collections.Generic.List[object]]::new()

function Show-Result($Check, $Status, $Finding) {
    $summary.Add([pscustomobject]@{ Checagem = $Check; Status = $Status; Resultado = $Finding })
    $color = @{ OK = 'Green'; 'Atenção' = 'Yellow'; Falha = 'Red'; Erro = 'Magenta' }[$Status]
    Write-Host ("[{0}] {1} — {2}" -f $Status, $Check, $Finding) -ForegroundColor $color
}

# 1. MFA
try {
    $reg = Get-MgReportAuthenticationMethodUserRegistrationDetail -All | Where-Object { $_.UserType -eq 'member' }
    $noMfa = @($reg | Where-Object { -not $_.IsMfaRegistered } | Select-Object UserPrincipalName, UserDisplayName, IsAdmin)
    $noMfa | Export-Csv (Join-Path $OutputFolder 'usuarios_sem_mfa.csv') -NoTypeInformation -Encoding UTF8
    $pct = if ($reg.Count) { [math]::Round(100 * $noMfa.Count / $reg.Count, 1) } else { 0 }
    $st = if ($noMfa.Count -eq 0) { 'OK' } elseif ($pct -le 5) { 'Atenção' } else { 'Falha' }
    Show-Result 'Usuários sem MFA registrado' $st "$($noMfa.Count) de $($reg.Count) ($pct%)"
}
catch { Show-Result 'Usuários sem MFA registrado' 'Erro' $_.Exception.Message }

# 2. Administradores Globais
try {
    $role = Get-MgDirectoryRole -Filter "roleTemplateId eq '62e90394-69f5-4237-9190-012177145e10'"
    $gas = @(if ($role) { Get-MgDirectoryRoleMember -DirectoryRoleId $role.Id -All | ForEach-Object {
        [pscustomobject]@{ Nome = $_.AdditionalProperties['displayName']; UPN = $_.AdditionalProperties['userPrincipalName'] } } })
    $gas | Export-Csv (Join-Path $OutputFolder 'administradores_globais.csv') -NoTypeInformation -Encoding UTF8
    $st = if ($gas.Count -ge 2 -and $gas.Count -le 4) { 'OK' } elseif ($gas.Count -le 6) { 'Atenção' } else { 'Falha' }
    Show-Result 'Administradores Globais' $st "$($gas.Count) ativo(s) (recomendado: 2 a 4)"
}
catch { Show-Result 'Administradores Globais' 'Erro' $_.Exception.Message }

# 3. Autenticação legada
try {
    $sd = Get-MgPolicyIdentitySecurityDefaultEnforcementPolicy
    $block = Get-MgIdentityConditionalAccessPolicy -All | Where-Object {
        $_.State -eq 'enabled' -and ($_.Conditions.ClientAppTypes -contains 'exchangeActiveSync' -or $_.Conditions.ClientAppTypes -contains 'other') -and
        ($_.GrantControls.BuiltInControls -contains 'block') }
    if ($block -or $sd.IsEnabled) { Show-Result 'Bloqueio de autenticação legada' 'OK' 'Autenticação legada bloqueada' }
    else { Show-Result 'Bloqueio de autenticação legada' 'Falha' 'Nenhuma política bloqueia autenticação legada (ela ignora o MFA)' }
}
catch { Show-Result 'Bloqueio de autenticação legada' 'Erro' $_.Exception.Message }

$summary | Export-Csv (Join-Path $OutputFolder 'resumo.csv') -NoTypeInformation -Encoding UTF8
Write-Host "`nArquivos em: $OutputFolder"
Write-Host 'Quer 14 checagens, nota geral e relatório HTML executivo? Veja o Kit Assessment completo: https://andre0silva.github.io/kits/assessment/' -ForegroundColor Magenta
