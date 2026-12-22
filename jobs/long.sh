#!/bin/bash
#SBATCH --job-name=long
#SBATCH --nodes=1
#SBATCH --time=00:10:00
#SBATCH --requeue
#SBATCH --open-mode=append
#SBATCH --output=/shared/results/long_%j.out

echo "start $(date +%T) on $(hostname), restart count ${SLURM_RESTART_COUNT:-0}"
for i in $(seq 1 120); do
    echo "tick $i on $(hostname)"
    sleep 2
done
echo "finished $(date +%T)"
