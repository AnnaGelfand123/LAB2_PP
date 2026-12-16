#!/bin/bash
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=112
#SBATCH --time=00:12:00
#SBATCH --partition=tornado

echo "Date              = $(date)"
echo "Hostname          = $(hostname -s)"
echo "Working Directory = $(pwd)"
echo ""
echo "Number of Nodes Allocated      = $SLURM_JOB_NUM_NODES"
echo "Number of Tasks Allocated      = $SLURM_NTASKS"
echo "Number of Cores/Task Allocated = $SLURM_CPUS_PER_TASK"

module load gcc/11

# --- компиляция с OpenMP ---
gcc -O2 -fopenmp openMP.c -o openmp -lm

OUT=results_openmp.csv
echo "method;p;N_t;time;T_center" > $OUT

# OpenMP: один процесс, p потоков
for p in 1 2 4 8 16 28 56 112; do
    echo ">>> OpenMP, p = $p"
    OMP_NUM_THREADS=$p OMP_PLACES=cores OMP_PROC_BIND=close \
        ./openmp $p | grep RESULT | awk -F';' -v p=$p \
        '{print $2";"p";"$4";"$5";"$6}' >> $OUT
done

echo "Готово: $OUT"
cat $OUT
