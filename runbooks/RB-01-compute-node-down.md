# RB-01: Compute node down

## Symptoms
- `sinfo` shows the node as `idle*` or `mixed*` (the `*` means not responding), then `down*`
- `sinfo -R` shows the reason: `Not responding`
- `squeue` shows jobs that were on the node as `PD` with reason `BeginTime` (requeued, waiting to restart)
- Live view: `watch -n 3 'docker exec slurmctld squeue; docker exec slurmctld sinfo -N'`

## Impact
- The cluster has one fewer node, so other jobs may wait longer
- A job running on the node is interrupted:
  - **Requeued (default for batch jobs here, `JobRequeue=1`):** it goes back to `PD` and reruns on a healthy node, starting over from the beginning. Work done before the failure is lost.
  - **Submitted with `--no-requeue`:** the job fails (`NODE_FAIL`) and the user has to resubmit it

## What Slurm does on its own (observed in my drill)
| Time after failure | What happened |
|---|---|
| 0s | Stopped c1 while job 4 was running on it |
| ~30-40s | Node c1 marked `down*` (Not responding); job 4 requeued to `PD` (BeginTime) |
| ~2m45s | Job 4 started running on c2 (`Restarts=1`), from the beginning (tick 1) |
| When c1 came back | c1 returned to `idle` automatically (`ReturnToService=2`) and was ready for jobs |

Why ~2m45s: ~30s detection (`SlurmdTimeout=30`) plus Slurm's ~2 minute delay before a requeued job is eligible to run again.

## Diagnose
- `docker exec slurmctld sinfo -R`: which nodes are down and why
- `docker exec slurmctld scontrol show node c1`: full detail: State, Reason, last time it was seen
- `docker ps -a --filter name=c1`: is the container running, exited, or missing?
- `docker logs c1 | tail -20`: the node's last messages before it failed

## Recover
- Container stopped: `docker start c1`. The node returns to idle by itself (`ReturnToService=2`).
- Container running but node still down: `docker restart c1`
- Still down after it's healthy: `docker exec slurmctld scontrol update nodename=c1 state=resume`
- Can't fix it soon: drain it so no new jobs go there:
  `docker exec slurmctld scontrol update nodename=c1 state=drain reason="investigating"`

## Verify
- `docker exec slurmctld sinfo -N`: node shows `idle`
- `docker exec -u hpcuser slurmctld srun -w c1 hostname` should print `c1`
  (`-w c1` forces a job onto that node. `idle` only means it checked in; this proves it can actually run work.)

## Prevent
- Keep long batch jobs requeueable (the default here); avoid `--no-requeue`
- Checkpointing: jobs save their progress periodically, so a requeued job resumes instead of restarting from zero
- `SlurmdTimeout=30` trade-off: lower means faster detection but more false alarms on a slow network
- Auto-restart crashed containers (Docker restart policy) so a crash heals without a human
- Alert when a node goes down, instead of finding out from users
