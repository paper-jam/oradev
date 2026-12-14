# Runbook : <titre du scénario>

| | |
|---|---|
| Domaine | RMAN / Data Guard / RAC / Patching |
| Version | 19.x |
| Environnement | <VM, rôle> |
| Date | AAAA-MM-JJ |
| Durée mesurée | hh:mm |

## 1. Contexte
Quel incident ou quel besoin ? Quel impact pour la production ?

## 2. Prérequis
- état attendu de la base (mode ARCHIVELOG, sauvegarde disponible, etc.)
- droits, espace disque, fenêtre d'intervention

## 3. Simulation de l'incident (si applicable)
```bash
# commande qui provoque l'incident
```

## 4. Diagnostic
Ce que l'on observe (alert log, erreurs ORA-, vues V$) et comment on conclut.

## 5. Procédure
```sql
-- étapes numérotées, commandes exactes
```

## 6. Vérification
Requêtes qui prouvent que le service est rétabli et que les données sont cohérentes.

## 7. Retour arrière
Que faire si la procédure échoue à l'étape N ?

## 8. Ce que j'ai appris
Pièges rencontrés, différences avec la documentation, améliorations possibles.
