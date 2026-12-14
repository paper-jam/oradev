# Lab d'administration Oracle Database

Lab personnel d'administration Oracle construit sur poste Linux (Oracle Linux 9, 64 Go RAM, VirtualBox + Vagrant).
Objectif : démontrer de façon reproductible les compétences attendues d'un DBA Oracle de production :
sauvegarde et restauration RMAN, Data Guard, RAC/ASM, patching, et gestion de crise PRA.

Auteur : Francis JAM, expert Oracle PL/SQL et DBA applicatif depuis plus de 20 ans.

## Architecture du lab

| Environnement | Version | Machines | Usage |
|---|---|---|---|
| Instance unique | 19c (CDB/PDB) sur OL8 | 1 VM | RMAN, administration courante |
| Data Guard | 19c, physical standby + broker | 2 VM | switchover, failover, réinstanciation |
| RAC | 19c Grid Infrastructure + ASM, 2 nœuds | 2 VM + stockage partagé | services, failover, patching rolling |
| 26ai Free | Oracle AI Database 26ai Free | 1 VM | préparation 1Z0-182 |

Détail : [lab/README.md](lab/README.md)

## Scénarios réalisés

Chaque scénario suit le [modèle de runbook](templates/runbook.md) : contexte, prérequis, procédure, vérification, retour arrière, durée mesurée.

| # | Domaine | Scénario | Statut |
|---|---|---|---|
| 1 | RMAN | Sauvegarde complète et incrémentale niveau 0/1 | à faire |
| 2 | RMAN | Perte d'un datafile : restauration et recovery | à faire |
| 3 | RMAN | Perte de tous les controlfiles | à faire |
| 4 | RMAN | Restauration à un instant donné (PITR) d'une PDB | à faire |
| 5 | RMAN | Clonage par DUPLICATE FROM ACTIVE DATABASE | à faire |
| 6 | Data Guard | Création d'une standby physique et configuration du broker | à faire |
| 7 | Data Guard | Switchover planifié | à faire |
| 8 | Data Guard | Failover puis réinstanciation par flashback | à faire |
| 9 | RAC | Installation Grid Infrastructure + ASM sur 2 nœuds | à faire |
| 10 | RAC | Services, TAF et perte d'un nœud | à faire |
| 11 | Patching | Application d'un Release Update (OPatch / datapatch) | à faire |
| 12 | PRA | Exercice de crise chronométré : perte du site primaire | à faire |

## Exercice PRA

[05-pra/](05-pra/README.md) : déroulé complet d'un incident simulé, avec chronologie, décisions, RTO/RPO mesurés et retour d'expérience.

## Certification

- 1Z0-182 Oracle AI Database Administration Associate : en préparation ([notes](certification/1Z0-182/README.md))

## Arborescence

```
lab/            construction du lab (Vagrant, ressources, réseau)
01-rman/        sauvegarde et restauration
02-dataguard/   standby physique, broker, bascules
03-rac/         Grid Infrastructure, ASM, RAC
04-patching/    Release Updates, OPatch, datapatch
05-pra/         exercices de crise et rapports
06-monitoring/  scripts de supervision (espace, sessions, alert log)
certification/  notes de préparation aux examens
templates/      modèles de runbook et de rapport
scripts/        scripts Bash et SQL réutilisables
```
