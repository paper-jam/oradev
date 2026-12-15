# Installation du lab : hôte OL9 sous KVM et première base 19c

Objectif : une base Oracle 19c (CDB `cdb1`, PDB `pdb1`) dans une VM Oracle Linux 8 `db19`,
créée sous KVM avec `virt-install` et un kickstart, puis installée en mode silencieux.
Durée estimée : 2 à 3 heures, dont une bonne partie en téléchargements.

## 1. Préparer l'hôte (Oracle Linux 9)

### Vérifier la virtualisation matérielle
```bash
grep -cE 'vmx|svm' /proc/cpuinfo   # doit être > 0, sinon activer VT-x / AMD-V dans le BIOS
```

### Installer KVM et libvirt
```bash
sudo dnf install -y qemu-kvm libvirt virt-install virt-manager libguestfs-tools git
sudo systemctl enable --now libvirtd
sudo usermod -aG libvirt $USER      # puis se déconnecter / reconnecter
echo 'export LIBVIRT_DEFAULT_URI=qemu:///system' >> ~/.bashrc
source ~/.bashrc
virt-host-validate qemu             # tous les tests doivent être PASS (WARN acceptables)
```
Sur OL9, libvirt peut être découpé en démons modulaires (`virtqemud`…). Si `virsh list` ne répond pas,
lancer `sudo systemctl enable --now virtqemud.socket virtnetworkd.socket virtstoraged.socket`.

### Réseau et stockage par défaut
```bash
virsh net-list --all                # le réseau "default" (192.168.122.0/24, NAT) doit exister
virsh net-start default 2>/dev/null; virsh net-autostart default
```
Le pool de stockage va sur `/home` (815 Go) et non sur `/var` (partition `/` de 70 Go, trop petite),
en dehors du dossier personnel, où QEMU n'a pas accès. Le contexte SELinux `virt_image_t` est obligatoire.
```bash
sudo mkdir -p /home/libvirt/images /home/libvirt/iso
sudo dnf install -y policycoreutils-python-utils
sudo semanage fcontext -a -t virt_image_t "/home/libvirt(/.*)?"
sudo restorecon -Rv /home/libvirt

virsh pool-list --all               # si un pool "default" existe déjà sur /var : le supprimer
virsh pool-destroy default; virsh pool-undefine default
virsh pool-define-as default dir --target /home/libvirt/images
virsh pool-build default; virsh pool-start default; virsh pool-autostart default
virsh pool-info default
```

### Clé SSH (accès root aux VM sans mot de passe)
```bash
[ -f ~/.ssh/id_ed25519 ] || ssh-keygen -t ed25519
```

## 2. Télécharger les binaires

- ISO Oracle Linux 8.10 : `OracleLinux-R8-U10-x86_64-dvd.iso` depuis yum.oracle.com (Oracle Linux ISOs).
- Avec le compte Oracle, page de téléchargement Oracle Database 19c (Linux x86-64) : `LINUX.X64_193000_db_home.zip` (environ 3 Go).

```bash
mkdir -p ~/lab/software
sudo mv ~/Téléchargements/OracleLinux-R8-U10-x86_64-dvd.iso /home/libvirt/iso/
sudo restorecon -v /home/libvirt/iso/*
mv ~/Téléchargements/LINUX.X64_193000_db_home.zip ~/lab/software/
```

## 3. Créer la VM

Le script [kvm/create-vm.sh](../kvm/create-vm.sh) réserve l'IP dans le réseau `default`, ajoute le nom DNS,
personnalise le kickstart [kvm/ol8-db.ks.tmpl](../kvm/ol8-db.ks.tmpl) avec votre clé publique et lance `virt-install`.

```bash
cd ~/oradev/lab/kvm
export OL8_ISO=/home/libvirt/iso/OracleLinux-R8-U10-x86_64-dvd.iso
./create-vm.sh db19 10 8192 4 120   # nom, IP 192.168.122.10, 8 Go RAM, 4 vCPU, 120 Go
```
L'installation dure 5 à 10 minutes. Pour la suivre : `virsh console db19` (sortie : `Ctrl+]`).
Le kickstart crée `/u01` (binaires, 25 Go) et `/u02` (données et FRA, le reste), ouvre le port 1521
et verrouille le mot de passe root (accès par clé SSH uniquement).

Si `virt-install` refuse `--os-variant ol8.0`, lister les variantes connues avec
`osinfo-query os | grep -i oracle` et relancer avec `OS_VARIANT=<variante> ./create-vm.sh ...`.

Ajouter le nom côté hôte pour se connecter par nom :
```bash
echo "192.168.122.10 db19 db19.lab" | sudo tee -a /etc/hosts
ssh root@db19
```

## 4. Préparer l'OS invité (en root dans la VM)

```bash
dnf install -y oracle-database-preinstall-19c   # utilisateur oracle, groupes, sysctl, limits
dnf update -y && reboot
```
Après le redémarrage :
```bash
mkdir -p /u01/app/oracle /u01/app/oraInventory /u01/software /u02/oradata /u02/fra
chown -R oracle:oinstall /u01 /u02
chmod -R 775 /u01 /u02
passwd oracle
```

Depuis l'hôte, copier le zip et le script d'installation :
```bash
scp ~/lab/software/LINUX.X64_193000_db_home.zip ~/oradev/lab/kvm/install-db19c.sh root@db19:/u01/software/
ssh root@db19 'chown oracle:oinstall /u01/software/*'
```

Variables d'environnement d'oracle (`/home/oracle/.bash_profile`) :
```bash
cat >> /home/oracle/.bash_profile <<'PROFILE'
export ORACLE_BASE=/u01/app/oracle
export ORACLE_HOME=$ORACLE_BASE/product/19.0.0/dbhome_1
export ORACLE_SID=cdb1
export PATH=$ORACLE_HOME/bin:$PATH
export CV_ASSUME_DISTID=OEL7.8
PROFILE
```

## 5. Installer le logiciel et créer la base

La 19.3 de base ne connaît pas OL8 : la variable `CV_ASSUME_DISTID=OEL7.8` contourne le contrôle de l'installeur.
Le script s'exécute en deux passes, avec les scripts root entre les deux.

```bash
su - oracle
read -rs ORA_PWD && export ORA_PWD   # mot de passe SYS/SYSTEM/PDBADMIN, saisi sans écho
/u01/software/install-db19c.sh       # passe 1 : logiciel (10 à 15 min)
exit
```
```bash
/u01/app/oraInventory/orainstRoot.sh
/u01/app/oracle/product/19.0.0/dbhome_1/root.sh
```
```bash
su - oracle
read -rs ORA_PWD && export ORA_PWD
/u01/software/install-db19c.sh       # passe 2 : listener + DBCA (20 à 30 min)
```

## 6. Se connecter et vérifier

```bash
sqlplus / as sysdba
```
```sql
select name, open_mode, log_mode, cdb from v$database;
show pdbs
select banner_full from v$version;
```
Résultat attendu : `CDB1`, `READ WRITE`, `PDB1` ouverte, version 19.3.

Pour que `pdb1` s'ouvre à chaque démarrage :
```sql
alter pluggable database pdb1 save state;
```

Pour RMAN, la base doit être en mode ARCHIVELOG (les archives iront dans la FRA `/u02/fra`) :
```sql
shutdown immediate
startup mount
alter database archivelog;
alter database open;
archive log list
```

## 7. Commandes virsh utiles

| Commande | Effet |
|---|---|
| `virsh list --all` | liste les VM et leur état |
| `virsh start db19` / `virsh shutdown db19` | démarre / arrête proprement la VM |
| `virsh console db19` | console série (sortie : `Ctrl+]`) |
| `virsh snapshot-create-as db19 avant-rman "base en ARCHIVELOG"` | prend un instantané |
| `virsh snapshot-list db19` | liste les instantanés |
| `virsh snapshot-revert db19 avant-rman` | revient à l'instantané |
| `virsh autostart db19` | démarre la VM avec l'hôte |
| `virsh undefine db19 --remove-all-storage --snapshots-metadata` | supprime la VM et son disque |

Prendre un instantané dès que la base est en ARCHIVELOG, base arrêtée (`shutdown immediate` puis `virsh shutdown db19`) :
c'est le point de départ de tous les scénarios RMAN.
Les instantanés internes fonctionnent sur disque qcow2 avec un firmware BIOS ; si `virsh` refuse à cause d'UEFI,
utiliser `--disk-only` (instantané externe).

## Journal

| Date | Étape | Durée | Problème rencontré / solution |
|---|---|---|---|
| | | | |
