#!/bin/bash
#SBATCH --job-name=hisat2_idx
#SBATCH --partition=courses
#SBATCH --time=04:00:00
#SBATCH --cpus-per-task=8
#SBATCH --mem=32G
#SBATCH --output=/scratch/ramasubbu.v/embryo_cfrna/logs/hisat2_index_%j.out

module load miniforge3/26.7.2-0
eval "$(conda shell.bash hook)"
conda activate /scratch/ramasubbu.v/conda/envs/embryo

cd /scratch/ramasubbu.v/embryo_cfrna/ref
hisat2-build -p 8 GRCh38.primary_assembly.genome.fa grch38_idx
