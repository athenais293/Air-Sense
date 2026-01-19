#!/bin/bash
# Script pour tester l'app en remplissant Firebase avec des données de test
# Structure adaptée à: /capteurs/hr/latest, /capteurs/hr/history, etc.

echo "🧪 Remplissage Firebase avec des données de test (nouvelle structure)..."

# Base URL
BASE_URL="https://airsense-1fad5-default-rtdb.europe-west1.firebasedatabase.app"

# Mettre à jour les données actuelles (latest)
echo "📊 Mise à jour des données actuelles..."
curl -X PUT "${BASE_URL}/capteurs/hr/latest.json" \
  -d '{
    "value": 72.5,
    "timestamp": '$(date +%s)'000
  }' \
  -H "Content-Type: application/json"

curl -X PUT "${BASE_URL}/capteurs/no2/latest.json" \
  -d '{
    "value": 45.3,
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
  
  # Ajouter à l'historique HR
  curl -X POST "${BASE_URL}/capteurs/hr/history.json" \
    -d "{
      \"value\": $heart_rate,
      \"timestamp\": $timestamp
    }" \
    -H "Content-Type: application/json" \
    -s > /dev/null
  
  # Ajouter à l'historique NO2
  curl -X POST "${BASE_URL}/capteurs/no2/history.json" \
    -d "{
      \"value\": $no2,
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
echo "HR latest:"
curl -X GET "${BASE_URL}/capteurs/hr/latest.json" | head -c 100
echo ""
echo "NO2 latest:"
curl -X GET "${BASE_URL}/capteurs/no2/latest.json" | head -c 100
echo ""
