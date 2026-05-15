#!/bin/bash
# terraform/scripts/split-manifests.sh

cd terraform/manifests/argocd

# Instala yq se não tiver
if ! command -v yq &> /dev/null; then
    echo "Instalando yq..."
    sudo snap install yq 2>/dev/null || brew install yq 2>/dev/null
fi

# Divide cada arquivo que contém 'items'
for file in *.yaml; do
    if grep -q "^items:" "$file" 2>/dev/null; then
        echo "Dividindo $file..."
        base=$(basename "$file" .yaml)
        
        # Extrai cada item para um arquivo individual
        yq eval '.items[]' "$file" > "/tmp/${base}_all.yaml"
        
        # Divide documentos múltiplos
        csplit -sz -f "${base}_" -b "%02d.yaml" "/tmp/${base}_all.yaml" '/^---$/' '{*}'
        
        # Limpa arquivos vazios
        rm -f "${base}_00.yaml" 2>/dev/null
        
        # Move para split/
        mkdir -p split
        mv ${base}_*.yaml split/
        
        echo "  ✓ Dividido em $(ls split/${base}_*.yaml | wc -l) arquivos"
    fi
done

echo "✅ Manifests preparados em terraform/manifests/argocd/split/"
