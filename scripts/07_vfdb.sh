#!/usr/bin/env bash
# Screen all proteins against VFDB set A (experimentally verified virulence factors).
# VFDB_setA_pro.fas.gz must be downloaded manually: the site blocks command-line
# downloads. See http://www.mgc.ac.cn/VFs/download.htm
# Requires: diamond (env: orthofinder)
set -euo pipefail

VFDB_FASTA=${VFDB_FASTA:-databases/vfdb/VFDB_setA_pro.fas.gz}
VFDB_DB=databases/vfdb/vfdb_setA

[ -f "$VFDB_DB.dmnd" ] || diamond makedb --in "$VFDB_FASTA" -d "$VFDB_DB"

mkdir -p vfdb_results
for f in orthofinder_input/*.faa; do
    p=$(basename "$f" .faa)
    # 40% identity with 60% coverage of both proteins: VFDB is dominated by
    # distantly related human pathogens, so stricter cut-offs find almost nothing.
    diamond blastp -q "$f" -d "$VFDB_DB.dmnd" -o "vfdb_results/$p.tsv" \
        --id 40 --query-cover 60 --subject-cover 60 -e 1e-10 -k 1 -p 4 \
        --outfmt 6 qseqid sseqid pident qcovhsp scovhsp evalue stitle
done

# Count hits per VFDB category per genome.
for f in vfdb_results/*.tsv; do
    g=$(basename "$f" .tsv)
    grep -o -- '- [^(]*(VFC[0-9]*)' "$f" \
        | sed 's/^- //; s/ (VFC[0-9]*)//' \
        | sort | uniq -c \
        | awk -v g="$g" '{c=$1; $1=""; sub(/^ /,""); print g"\t"$0"\t"c}'
done > results/vfdb_category_counts.tsv

echo "VFDB hits per genome:"; wc -l vfdb_results/*.tsv
