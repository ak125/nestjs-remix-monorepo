# Paramètres communs de la recette (sourcé par les autres scripts). Aucun chemin de travail figé :
# MG_DIR = répertoire de travail dédié (créé par rejouer.sh), MG_REPO = dépôt lu en lecture seule
# (objets git des commits BASE et LOT), MG_NODE_MODULES = dépendances déjà installées (jamais
# d'installation ici).
M=${MG_DIR:?MG_DIR requis : répertoire de travail dédié}
REPO=${MG_REPO:-/opt/automecanik/app/.claude/worktrees/merge-governance-20261207}
NM=${MG_NODE_MODULES:-/opt/automecanik/app/node_modules}
# Base des patches : 02daca6a8 (workflows, tests ; journal, skills et carte identiques à main e74cf8f24).
BASE=02daca6a8db135215df3296c281ec0f8772da96f
# Commit du dossier (rapport cité par la carte) : arbre complet de la preuve de gouvernance.
LOT=e395626b911bc687187f6010b39bab4fb296e671
W=.github/workflows
