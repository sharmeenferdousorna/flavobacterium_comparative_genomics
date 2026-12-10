#!/usr/bin/env bash
# Assembly statistics (seqkit) and completeness/contamination (CheckM2).
# Requires: seqkit (env: thesis), checkm2 (env: checkm2)
set -euo pipefail

CHECKM2_DB=${CHECKM2_DB:-databases/CheckM2_database/uniref100.KO.1.dmnd}

# Contig counts, genome sizes, N50 and GC% for every genome.
seqkit stats -a -T genomes/*.fna > results/seqkit_stats_all.tsv

# CheckM2 predicts completeness and contamination from gene content.
# --lowmem keeps DIAMOND's memory use down on a laptop.
checkm2 predict \
    --threads 4 --lowmem \
    --input genomes -x fna \
    --output-directory checkm2_results \
    --database_path "$CHECKM2_DB" \
    --force

cp checkm2_results/quality_report.tsv results/
echo "QC done. See results/seqkit_stats_all.tsv and results/quality_report.tsv"
