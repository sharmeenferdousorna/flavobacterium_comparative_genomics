#!/usr/bin/env bash
# Download the 12 Flavobacterium genomes from NCBI and label them by group.
# Requires: ncbi-datasets-cli, unzip   (conda activate thesis)
set -euo pipefail

mkdir -p genomes tmp_download

# Fetch all accessions listed in data/accessions.txt as one zip archive.
datasets download genome accession \
    --inputfile data/accessions.txt \
    --include genome \
    --filename tmp_download/genomes.zip

unzip -o tmp_download/genomes.zip -d tmp_download/

# Copy each genome into genomes/ with its group as a filename prefix,
# so the environmental/pathogenic label travels through every later step.
tail -n +2 data/genome_metadata.tsv | while IFS=$'\t' read -r acc group species strain assembly; do
    src=$(find tmp_download/ncbi_dataset/data/"$acc" -name "*.fna" | head -n 1)
    cp "$src" "genomes/${group}_$(basename "$src")"
done

rm -rf tmp_download
echo "Downloaded $(ls genomes/*.fna | wc -l) genomes into genomes/"
