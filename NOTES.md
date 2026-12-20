# Troubleshooting Log

## Docker engine not reachable
- Error: failed to connect to npipe:////./pipe/docker_engine
- Cause: ran the command in PowerShell and Docker Desktop wasn't running
- Fix: started Docker Desktop, ran commands in the Ubuntu (WSL) terminal

## Permission denied on docker.sock
- Error: permission denied ... unix:///var/run/docker.sock
- Cause: my Linux user wasn't in the docker group
- Fix: sudo usermod -aG docker $USER, then wsl --shutdown and reopen Ubuntu
## sudo timed out while installing Terraform
- Error: sudo: timed out
- Cause: the sudo password prompt was hidden in wget's download output, so I never typed my password
- Fix: ran 'sudo -v' first to enter my password, then ran the command again.

## gpg asked "Overwrite?" then "Enter new filename"
- Error: File '/usr/share/keyrings/hashicorp-archive-keyring.gpg' exists. Overwrite? (y/N)
- Cause: the timed-out attempt had left a partial key file behind, and the prompt was hidden in wget's output again
- Fix: Ctrl+C, deleted the old file, ran the command again with `gpg --yes` (no prompt) and `wget -q` (no progress output)

## Decision: HashiCorp repository on Ubuntu 26.04
- HashiCorp's apt repository may not support version 26.04 yet, so I pointed it at "noble" (24.04)
- This works because Terraform is a single self-contained program
- Installed Terraform v1.17.3

## Phase 1: One container by hand
- A container shares the host kernel (slurmd -C showed host uptime, all 20 CPUs, all memory)
- Containers have no CPU/memory limits unless setm so nodes will need limits
- Each MUNGE install generates its own random key, so all nodes must share one key

## Phase 3:manual 3-node Slurm cluster running(Ubuntu 26.04, cgroups disabled)

- slurmd failed: "cannot connect to dbus" / "Unable to initialize cgroup plugin".
- slurmd tries to set up cgroups through systemd, which containers don't have. WSL uses cgroup v2, and Slurm 23.11 
  (Ubuntu 24.04) can't turn cgroups off. 
- Fix: switched the image to Ubuntu 26.04 (Slurm 25.11) and added cgroup.conf with CgroupPlugin=disabled.

## sinfo showed idle even with a broken spool folder; only running a real job proves a node works
