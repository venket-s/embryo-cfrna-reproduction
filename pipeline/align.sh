#!/bin/bash
#SBATCH --job-name=align
#SBATCH --partition=courses
#SBATCH --array=1-103%10
#SBATCH --time=06:00:00
#SBATCH --cpus-per-task=8
#SBATCH --mem=32G
#SBATCH --output=/scratch/ramasubbu.v/embryo_cfrna/logs/align_%A_%a.out

module load miniforge3/26.7.2-0
eval "$(conda shell.bash hook)"
conda activate /scratch/ramasubbu.v/conda/envs/embryo
module load samtools/1.21
set -euo pipefail

cd /scratch/ramasubbu.v/embryo_cfrna
mkdir -p bam trimmed
run=$(tail -n +2 meta/samplesheet.tsv | sed -n "${SLURM_ARRAY_TASK_ID}p" | cut -f1)
echo "Processing $run"

fastp -i fastq/${run}_1.fastq.gz -I fastq/${run}_2.fastq.gz \
  -o trimmed/${run}_1.fq.gz -O trimmed/${run}_2.fq.gz \
  --adapter_sequence CTGTCTCTTATACACATCT --adapter_sequence_r2 CTGTCTCTTATACACATCT \
  --cut_tail -l 20 -w ${SLURM_CPUS_PER_TASK} \
  -j logs/fastp_${run}.json -h logs/fastp_${run}.html

hisat2 -p ${SLURM_CPUS_PER_TASK} -x ref/grch38_idx \
  -1 trimmed/${run}_1.fq.gz -2 trimmed/${run}_2.fq.gz \
  --summary-file logs/hisat2_${run}.summary \
  | samtools sort -@ 4 -m 1G -o bam/${run}.bam -

samtools index bam/${run}.bam
rm trimmed/${run}_1.fq.gz trimmed/${run}_2.fq.gz
echo "Done $run"
