#!/bin/bash
# submit N workers to the build host, in job group /sq26cb (running limit set by bgmod -L)
source $HOME/sq26cb/run/env.sh
N=${1:-1}
mkdir -p $H/logs
for i in $(seq 1 $N); do
  bsub -q short -m $CB_HOST -n 1 -M 16G -R "rusage[mem=16G]" -W 72:00 -g /sq26cb -J cbw -o $H/logs/worker.%J.out bash $S/worker.sh
done
