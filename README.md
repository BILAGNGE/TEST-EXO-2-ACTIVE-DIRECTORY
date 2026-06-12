# TEST-EXO-2-ACTIVE-DIRECTORY

# Exercice 02 — Active Directory : laplateforme.io

## Environnement

- **Hyperviseur** : VirtualBox
- **OS** : Windows Server 2016 Standard (Desktop Experience)
- **Outil** : PowerShell (en tant qu'Administrateur)

---

## Phase 1 — Installation et création de la forêt AD

### 1. Autoriser l'exécution de scripts
```powershell
Set-ExecutionPolicy Unrestricted -Force
```

### 2. Installer le rôle AD DS
```powershell
Install-WindowsFeature -Name AD-Domain-Services -IncludeManagementTools
```

### 3. Créer la forêt laplateforme.io
```powershell
Install-ADDSForest -DomainName "laplateforme.io" -DomainNetbiosName "LAPLATEFORME" -ForestMode "WinThreshold" -DomainMode "WinThreshold" -InstallDns:$true -SafeModeAdministratorPassword (ConvertTo-SecureString "Azerty_2025!" -AsPlainText -Force) -Force
```

> Le serveur redémarre automatiquement après cette commande.

---

## Phase 2 — Peuplement de l'AD

Après le redémarrage, le script `populate.ps1` est exécuté. Il réalise les opérations suivantes :

### 1. Création des OUs
```
LaPlateforme/
├── Utilisateurs
└── Groupes
```

### 2. Création des groupes
Les groupes sont extraits automatiquement depuis les données CSV :
Animation, As, ASH, Hébergement, cadre de santé, Cadres, Médical, Comptable, Administratif, Directeur, Technique, Maîtresse de Maison, Médecin, Psychologue, Secrétaire, IDE

### 3. Création des utilisateurs
17 utilisateurs créés depuis le CSV avec :
- **SamAccountName** : initiale du prénom + nom (ex: `mthillot` pour Marc THILLOT)
- **Mot de passe** : `Azerty_2025!`
- **Changement de mot de passe forcé** à la première connexion

### 4. Affectation aux groupes
Chaque utilisateur est affecté à ses groupes définis dans le CSV. Un utilisateur peut appartenir à plusieurs groupes (jusqu'à 6).

---

## Vérifications

```powershell
# Nombre d'utilisateurs
(Get-ADUser -Filter * -SearchBase "OU=Utilisateurs,OU=LaPlateforme,DC=laplateforme,DC=io").Count
# Résultat attendu : 17

# Liste des groupes
Get-ADGroup -Filter * -SearchBase "OU=Groupes,OU=LaPlateforme,DC=laplateforme,DC=io" | Select-Object Name

# Groupes de THILLOT (doit afficher 6 groupes)
(Get-ADUser -Identity "mthillot" -Properties MemberOf).MemberOf | ForEach-Object { ($_ -split ',')[0] -replace 'CN=' }

# Vérification du changement de mot de passe forcé
Get-ADUser -Filter * -SearchBase "OU=Utilisateurs,OU=LaPlateforme,DC=laplateforme,DC=io" -Properties PasswordExpired | Select-Object Name, PasswordExpired
# PasswordExpired = True pour tous les utilisateurs
```

---

## Résultat final

| Élément | Valeur |
|---|---|
| Domaine | laplateforme.io |
| Utilisateurs créés | 17 |
| Groupes créés | 16 |
| Mot de passe | Azerty_2025! |
| Changement mdp à la 1ère connexion | Oui |
