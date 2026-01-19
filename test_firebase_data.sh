#!/bin/bash
# Script pour tester l'app en remplissant Firebase avec des données de test

echo "🧪 Remplissage Firebase avec des données de test..."

# Base URL
BASE_URL="https://airsense-1fad5-default-rtdb.europe-west1.firebasedatabase.app"

# Mettre à jour les données actuelles
echo "📊 Mise à jour des données actuelles..."
curl -X PUT "${BASE_URL}/current.json" \
  -d '{
    "heart_rate": 72.5,
    "no2": 45.3,
    "timestamp": '$(date +%s)'000
  }' \
  -H "Content-Type: application/json"

echo ""
echo "📈 Ajout de données historiques (derniers 7 jours)..."

# Générer des données historiques (exemple avec 7 jours)
for i in {0..6}; do
  timestamp=$(($(date +%s)000 - i*24*60*60*1000))
  heart_rate=$((60 + RANDOM % 40))
  no2=$((30 + RANDOM % 40))
  
  curl -X POST "${BASE_URL}/history.json" \
    -d "{
      \"heart_rate\": $heart_rate,
      \"no2\": $no2,
      \"timestamp\": $timestamp
    }" \
    -H "Content-Type: application/json" \
    -s > /dev/null
  
  echo "✓ Jour $((i+1)): HR=$heart_rate bpm, NO₂=$no2 µg/m³"
done

echo ""
echo "✅ Données de test ajoutées avec succès!"
echo ""
echo "🔍 Vérification des données..."
curl -X GET "${BASE_URL}/current.json" | grep -o '{.*}' | head -c 100
echo "..."
