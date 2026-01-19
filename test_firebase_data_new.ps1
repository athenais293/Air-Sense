#!/usr/bin/env powershell
# Script pour tester l'app en remplissant Firebase avec des données de test
# Structure adaptée à: /capteurs/hr/latest, /capteurs/hr/history, etc.

Write-Host "🧪 Remplissage Firebase avec des données de test (nouvelle structure)..." -ForegroundColor Cyan

$BASE_URL = "https://airsense-1fad5-default-rtdb.europe-west1.firebasedatabase.app"

# Mettre à jour les données actuelles (latest)
Write-Host "📊 Mise à jour des données actuelles..." -ForegroundColor Green

$timestamp = [System.DateTime]::UtcNow.ToFileTimeUtc() / 10000
$hr_data = @{
    value = 72.5
    timestamp = [long]$timestamp
} | ConvertTo-Json

$no2_data = @{
    value = 45.3
    timestamp = [long]$timestamp
} | ConvertTo-Json

Invoke-WebRequest -Uri "$BASE_URL/capteurs/hr/latest.json" -Method PUT -Body $hr_data -ContentType "application/json" -ErrorAction SilentlyContinue | Out-Null
Invoke-WebRequest -Uri "$BASE_URL/capteurs/no2/latest.json" -Method PUT -Body $no2_data -ContentType "application/json" -ErrorAction SilentlyContinue | Out-Null

Write-Host ""
Write-Host "📈 Ajout de données historiques (derniers 7 jours)..." -ForegroundColor Green

# Générer des données historiques (exemple avec 7 jours)
for ($i = 0; $i -lt 7; $i++) {
    $current_time = [System.DateTime]::UtcNow
    $past_time = $current_time.AddDays(-$i)
    $timestamp = [long]($past_time.ToFileTimeUtc() / 10000)
    
    $heart_rate = 60 + (Get-Random -Minimum 0 -Maximum 40)
    $no2 = 30 + (Get-Random -Minimum 0 -Maximum 40)
    
    # Ajouter à l'historique HR
    $hr_history = @{
        value = $heart_rate
        timestamp = $timestamp
    } | ConvertTo-Json
    
    Invoke-WebRequest -Uri "$BASE_URL/capteurs/hr/history.json" -Method POST -Body $hr_history -ContentType "application/json" -ErrorAction SilentlyContinue | Out-Null
    
    # Ajouter à l'historique NO2
    $no2_history = @{
        value = $no2
        timestamp = $timestamp
    } | ConvertTo-Json
    
    Invoke-WebRequest -Uri "$BASE_URL/capteurs/no2/history.json" -Method POST -Body $no2_history -ContentType "application/json" -ErrorAction SilentlyContinue | Out-Null
    
    Write-Host "✓ Jour $($i+1): HR=$heart_rate bpm, NO₂=$no2 µg/m³" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "✅ Données de test ajoutées avec succès!" -ForegroundColor Green
Write-Host ""
Write-Host "🔍 Vérification des données..." -ForegroundColor Cyan

try {
    $hr_latest = Invoke-WebRequest -Uri "$BASE_URL/capteurs/hr/latest.json" -Method GET -ErrorAction SilentlyContinue
    Write-Host "HR latest: $($hr_latest.Content.Substring(0, [Math]::Min(100, $hr_latest.Content.Length)))"
    
    $no2_latest = Invoke-WebRequest -Uri "$BASE_URL/capteurs/no2/latest.json" -Method GET -ErrorAction SilentlyContinue
    Write-Host "NO2 latest: $($no2_latest.Content.Substring(0, [Math]::Min(100, $no2_latest.Content.Length)))"
} catch {
    Write-Host "Erreur lors de la vérification" -ForegroundColor Red
}
