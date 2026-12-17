#!/bin/bash
#SBATCH --job-name=hello
#SBATCH --nodes=2
#SBATCH --time=00:01:00
#SBATCH --output=/shared/results/hello_%j.out

echo "Job $SLURM_JOB_ID running on nodes: $SLURM_JOB_NODELIST"
srun hostname
