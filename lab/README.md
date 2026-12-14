# Construction du lab

## Hôte
- Oracle Linux 9, 64 Go RAM, 1 To disque
- VirtualBox 7, Vagrant, Git

## Invités
- Les VM 19c tournent sous Oracle Linux 8 : la 19.3 de base s'y installe sans Release Update
  (sur OL9, la 19c exige la RU 19.19 ou plus, disponible uniquement avec un support My Oracle Support).
- Recettes Vagrant de départ : oracle-base (Tim Hall) et oracle/vagrant-projects.

## Binaires (non versionnés)
Téléchargés depuis oracle.com avec un compte Oracle, rangés hors du dépôt :
- `LINUX.X64_193000_db_home.zip`
- `LINUX.X64_193000_grid_home.zip`
- RPM Oracle AI Database 26ai Free

## Budget mémoire
| Configuration | VM | RAM |
|---|---|---|
| Instance unique | 1 | 8 Go |
| Data Guard | 2 | 2 × 10 Go |
| RAC | 2 | 2 × 12 Go |

Ne pas lancer Data Guard et RAC en même temps.

## Journal de construction
Voir [docs/](docs/) : une page par construction, avec les commandes passées et les problèmes rencontrés.
