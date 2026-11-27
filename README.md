# Reproducing a study of cell-free RNA in human embryos

**Final project, BINF 6430: Transcriptomics in Bioinformatics (Fall 2026)**
Venketsubbu Ramasubbu and Jhanavi Yogesh

**[View the project page](https://venket-s.github.io/embryo-cfrna-reproduction/)**

![R](https://img.shields.io/badge/R-4.4.2-276DC3?logo=r&logoColor=white)
![Bioconductor](https://img.shields.io/badge/Bioconductor-3.20-1A81C2)
![Slurm](https://img.shields.io/badge/HPC-Slurm-172033)
![fastp](https://img.shields.io/badge/fastp-1.4.0-B3122E)
![HISAT2](https://img.shields.io/badge/HISAT2-2.2.0-B3122E)
![SAMtools](https://img.shields.io/badge/SAMtools-1.21-B3122E)
![featureCounts](https://img.shields.io/badge/featureCounts-2.0.1-B3122E)
![TCC](https://img.shields.io/badge/TCC-DEGES-0E7C7B)
![clusterProfiler](https://img.shields.io/badge/clusterProfiler-GO-7A3E9D)
![GSVA](https://img.shields.io/badge/GSVA-ssGSEA-7A3E9D)
![GitHub Pages](https://img.shields.io/badge/GitHub%20Pages-live-222222?logo=github)

---

## About this project

This repository is our final project for **BINF 6430: Transcriptomics in Bioinformatics**, a course on the study of the complete RNA transcriptome: the molecular genetics behind RNA, its sequencing protocols (bulk RNA-seq and scRNA-seq), data preprocessing, transcriptome assembly, differential gene expression and gene set enrichment analysis, taught through hands-on work with real-world datasets.

The final project was a **reproducibility study**: choose a recent, peer-reviewed RNA bioinformatics paper on human, rat or mouse data, rebuild its analysis pipeline from the published data, and judge whether its conclusions hold.

We chose Sugimoto, Mariya *et al.*, "Full-length RNA sequencing profiles intracellular and extracellular RNAs in euploid and aneuploid human embryos", *Nature Cell Biology* (2026), [doi:10.1038/s41556-026-02123-3](https://doi.org/10.1038/s41556-026-02123-3). The authors sequenced RNA from individual IVF embryos and from the culture fluid each embryo grew in, and argue that embryos release RNA through a **regulated** process that breaks down in embryos with abnormal chromosome numbers (**aneuploid** embryos). If true, that fluid could one day help assess embryos without a biopsy.

**Our question:** do the paper's results reproduce, both from the authors' processed data and from the raw sequencing reads, and do they survive a careful look at technical factors such as sequencing batch?

## How the course shaped this project

The project drew directly on the bulk RNA-seq half of the course:

| Module | Topic | Where we used it |
|---|---|---|
| 1 | Molecular biology of transcriptomics, RNA-seq and RNA regulation | Understanding cell-free RNA, RNA biotypes and nonsense-mediated decay (NMD) |
| 2 | Experimental design: biological, statistical and sequencing | Discovering that sequencing batch is **confounded with ploidy**, our main finding |
| 3 | Introduction to bulk RNA-seq datasets | Working with 103 bulk RNA-seq libraries from embryos and media |
| 4 | File formats, biases and quality control | FASTQ handling, MD5 checks, fastp QC; finding the adapter problem (39 bp inserts) |
| 5 | Index and alignment | Building a HISAT2 index for GRCh38 and aligning 103 samples |
| 6 | Quantification and differential expression | featureCounts gene counts; TCC differential expression; stable-gene definition |
| 7 | Gene set enrichment, gene ontology and pathway analysis | GO enrichment with clusterProfiler; pathway scores with GSVA (ssGSEA) |
| 12 | Normalisation, feature selection and dimensionality reduction | TMM normalisation; reproducing the paper's PCA |

## What we did

![Workflow](assets/workflow.png)

**Route 1: from the raw reads**

1. Downloaded all 116 libraries (253 GB) from SRA [PRJNA1072852](https://www.ncbi.nlm.nih.gov/bioproject/1072852) and verified every file with checksums
2. Matched each run to its sample, ploidy and batch using the paper's metadata (103 libraries kept, as in the paper)
3. Trimmed adapters, aligned to GRCh38 and counted reads per gene (GENCODE v37)
4. Re-ran differential expression, identified stable genes and tested them for GO enrichment

**Route 2: from the supplementary data**

5. Reanalysed the authors' normalised matrix (Supplementary Table 7) to reproduce four published figures

**Robustness**

6. Compared our counts with the authors' matrix, and tested whether the findings hold within a single sequencing batch

## Tools and packages

![Toolkit](assets/toolkit.png)

| Tool | What we used it for | What we had to work out |
|---|---|---|
| **Slurm** (Explorer HPC) | 116 downloads and 103 alignments as parallel job arrays | Choosing partitions with free nodes; placing `set -euo pipefail` after the `#SBATCH` lines so Slurm still reads them |
| **ENA / wget** | Downloading compressed FASTQ files | FTP stalled behind the cluster proxy, so we switched to HTTPS; 5 truncated files caught by MD5 checks and re-downloaded |
| **conda / mamba** | HISAT2 2.2.0 and featureCounts 2.0.1 at the paper's versions | No cluster module existed and the home directory was over quota, so the environment was built in scratch |
| **fastp** | Adapter trimming | Without trimming only **2.9%** of reads aligned, because fragments (about 39 bp) were far shorter than the 150 bp reads; trimming raised this to about 70% |
| **HISAT2 + SAMtools** | Alignment, sorting and indexing | Building the genome index; diagnosing a crash caused by a truncated input file |
| **featureCounts** | Gene-level counts with the paper's exact options | Converting Ensembl IDs to gene symbols to match the authors' matrix |
| **R / tidyverse** | Correlations, PCA, Wilcoxon tests and figures | Testing alternative preprocessing to find steps the Methods don't state |
| **TCC, clusterProfiler, GSVA** | Differential expression, GO enrichment, ssGSEA | Package conflicts (`rlang` versions, `select()` masked by Bioconductor) solved with a project-level R library |
| **R Markdown, Git, GitHub Pages** | Report, repository and project page | Authenticating with a fine-grained personal access token |

## Key results

| Published result | Reproduced? |
|---|---|
| Embryo–medium correlation (r = 0.862 vs 0.639) | **Exactly**, but only on a log10 scale the Methods don't mention |
| PCA (PC1 14.6%, PC2 5.4%) | **Exactly**, using untransformed, per-gene-scaled values |
| 12 stress-gene p-values (NMD, apoptosis) | **Exactly**, all 12 |
| Pathway scores (ssGSEA) | 3 of 4 pathways |
| Our counts vs the authors' matrix | Median Spearman ρ = **0.973** |
| Fewer stable genes in aneuploid embryo–medium pairs | Yes, with a stronger effect |
| Stable genes enriched for vesicle transport and GTPase signalling | Yes; autophagy weaker |

**Main finding:** the analyses are highly reproducible and the central claim holds. However, **sequencing batch is confounded with ploidy**: one batch contains only aneuploid samples and another only euploid ones. Within the one balanced batch, the euploid–aneuploid differences are about **one-third** of the published size, and two deeply sequenced embryos account for over half of the headline correlation gap. This is exactly the kind of experimental-design issue covered in Module 2.

## Repository contents

| Path | Contents |
|---|---|
| `index.html` / `index.Rmd` | The project page (opens via the link above) |
| `final_project_report.Rmd` | Full analysis: every bash and R step with explanations |
| `pipeline/` | Slurm scripts (`download.sh`, `align.sh`, `count.sh`, `build_index.sh`), metadata and job logs |
| `figures/` | All figures produced by the analysis |
| `results/` | Result tables (p-values, correlations, GO enrichment, TCC output) |
| `assets/` | Images used in this README |

Large inputs (FASTQ, BAM files, the count matrix and the supplementary tables) are not stored here; see below.

## How to reproduce

1. **Data:** raw reads from SRA/ENA [PRJNA1072852](https://www.ebi.ac.uk/ena/browser/view/PRJNA1072852); Supplementary Tables 1–12 from the [article page](https://doi.org/10.1038/s41556-026-02123-3)
2. **Environment:** create the conda environment (commands in `final_project_report.Rmd`, "Computing environment")
3. **Processing:** run `pipeline/download.sh`, then `build_index.sh`, `align.sh` and `count.sh` as Slurm jobs
4. **Analysis:** place `featureCounts_counts.txt`, `samplesheet.tsv`, `gene_map.tsv` and the supplementary tables in `data/`, then knit `final_project_report.Rmd`

## References

- Sugimoto T, Mariya T, *et al.* Full-length RNA sequencing profiles intracellular and extracellular RNAs in euploid and aneuploid human embryos. *Nature Cell Biology* (2026).
- Authors' analysis code: [TSugi3/embryo-cfRNA-transcriptomics](https://github.com/TSugi3/embryo-cfRNA-transcriptomics)
- Chen S *et al.* fastp. *Bioinformatics* (2018). Kim D *et al.* HISAT2. *Nature Biotechnology* (2019). Liao Y *et al.* featureCounts. *Bioinformatics* (2014). Sun J *et al.* TCC. *BMC Bioinformatics* (2013). Yu G *et al.* clusterProfiler. *OMICS* (2012). Hänzelmann S *et al.* GSVA. *BMC Bioinformatics* (2013).
