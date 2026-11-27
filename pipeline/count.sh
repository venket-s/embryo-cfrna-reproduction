#!/bin/bash
#SBATCH --job-name=fcounts
#SBATCH --partition=courses
#SBATCH --time=06:00:00
#SBATCH --cpus-per-task=8
#SBATCH --mem=16G
#SBATCH --output=/scratch/ramasubbu.v/embryo_cfrna/logs/fcounts_%j.out

module load miniforge3/26.7.2-0
eval "$(conda shell.bash hook)"
conda activate /scratch/ramasubbu.v/conda/envs/embryo
set -euo pipefail

cd /scratch/ramasubbu.v/embryo_cfrna
mkdir -p counts
featureCounts -T 8 -p -O -M --fraction \
  -a ref/gencode.v37.annotation.gtf \
  -o counts/featureCounts_counts.txt \
  bam/*.bam
