#!/usr/bin/env bash
# Installe Oracle Database 19.3 EE (logiciel seul) puis crée la CDB cdb1 / PDB pdb1.
# À lancer dans la VM, en tant qu'oracle, après la préparation décrite dans docs/01-installation-lab.md.
# Le mot de passe des comptes SYS/SYSTEM/PDBADMIN est lu dans ORA_PWD (jamais écrit dans le dépôt).
set -euo pipefail

: "${ORA_PWD:?exporter ORA_PWD avant de lancer le script}"
ZIP=${DB_ZIP:-/u01/software/LINUX.X64_193000_db_home.zip}

export ORACLE_BASE=/u01/app/oracle
export ORACLE_HOME=$ORACLE_BASE/product/19.0.0/dbhome_1
export ORACLE_SID=cdb1
export CV_ASSUME_DISTID=OEL7.8   # la 19.3 ne reconnaît pas OL8 sans cette variable

# 1. Logiciel
if [[ ! -x $ORACLE_HOME/bin/sqlplus ]]; then
  mkdir -p "$ORACLE_HOME"
  unzip -oq "$ZIP" -d "$ORACLE_HOME"
  cd "$ORACLE_HOME"
  ./runInstaller -ignorePrereq -waitforcompletion -silent \
    oracle.install.option=INSTALL_DB_SWONLY \
    ORACLE_HOSTNAME="$(hostname -f)" \
    UNIX_GROUP_NAME=oinstall \
    INVENTORY_LOCATION=/u01/app/oraInventory \
    ORACLE_HOME="$ORACLE_HOME" \
    ORACLE_BASE="$ORACLE_BASE" \
    oracle.install.db.InstallEdition=EE \
    oracle.install.db.OSDBA_GROUP=dba \
    oracle.install.db.OSOPER_GROUP=oper \
    oracle.install.db.OSBACKUPDBA_GROUP=backupdba \
    oracle.install.db.OSDGDBA_GROUP=dgdba \
    oracle.install.db.OSKMDBA_GROUP=kmdba \
    oracle.install.db.OSRACDBA_GROUP=racdba \
    SECURITY_UPDATES_VIA_MYORACLESUPPORT=false \
    DECLINE_SECURITY_UPDATES=true || [[ $? -eq 6 ]]   # 6 = avertissements ignorés
  echo ">>> Lancer maintenant en root :"
  echo "    /u01/app/oraInventory/orainstRoot.sh && $ORACLE_HOME/root.sh"
  echo ">>> puis relancer ce script pour créer la base."
  exit 0
fi

# 2. Listener
"$ORACLE_HOME/bin/lsnrctl" status >/dev/null 2>&1 || "$ORACLE_HOME/bin/lsnrctl" start

# 3. Base
if ! grep -q "^cdb1:" /etc/oratab 2>/dev/null; then
  mkdir -p /u02/oradata /u02/fra
  "$ORACLE_HOME/bin/dbca" -silent -createDatabase \
    -templateName General_Purpose.dbc \
    -gdbname cdb1 -sid cdb1 -responseFile NO_VALUE \
    -characterSet AL32UTF8 \
    -sysPassword "$ORA_PWD" -systemPassword "$ORA_PWD" \
    -createAsContainerDatabase true -numberOfPDBs 1 \
    -pdbName pdb1 -pdbAdminPassword "$ORA_PWD" \
    -databaseType MULTIPURPOSE \
    -memoryMgmtType auto_sga -totalMemory 4096 \
    -storageType FS -datafileDestination /u02/oradata \
    -recoveryAreaDestination /u02/fra -recoveryAreaSize 30720 \
    -redoLogFileSize 200 \
    -emConfiguration NONE \
    -ignorePreReqs
fi

echo "Base cdb1 prête. Pour le démarrage automatique, passer la ligne cdb1 de /etc/oratab à :Y (en root)."
