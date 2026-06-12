# Phase 1 - Installation AD DS et création de la forêt laplateforme.io
# Exécuter en tant qu'Administrateur

Set-ExecutionPolicy Unrestricted -Force

Install-WindowsFeature -Name AD-Domain-Services -IncludeManagementTools

Install-ADDSForest -DomainName "laplateforme.io" -DomainNetbiosName "LAPLATEFORME" -ForestMode "WinThreshold" -DomainMode "WinThreshold" -InstallDns:$true -SafeModeAdministratorPassword (ConvertTo-SecureString "Azerty_2025!" -AsPlainText -Force) -Force