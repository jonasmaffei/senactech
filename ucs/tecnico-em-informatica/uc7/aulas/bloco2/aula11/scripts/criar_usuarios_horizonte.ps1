<#
    Cria os usuários da Horizonte Logística no domínio horizonte.local.

    Pré-requisitos:
      - executar no DC-HORIZONTE como Administrador;
      - OUs e grupos já criados conforme a atividade integradora;
      - módulo Active Directory instalado (já vem com o AD DS).

    Uso:
      .\criar_usuarios_horizonte.ps1

    Observação: script de apoio para laboratório. A atividade pode ser feita
    manualmente pelo console Active Directory Users and Computers.
#>

$Raiz  = "OU=Horizonte,DC=horizonte,DC=local"
$Senha = ConvertTo-SecureString "Senha@2026" -AsPlainText -Force

$usuarios = @(
    @{ Nome = "Beatriz Almeida"; Login = "beatriz.admin";    OU = "Administrativo"; Grupo = "GG_Administrativo" }
    @{ Nome = "Rafael Souza";    Login = "rafael.comercial"; OU = "Comercial";      Grupo = "GG_Comercial" }
    @{ Nome = "Camila Rocha";    Login = "camila.logistica"; OU = "Logistica";      Grupo = "GG_Logistica" }
    @{ Nome = "Diego Martins";   Login = "diego.suporte";    OU = "Suporte";        Grupo = "GG_Suporte" }
)

foreach ($u in $usuarios) {
    if (Get-ADUser -Filter "SamAccountName -eq '$($u.Login)'" -ErrorAction SilentlyContinue) {
        Write-Host "Usuário $($u.Login) já existe. Pulando..." -ForegroundColor Yellow
        continue
    }

    $partes = $u.Nome -split " ", 2

    New-ADUser `
        -Name $u.Nome `
        -GivenName $partes[0] `
        -Surname $partes[1] `
        -SamAccountName $u.Login `
        -UserPrincipalName "$($u.Login)@horizonte.local" `
        -Path "OU=$($u.OU),$Raiz" `
        -AccountPassword $Senha `
        -Enabled $true `
        -ChangePasswordAtLogon $false

    Add-ADGroupMember -Identity $u.Grupo -Members $u.Login

    Write-Host "Criado: $($u.Login) -> $($u.Grupo)" -ForegroundColor Green
}

Get-ADUser -Filter * -SearchBase $Raiz -Properties UserPrincipalName |
    Select-Object Name, SamAccountName, UserPrincipalName
