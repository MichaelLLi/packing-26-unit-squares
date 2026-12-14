#!/bin/bash
# submit the job of the index and the final file (one job on the build host)
source $HOME/sq26cb/run/env.sh
mkdir -p $H/logs
bsub -q short -m $CB_HOST -n 2 -M 160G -R "rusage[mem=80G]" -W 24:00 -g /sq26cb_aux -J cbfinal -o $H/logs/final.%J.out bash $S/final_job.sh
