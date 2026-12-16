#!/bin/bash
# run_experiments.sh
set -e
P_LIST="1 2 4 6 8 10 15 20 25 30 48 56 84 112"
OUT=results.csv
echo "method,P,time" > $OUT

#OpenMP
for p in $P_LIST; do
    t=$(./openmp $p | grep "Время выполнения" | awk '{print $3}')
    echo "OpenMP,$p,$t" >> $OUT
done

#Pthreads
for p in 1 2 4 6 8 10 15 20 25 30 48; do
    t=$(./pthreads $p | grep "Время выполнения" | awk '{print $3}')
    echo "Pthreads,$p,$t" >> $OUT
done

#MPI C
for p in $P_LIST; do
    t=$(mpirun --allow-run-as-root --oversubscribe -np $p ./mpi_c 2>/dev/null \
        | grep "Время выполнения" | awk '{print $3}')
    echo "MPI_C,$p,$t" >> $OUT
done

#MPI Python
for p in $P_LIST; do
    t=$(mpirun --allow-run-as-root --oversubscribe -np $p python3 mpi.py 2>/dev/null \
        | grep "Время:" | awk '{print $2}')
    echo "MPI_Py,$p,$t" >> $OUT
done

echo "Готово: $OUT"
