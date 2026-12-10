#!/usr/bin/env bash
# Average nucleotide identity between every pair of genomes (skani).
# Pairs below ~80% ANI are omitted by skani: their absence is itself informative.
# Requires: skani (env: thesis)
set -euo pipefail

# "triangle" compares each pair once; -E gives one line per pair.
skani triangle genomes/*.fna -E -t 4 > results/ani_pairs.tsv

echo "ANI pairs written: $(( $(wc -l < results/ani_pairs.tsv) - 1 )) of 66 possible pairs"
