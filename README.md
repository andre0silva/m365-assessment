# M365 Quick Check — segurança de identidade em 1 minuto

Três perguntas que todo tenant Microsoft 365 deveria responder hoje, com um script somente leitura:

1. Quantos usuários ainda não têm MFA registrado?
2. Quantos Administradores Globais existem (e deveriam ser só 2 a 4)?
3. A autenticação legada, que ignora o MFA, está bloqueada?

O script **não altera nada** no tenant. Ele só lê e grava os resultados em CSV.

![demo](docs/demo.gif)

## Como usar

```powershell
Install-Module Microsoft.Graph -Scope CurrentUser
git clone https://github.com/andre0silva/m365-assessment.git
cd m365-assessment
.\Invoke-M365QuickCheck.ps1
```

Permissões delegadas usadas: `AuditLog.Read.All`, `Directory.Read.All`, `Policy.Read.All`, `RoleManagement.Read.Directory`. Uma conta com o papel **Global Reader** é suficiente.

## Saída

| Arquivo | Conteúdo |
| --- | --- |
| resumo.csv | Status de cada checagem |
| usuarios_sem_mfa.csv | Quem precisa registrar MFA |
| administradores_globais.csv | Quem tem o papel de Administrador Global |

## Free x Kit Assessment completo

| Recurso | Free | Completo |
| --- | :---: | :---: |
| MFA, Administradores Globais, autenticação legada | ✅ | ✅ |
| Administradores sem MFA | — | ✅ |
| Contas e convidados inativos | — | ✅ |
| Contas desabilitadas com licença e licenças paradas | — | ✅ |
| Security Defaults x Acesso Condicional e políticas esquecidas em modo relatório | — | ✅ |
| Consentimento de aplicativos e permissões padrão de usuários | — | ✅ |
| Aplicativos com permissões de alto privilégio no Graph | — | ✅ |
| Segredos e certificados vencendo | — | ✅ |
| Nota geral e relatório HTML executivo | — | ✅ |
| Checklist de remediação priorizado | — | ✅ |

**[Conheça o Kit Assessment completo →](https://andre0silva.github.io/kits/assessment/)**

## Sobre o autor

André Ferreira, especialista em infraestrutura e segurança de identidade (IAM) com mais de 15 anos em TI.

[LinkedIn](https://www.linkedin.com/in/andreferreira-infrati/) · [Portfólio e guias](https://andre0silva.github.io)

## Licença

MIT.
