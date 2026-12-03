# Objectif : Generer un rapport des coordinateurs a partir de Active Directory
# Nom : Samy Merrouchi
# Date : 23/09/2026
# Prérequis : Windows Server 2022, domaine test.local, module ActiveDirectory et droits administrateur
# Variables à changer : chemin du rapport
# Procédure d'annulation : Supprimer le fichier rapport genere.

#-----------------------------------------------------------------
# CREER LE FICHIER RAPPORT

$dateDuJour = Get-Date -Format "yyyyMMdd"

$cheminRapport = "C:\temp\rapport1$dateDuJour.txt"

"Date de generation : $(Get-Date -Format 'yyyy-MM-dd')" | Out-File $cheminRapport


#-----------------------------------------------------------------
# RECUPERER LES COORDINATEURS

$membres = Get-ADGroupMember -Identity "coordinateurs"

$coordinateurs = @()

foreach ($membre in $membres) {

    $coordinateur = Get-ADUser -Identity $membre.SamAccountName -Properties EmployeeNumber, Department

    $coordinateurs += $coordinateur
}


#-----------------------------------------------------------------
# ECRIRE LES COORDINATEURS DANS LE RAPPORT

$coordinateurs | Sort-Object Department | Select-Object @{Name="Nom";Expression={$_.Surname}}, @{Name="Prenom";Expression={$_.GivenName}}, @{Name="NumeroEmploye";Expression={$_.EmployeeNumber}}, @{Name="Departement";Expression={$_.Department}} | Format-Table -AutoSize | Out-File $cheminRapport -Append