#!/usr/bin/env bash
# Vérifie l'état d'une instance : ouverture, rôle Data Guard, mode archivelog.
# Usage : oraenv_check.sh <ORACLE_SID>
set -euo pipefail
export ORACLE_SID="${1:?ORACLE_SID attendu}"
export ORAENV_ASK=NO
. oraenv >/dev/null

sqlplus -s / as sysdba <<SQL
set heading off feedback off pages 0
select 'Instance   : ' || instance_name || ' (' || status || ')' from v\$instance;
select 'Base       : ' || name || ', ' || open_mode || ', ' || database_role || ', ' || log_mode from v\$database;
exit
SQL
