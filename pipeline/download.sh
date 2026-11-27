#!/bin/bash
#SBATCH --job-name=ena_dl
#SBATCH --partition=short
#SBATCH --array=1-116%10
#SBATCH --time=04:00:00
#SBATCH --mem=2G
#SBATCH --output=logs/dl_%A_%a.out

cd /scratch/ramasubbu.v/embryo_cfrna
line=$(tail -n +2 meta/ena_runs.tsv | sed -n "${SLURM_ARRAY_TASK_ID}p")
run=$(echo "$line" | cut -f1)
echo "Downloading $run"

echo "$line" | cut -f4 | tr ';' '\n' | while read url; do
  wget -c -q --tries=20 -P fastq "https://$url"
done

grep "$run" meta/md5_expected.txt | md5sum -c
