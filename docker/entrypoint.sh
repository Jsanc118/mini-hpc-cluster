#!/bin/bash
# Startup script for every node. The ROLE variable decides what this container becomes.
set -euo pipefail

ROLE="${ROLE:?ROLE must be set to controller or compute}"

log() {
	echo "[$(hostname)] $*"
}

# 1. Start MUNGE 

mkdir -p /run/munge/ /var/log/slurm
chown munge:munge /run/munge
chmod 755 /run/munge
runuser -u munge -- munged
log "munged start"

#2. Start the slurm daemon for this role
if [ "$ROLE" = "controller" ]; then
	mkdir -p /var/spool/slurmctld /shared/results
	chown slurm:slurm /var/spool/slurmctld /var/log/slurm
	chown -R hpcuser:hpcuser /shared
	log "starting slurmctld"
	exec slurmctld -D

elif [ "$ROLE" = "compute" ]; then
	mkdir -p /var/spool/slurmd
	log "waiting for controller"
	for i in $(seq 1 30); do
		if scontrol ping 2>/dev/null | grep -q UP; then
			log "controller is up"
			break
		fi
		sleep 2
	done
	log "starting slurmd"
	exec slurmd -D
else
	log "unknown role: $ROLE"
	exit 1
fi

