#!/bin/bash
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1
cd /home/xiang/garden-path
RS=/home/xiang/miniconda3/envs/gp-lmm/bin/Rscript
# Rscript reads its script lazily, so jobs run from a snapshot taken when the queue starts
export GP_ROOT=/home/xiang/garden-path
SNAP=$(mktemp /home/xiang/garden-path/logs/gp/lmm/lmm_snapshot_XXXX.R); cp research/analysis/lmm/lmm.R $SNAP
xargs -P "$2" -L 1 bash -c '[ -f results/gp/LMM/$0.csv ] && exit 0; nice -n 5 '"$RS $SNAP"' "$0" "$@" > logs/gp/lmm/$0.log 2>&1 && echo "$(date +%T) ok $0" || echo "$(date +%T) FAIL $0"' < "$1"
echo "$(date +%T) all done $1"
