#!/usr/bin/env bash
# Crée une VM Oracle Linux 8 du lab avec virt-install et le kickstart ol8-db.ks.tmpl.
# Usage : ./create-vm.sh <nom> <dernier octet IP> [RAM Mo] [vCPU] [disque Go]
#   ex. : ./create-vm.sh db19 10 8192 4 120
set -euo pipefail

NAME=${1:?nom de la VM}
OCTET=${2:?dernier octet de l IP (192.168.122.X)}
RAM=${3:-8192}
VCPU=${4:-4}
DISK=${5:-120}
ISO=${OL8_ISO:-/home/libvirt/iso/OracleLinux-R8-U10-x86_64-dvd.iso}
PUBKEY=${SSH_PUBKEY:-$HOME/.ssh/id_ed25519.pub}
IP=192.168.122.${OCTET}
MAC=$(printf '52:54:00:0a:00:%02x' "$OCTET")
HERE=$(cd "$(dirname "$0")" && pwd)

export LIBVIRT_DEFAULT_URI=qemu:///system

[[ -f $ISO ]]    || { echo "ISO introuvable : $ISO" >&2; exit 1; }
[[ -f $PUBKEY ]] || { echo "Clé publique introuvable : $PUBKEY (ssh-keygen -t ed25519)" >&2; exit 1; }

# Réservation DHCP + nom DNS dans le réseau default (ignorées si déjà présentes)
virsh net-update default add ip-dhcp-host \
  "<host mac='${MAC}' name='${NAME}' ip='${IP}'/>" --live --config 2>/dev/null || true
virsh net-update default add dns-host \
  "<host ip='${IP}'><hostname>${NAME}</hostname><hostname>${NAME}.lab</hostname></host>" --live --config 2>/dev/null || true

# Kickstart personnalisé (fichier temporaire, jamais versionné)
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
KS=$WORK/ol8-db.ks
sed -e "s|@HOSTNAME@|${NAME}|" -e "s|@SSH_PUBKEY@|$(cat "$PUBKEY")|" "$HERE/ol8-db.ks.tmpl" > "$KS"

virt-install \
  --name "$NAME" \
  --memory "$RAM" --vcpus "$VCPU" --cpu host-passthrough \
  --os-variant "${OS_VARIANT:-ol8.0}" \
  --disk "pool=default,size=${DISK},format=qcow2,bus=virtio,cache=none" \
  --network "network=default,model=virtio,mac=${MAC}" \
  --location "$ISO" \
  --initrd-inject "$KS" \
  --extra-args "inst.ks=file:/ol8-db.ks console=ttyS0,115200n8" \
  --graphics none --noautoconsole --wait -1

echo "VM ${NAME} installée : ssh root@${IP}"
