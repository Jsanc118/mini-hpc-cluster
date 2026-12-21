#which plugin("provider") Terraform needs: the one that talks to Docker

terraform {
	required_providers {
		docker = {
			source = "kreuzwerker/docker"
			version = "~> 3.0"
			}
		}
	}
#Connect to the Docker running on this machine
provider "docker" {}

#The cluster's private network
resource "docker_network" "hpc" {
	name = "minihpc-net"
}

#The shared drive every node will mount at /shared
resource "docker_volume" "shared" {
	name = "minihpc-shared"
}

#The brain's memory (job queue, job counter).
#Kept on a volume so it survives the controller container being replaced.

resource "docker_volume" "controller_state" {
	name = "minihpc-ctld-state"
}

#Full paths to project folders, worked out from where this file lives
locals {
	slurm_dir = abspath("${path.module}/../slurm")
	jobs_dir = abspath("${path.module}/../jobs")
}

# The brain
resource "docker_container" "controller" {
	name     = "slurmctld"
	hostname = "slurmctld"
	image    = "minihpc-node:latest"
	env      = ["ROLE=controller"]
	
	networks_advanced {
		name = docker_network.hpc.name
	}
	
	volumes {
		volume_name = docker_volume.shared.name
		container_path = "/shared"
	}

	volumes {
		volume_name = docker_volume.controller_state.name
		container_path = "/var/spool/slurmctld"
	}
	volumes {
		host_path = local.slurm_dir
		container_path = "/etc/slurm"
		read_only = true
	}
	volumes {
		host_path = local.jobs_dir
		container_path = "/jobs"
		read_only = true
	}
}

# The workers: one block, two copies
resource "docker_container" "compute" {
	count = 2
	name = "c${count.index + 1}"
	hostname = "c${count.index + 1}"
	image    = "minihpc-node:latest"
	env      = ["ROLE=compute"]

	networks_advanced {
		name = docker_network.hpc.name
	}
	
	volumes {
		volume_name = docker_volume.shared.name
		container_path = "/shared"
	}

	volumes {
		host_path = local.slurm_dir
		container_path = "/etc/slurm"
		read_only = true
	}
}
