#!/bin/bash
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=48
#SBATCH --time=00:05:00
#SBATCH --partition=cascade

module load mpi/openmpi/4.0.1/gcc/9

# Передаём число потоков в программу
export THREADS=$SLURM_CPUS_PER_TASK

echo "Running pthreads with $THREADS threads"
./pthreads_exp

