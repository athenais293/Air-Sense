# Script PowerShell pour tester Firebase avec des données
# Usage: .\test_firebase_data.ps1

Write-Host "🧪 Remplissage Firebase avec des données de test..." -ForegroundColor Green
Write-Host ""

$BASE_URL = "https://airsense-1fad5-default-rtdb.europe-west1.firebasedatabase.app"

# Mettre à jour les données actuelles
Write-Host "📊 Mise à jour des données actuelles..." -ForegroundColor Cyan
$timestamp = [int64]([datetime]::UtcNow.Subtract([datetime]"1970-01-01")).TotalMilliseconds

$currentData = @{
    heart_rate = 72.5
    no2 = 45.3
    timestamp = $timestamp
} | ConvertTo-Json

Invoke-WebRequest -Uri "$BASE_URL/current.json" `
    -Method PUT `
    -Body $currentData `
    -ContentType "application/json" `
    -ErrorAction SilentlyContinue | Out-Null

Write-Host "✓ Données actuelles mises à jour" -ForegroundColor Green

Write-Host ""
Write-Host "📈 Ajout de données historiques (derniers 7 jours)..." -ForegroundColor Cyan

# Générer des données historiques
for ($i = 0; $i -lt 7; $i++) {
    $daysAgo = [timespan]::FromDays($i)
    $pastDate = [datetime]::UtcNow.Subtract($daysAgo)
    $timestamp = [int64]($pastDate.Subtract([datetime]"1970-01-01")).TotalMilliseconds
    
    $heartRate = Get-Random -Minimum 60 -Maximum 100
    $no2 = Get-Random -Minimum 30 -Maximum 70
    
    $historyData = @{
        heart_rate = $heartRate
        no2 = $no2
        timestamp = $timestamp
    } | ConvertTo-Json
    
    Invoke-WebRequest -Uri "$BASE_URL/history.json" `
        -Method POST `
        -Body $historyData `
        -ContentType "application/json" `
        -ErrorAction SilentlyContinue | Out-Null
    
    Write-Host "✓ Jour $($i+1): HR=$heartRate bpm, NO₂=$no2 µg/m³" -ForegroundColor Green
    Start-Sleep -Milliseconds 200
}

Write-Host ""
Write-Host "✅ Données de test ajoutées avec succès!" -ForegroundColor Green
Write-Host ""
Write-Host "🔍 Vérification des données actuelles..." -ForegroundColor Cyan

try {
    $response = Invoke-WebRequest -Uri "$BASE_URL/current.json" -Method GET -ErrorAction Stop
    $data = $response.Content | ConvertFrom-Json
    Write-Host "Rythme cardiaque: $($data.heart_rate) bpm"
    Write-Host "NO₂: $($data.no2) µg/m³"
    Write-Host "Timestamp: $($data.timestamp)"
}
catch {
    Write-Host "⚠️  Impossible de vérifier les données (vérifiez votre URL Firebase)" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "🚀 L'app devrait maintenant afficher les données!" -ForegroundColor Green
