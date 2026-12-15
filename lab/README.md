# Construction du lab

## Hôte
- Oracle Linux 9, 64 Go RAM, 1 To disque
- KVM / libvirt (qemu-kvm, virt-install, virsh, virt-manager), Git

Pourquoi KVM : c'est l'hyperviseur natif d'Oracle Linux, la base d'Oracle Linux Virtualization Manager,
d'OCI et de la virtualisation Exadata. Les compétences acquises ici (virsh, réseaux libvirt, disques partagés)
servent directement en infrastructure.

## Invités
- Les VM 19c tournent sous Oracle Linux 8 : la 19.3 de base s'y installe sans Release Update
  (sur OL9, la 19c exige la RU 19.19 ou plus, disponible uniquement avec un support My Oracle Support).
- Installation automatisée par `virt-install` + kickstart : voir [kvm/](kvm/).

## Binaires (non versionnés)
Téléchargés depuis oracle.com avec un compte Oracle, rangés hors du dépôt (ISO dans `/home/libvirt/iso`, zips dans `~/lab/software`) :
- ISO Oracle Linux 8.10 (`OracleLinux-R8-U10-x86_64-dvd.iso`, sur yum.oracle.com)
- `LINUX.X64_193000_db_home.zip`
- `LINUX.X64_193000_grid_home.zip` (pour Oracle Restart et le RAC)
- RPM Oracle AI Database 26ai Free (préparation 1Z0-182)

## Plan d'adressage (réseau libvirt `default`, 192.168.122.0/24)
| VM | Rôle | IP | RAM |
|---|---|---|---|
| db19 | Instance unique 19c, RMAN | 192.168.122.10 | 8 Go |
| dg1 / dg2 | Data Guard primaire / standby | .21 / .22 | 2 × 10 Go |
| rac1 / rac2 | RAC 2 nœuds (+ réseau privé isolé) | .31 / .32 | 2 × 12 Go |

Ne pas lancer Data Guard et RAC en même temps.

## Journal de construction
Voir [docs/](docs/) : une page par construction, avec les commandes passées et les problèmes rencontrés.
