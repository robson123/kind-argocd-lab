#!/bin/bash
# prepare-manifests.sh

cd manifests/argocd

# Divide clusterrolebindings.yaml em arquivos individuais
python3 << EOF
import yaml
import os

with open('clusterrolebindings.yaml', 'r') as f:
    data = yaml.safe_load(f)
    
for item in data.get('items', []):
    name = item['metadata']['name']
    with open(f'clusterrolebinding-{name}.yaml', 'w') as out:
        yaml.dump(item, out)
EOF

# Repita para outros recursos com items
for file in clusterroles.yaml roles.yaml rolebindings.yaml; do
    if [ -f "$file" ]; then
        python3 << EOF
import yaml
with open('$file', 'r') as f:
    data = yaml.safe_load(f)
for item in data.get('items', []):
    name = item['metadata']['name']
    with open(f'${file%.yaml}-{name}.yaml', 'w') as out:
        yaml.dump(item, out)
EOF
    fi
done
