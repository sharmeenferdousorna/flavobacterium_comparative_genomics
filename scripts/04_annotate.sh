#!/usr/bin/env bash
# Annotate every genome with Bakta (genes, products, tRNAs, AMR genes).
# Requires: bakta + light database (env: bakta, BAKTA_DB set)
set -euo pipefail

mkdir -p bakta_results

for f in genomes/*.fna; do
    # Short output prefix: group + accession, e.g. pathogenic_GCA_000754365.1
    prefix=$(basename "$f" | cut -d_ -f1-3)
    bakta --threads 4 \
          --prefix "$prefix" \
          --output "bakta_results/$prefix" \
          --force "$f"
done

# Gene counts per genome, as a quick sanity check against CheckM2.
grep -H "^CDSs" bakta_results/*/*.txt > results/bakta_cds_counts.txt
echo "Annotated $(ls -d bakta_results/*/ | wc -l) genomes"
