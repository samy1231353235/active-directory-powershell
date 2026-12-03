# Objectif : Creer les utilisateurs, groupes et OU Active Directory a partir du fichier CSV
# Nom : Samy Merrouchi
# Date : 18/09/2026
# Prérequis : Windows Server 2022, domaine test.local, module ActiveDirectory et droits administrateur
# Variables à changer : chemin du fichier CSV, nom de domaine et OU racine
# Procédure d'annulation : supprimer les utilisateurs, groupes et OU crees par le script.


#-----------------------------------------------------------------
# LIRE LE FICHIER

[CmdletBinding()]
param(
    [string]$CsvPath = (Join-Path $PSScriptRoot 'enseignantsTP.csv'),
    [switch]$Apply
)
$ErrorActionPreference = 'Stop'
$enseignants = Import-Csv -LiteralPath $CsvPath -Delimiter ';'
if (-not $enseignants) { throw 'CSV empty.' }
$required = @('nom','prenom','Dept','numEmp','ExtensionTel','coordinateur','DateExpirCompte')
foreach ($column in $required) {
    if ($enseignants[0].PSObject.Properties.Name -notcontains $column) { throw "Missing CSV column: $column" }
}
foreach ($row in $enseignants) {
    if ($row.nom -notmatch '^[A-Za-z0-9-]+$' -or $row.prenom -notmatch '^[A-Za-z0-9-]+$' -or $row.Dept -notmatch '^[A-Za-z0-9-]+$') { throw 'Use simple ASCII names and department identifiers in this lab.' }
    if ("$($row.nom).$($row.prenom)".Length -gt 20) { throw 'Account name exceeds 20 characters.' }
    if ($row.DateExpirCompte) { [void][datetime]::ParseExact($row.DateExpirCompte, 'yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture) }
}
$duplicates = $enseignants | Group-Object { "$($_.nom).$($_.prenom)" } | Where-Object Count -gt 1
if ($duplicates) { throw 'Duplicate account names in CSV.' }
if (-not $Apply) {
    Write-Host "Preview only: $($enseignants.Count) CSV records; no AD changes."
    return
}
Import-Module ActiveDirectory
if ((Get-ADDomain).DNSRoot -ne 'test.local') { throw 'This lab script is restricted to test.local.' }
function New-LabAccountPassword {
    $bytes = New-Object byte[] 24
    $rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
    try { $rng.GetBytes($bytes) } finally { $rng.Dispose() }
    ConvertTo-SecureString (([Convert]::ToBase64String($bytes)) + 'aA1!') -AsPlainText -Force
}


#-----------------------------------------------------------------
# CONSTRUIRE LA LISTE DES DEPARTEMENTS UNIQUES

$departements = @()

foreach ($enseignant in $enseignants) {

    if ($departements -notcontains $enseignant.Dept) {
        $departements += $enseignant.Dept
    }
}

$departements.Count


#-----------------------------------------------------------------
# CREER LES OU ET LES GROUPES DES DEPARTEMENTS

foreach ($departement in $departements) {

    $ou = Get-ADOrganizationalUnit -Filter "Name -eq '$departement'" -ErrorAction SilentlyContinue

    if (-not $ou) {
        New-ADOrganizationalUnit -Name $departement -Path "DC=test,DC=local"
    }

    $nomGroupe = "profs$departement"

    $groupe = Get-ADGroup -Filter "Name -eq '$nomGroupe'" -ErrorAction SilentlyContinue

    if (-not $groupe) {
        New-ADGroup -Name $nomGroupe -GroupScope Global -GroupCategory Security -Path "CN=Users,DC=test,DC=local"
    }
}


#-----------------------------------------------------------------
# CREER LE GROUPE COORDINATEURS

$groupeCoordinateurs = Get-ADGroup -Filter "Name -eq 'coordinateurs'" -ErrorAction SilentlyContinue

if (-not $groupeCoordinateurs) {
    New-ADGroup -Name "coordinateurs" -GroupScope Global -GroupCategory Security -Path "CN=Users,DC=test,DC=local"
}


#-----------------------------------------------------------------
# TRAITER LES ENSEIGNANTS

foreach ($enseignant in $enseignants) {

    $nomCompte = "$($enseignant.nom).$($enseignant.prenom)"
    $nomConnexion = "$nomCompte@test.local"
    $nomAffiche = "$($enseignant.prenom) $($enseignant.nom)"

    if ($enseignant.coordinateur -eq "oui") {
        $description = "coordinateur - lab"
    }
    else {
        $description = "enseignant - lab"
    }


    $cheminOU = "OU=$($enseignant.Dept),DC=test,DC=local"

    $utilisateur = Get-ADUser -Filter "SamAccountName -eq '$nomCompte'" -ErrorAction SilentlyContinue

    if (-not $utilisateur) {

        # Set a unique temporary password via an approved channel before enabling.
        $motDePasseSecurise = New-LabAccountPassword
        New-ADUser -Name $nomCompte -SamAccountName $nomCompte -UserPrincipalName $nomConnexion -GivenName $enseignant.prenom -Surname $enseignant.nom -DisplayName $nomAffiche -Description $description -EmployeeNumber $enseignant.numEmp -Department $enseignant.Dept -OfficePhone $enseignant.ExtensionTel -Path $cheminOU -AccountPassword $motDePasseSecurise -Enabled $false -ChangePasswordAtLogon $true
    }

    if ($enseignant.DateExpirCompte -ne "") {

        $dateExpiration = [datetime]::ParseExact($enseignant.DateExpirCompte, "yyyy-MM-dd", $null)

        Set-ADAccountExpiration -Identity $nomCompte -DateTime $dateExpiration
    }

    $groupeDepartement = "profs$($enseignant.Dept)"

    $membreDepartement = Get-ADGroupMember -Identity $groupeDepartement | Where-Object { $_.SamAccountName -eq $nomCompte }

    if (-not $membreDepartement) {
        Add-ADGroupMember -Identity $groupeDepartement -Members $nomCompte
    }

    if ($enseignant.coordinateur -eq "oui") {

        $membreCoordinateurs = Get-ADGroupMember -Identity "coordinateurs" | Where-Object { $_.SamAccountName -eq $nomCompte }

        if (-not $membreCoordinateurs) {
            Add-ADGroupMember -Identity "coordinateurs" -Members $nomCompte
        }
    }
}


#-----------------------------------------------------------------
# VERIFICATION DES COMPTES PAR DEPARTEMENT

Write-Host ""
Write-Host "VERIFICATION DES COMPTES PAR DEPARTEMENT"

foreach ($departement in $departements) {

    $enseignantsDepartement = $enseignants | Where-Object { $_.Dept -eq $departement }

    $utilisateursAD = Get-ADUser -Filter * -SearchBase "OU=$departement,DC=test,DC=local"

    $nombreCSV = $enseignantsDepartement.Count
    $nombreAD = $utilisateursAD.Count

    if ($nombreCSV -eq $nombreAD) {

        Write-Host "$departement : OK ($nombreAD/$nombreCSV)"
    }
    else {

        Write-Host "$departement : ECART (CSV=$nombreCSV AD=$nombreAD)"

        foreach ($enseignant in $enseignantsDepartement) {

            $nomCompte = "$($enseignant.nom).$($enseignant.prenom)"

            $utilisateurAD = $utilisateursAD | Where-Object { $_.SamAccountName -eq $nomCompte }

            if (-not $utilisateurAD) {
                Write-Host "MANQUANT : $nomCompte"
            }
        }

        foreach ($utilisateurAD in $utilisateursAD) {

            $enseignantCSV = $enseignantsDepartement | Where-Object { "$($_.nom).$($_.prenom)" -eq $utilisateurAD.SamAccountName }

            if (-not $enseignantCSV) {
                Write-Host "EN TROP : $($utilisateurAD.SamAccountName)"
            }
        }
    }
}


#-----------------------------------------------------------------
# VERIFICATION DES COORDINATEURS

Write-Host ""
Write-Host "VERIFICATION DES COORDINATEURS"

$coordinateursCSV = $enseignants | Where-Object { $_.coordinateur -eq "oui" }

$coordinateursAD = Get-ADGroupMember -Identity "coordinateurs"

$nombreCSV = $coordinateursCSV.Count
$nombreAD = $coordinateursAD.Count

if ($nombreCSV -eq $nombreAD) {

    Write-Host "Coordinateurs : OK ($nombreAD/$nombreCSV)"
}
else {

    Write-Host "Coordinateurs : ECART (CSV=$nombreCSV AD=$nombreAD)"

    foreach ($enseignant in $coordinateursCSV) {

        $nomCompte = "$($enseignant.nom).$($enseignant.prenom)"

        $coordinateurAD = $coordinateursAD | Where-Object { $_.SamAccountName -eq $nomCompte }

        if (-not $coordinateurAD) {
            Write-Host "MANQUANT : $nomCompte"
        }
    }

    foreach ($coordinateurAD in $coordinateursAD) {

        $coordinateurCSV = $coordinateursCSV | Where-Object { "$($_.nom).$($_.prenom)" -eq $coordinateurAD.SamAccountName }

        if (-not $coordinateurCSV) {
            Write-Host "EN TROP : $($coordinateurAD.SamAccountName)"
        }
    }
}


#-----------------------------------------------------------------
# VERIFICATION DES COMPTES AVEC EXPIRATION

Write-Host ""
Write-Host "VERIFICATION DES COMPTES AVEC EXPIRATION"

$comptesExpirationCSV = $enseignants | Where-Object { $_.DateExpirCompte -ne "" }

$nombreCSV = $comptesExpirationCSV.Count

$comptesExpirationAD = @()

foreach ($departement in $departements) {

    $utilisateursAD = Get-ADUser -Filter * -SearchBase "OU=$departement,DC=test,DC=local" -Properties AccountExpirationDate

    foreach ($utilisateurAD in $utilisateursAD) {

        if ($utilisateurAD.AccountExpirationDate -ne $null) {
            $comptesExpirationAD += $utilisateurAD
        }
    }
}

$nombreAD = $comptesExpirationAD.Count

if ($nombreCSV -eq $nombreAD) {

    Write-Host "Comptes avec expiration : OK ($nombreAD/$nombreCSV)"
}
else {

    Write-Host "Comptes avec expiration : ECART (CSV=$nombreCSV AD=$nombreAD)"

    foreach ($enseignant in $comptesExpirationCSV) {

        $nomCompte = "$($enseignant.nom).$($enseignant.prenom)"

        $utilisateurAD = $comptesExpirationAD | Where-Object { $_.SamAccountName -eq $nomCompte }

        if (-not $utilisateurAD) {
            Write-Host "MANQUANT : $nomCompte"
        }
    }

    foreach ($utilisateurAD in $comptesExpirationAD) {

        $enseignantCSV = $comptesExpirationCSV | Where-Object { "$($_.nom).$($_.prenom)" -eq $utilisateurAD.SamAccountName }

        if (-not $enseignantCSV) {
            Write-Host "EN TROP : $($utilisateurAD.SamAccountName)"
        }
    }
}