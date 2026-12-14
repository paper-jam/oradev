# Installation du lab : hôte OL9 et première base 19c

Objectif : une base Oracle 19c (CDB `cdb1`, PDB `pdb1`) dans une VM Oracle Linux 8, construite automatiquement avec Vagrant.
Durée estimée : 2 à 3 heures, dont une bonne partie en téléchargements.

## 1. Préparer l'hôte (Oracle Linux 9)

### Paquets nécessaires à la compilation des modules VirtualBox
```bash
sudo dnf install -y gcc make perl bzip2 elfutils-libelf-devel \
     kernel-uek-devel-$(uname -r) git unzip
```
Si l'hôte tourne sur le noyau Red Hat compatible et non sur UEK, remplacer `kernel-uek-devel` par `kernel-devel`.
`uname -r` contient `uek` quand c'est un noyau UEK.

### VirtualBox
```bash
sudo dnf config-manager --add-repo https://download.virtualbox.org/virtualbox/rpm/el/virtualbox.repo
sudo rpm --import https://www.virtualbox.org/download/oracle_vbox_2016.asc
dnf search VirtualBox            # repérer la dernière version 7.x proposée
sudo dnf install -y VirtualBox-7.2   # adapter au numéro affiché
sudo /sbin/vboxconfig             # compile et charge les modules noyau
sudo usermod -aG vboxusers $USER  # puis se déconnecter / reconnecter
```

Si une VM refuse de démarrer avec `VERR_VMX_IN_VMX_ROOT_MODE`, c'est KVM qui occupe la virtualisation :
```bash
sudo modprobe -r kvm_intel kvm    # kvm_amd sur processeur AMD
```

### Vagrant
```bash
sudo dnf config-manager --add-repo https://rpm.releases.hashicorp.com/RHEL/hashicorp.repo
sudo dnf install -y vagrant
vagrant --version
```

### Vérification
```bash
VBoxManage --version
vagrant --version
```

## 2. Récupérer les recettes Vagrant

```bash
mkdir -p ~/lab && cd ~/lab
git clone https://github.com/oraclebase/vagrant.git
```
Les recettes utilisées dans ce lab :

| Besoin | Dossier |
|---|---|
| Instance unique 19c | `vagrant/database/ol8_19` |
| Data Guard 19c | `vagrant/dataguard/ol8_19` |
| RAC 19c | `vagrant/rac/ol8_19` |
| 26ai Free (préparation 1Z0-182) | `vagrant/database/ol8_26_free` ou `ol9_26_free` |

## 3. Télécharger les binaires Oracle

Avec le compte Oracle, depuis la page de téléchargement Oracle Database 19c (Linux x86-64) :
- `LINUX.X64_193000_db_home.zip` (environ 3 Go)
- plus tard pour le RAC : `LINUX.X64_193000_grid_home.zip`

Les déposer dans le dossier `software/` de la recette :
```bash
cp ~/Téléchargements/LINUX.X64_193000_db_home.zip ~/lab/vagrant/database/ol8_19/software/
```

## 4. Adapter la configuration

Sans contrat My Oracle Support, pas de Release Update : on installe la 19.3 de base, ce qui fonctionne sous OL8.
On désactive aussi APEX et ORDS, inutiles ici.

Dans `~/lab/vagrant/database/ol8_19/config/install.env` :
```bash
export PATCH_DB="false"
export INSTALL_APEX="false"
export INSTALL_ORDS="false"
```

Dans `config/vagrant.yml`, passer la mémoire de 4 à 8 Go (on a de la marge avec 64 Go) :
```yaml
mem_size: 8192
```

## 5. Construire la VM

```bash
cd ~/lab/vagrant/database/ol8_19
vagrant up          # 30 à 60 minutes la première fois (téléchargement de la box OL8)
```

## 6. Se connecter et vérifier

```bash
vagrant ssh
sudo su - oracle
sqlplus / as sysdba
```
```sql
select name, open_mode, log_mode, cdb from v$database;
show pdbs
select banner_full from v$version;
```
Résultat attendu : `CDB1`, `READ WRITE`, `PDB1` ouverte, version 19.3.

Pour RMAN, la base doit être en mode ARCHIVELOG. Si `log_mode` vaut `NOARCHIVELOG` :
```sql
shutdown immediate
startup mount
alter database archivelog;
alter database open;
alter pluggable database all open;
archive log list
```

## 7. Commandes Vagrant utiles

| Commande | Effet |
|---|---|
| `vagrant halt` | arrête la VM |
| `vagrant up` | redémarre la VM (sans réinstaller) |
| `vagrant snapshot save avant-rman` | prend un instantané, très utile avant un scénario destructif |
| `vagrant snapshot restore avant-rman` | revient à l'instantané |
| `vagrant destroy` | supprime la VM |

Prendre un instantané dès que la base est en ARCHIVELOG : c'est le point de départ de tous les scénarios RMAN.

## Journal

| Date | Étape | Durée | Problème rencontré / solution |
|---|---|---|---|
| | | | |
