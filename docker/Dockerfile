FROM ubuntu:26.04

#tell apt to never stop and ask questions while building
ENV DEBIAN_FRONTEND=noninteractive

#Install Slurm, MUNGE and Python
RUN apt-get update && \
    apt-get install -y --no-install-recommends slurm-wlm munge python3 && \
    rm -rf /var/lib/apt/lists/*

#A normal user who will submit jobs (clusters dont run jobs as root)
RUN useradd --create-home --uid 1001 hpcuser

COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
