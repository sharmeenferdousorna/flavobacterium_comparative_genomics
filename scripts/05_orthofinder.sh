#!/usr/bin/env bash
# Group genes into orthogroups across species and build a species tree.
# OrthoFinder is used instead of a pangenome tool because the 12 genomes are
# different species; tools tuned to single-species datasets (e.g. Panaroo at
# default identity) fail to group orthologues at this evolutionary distance.
# Requires: orthofinder (env: orthofinder)
set -euo pipefail

mkdir -p orthofinder_input

# One protein file per genome. Bakta also writes <prefix>.hypotheticals.faa,
# whose sequences are already in the main file, so copy the main file only.
for d in bakta_results/*/; do
    prefix=$(basename "$d")
    cp "$d$prefix.faa" orthofinder_input/
done

orthofinder -f orthofinder_input -o orthofinder_results -t 4 -a 1

# Collect the outputs used downstream (results directory is date-stamped).
RES=$(ls -d orthofinder_results/Results_* | head -n 1)
cp "$RES/Species_Tree/SpeciesTree_rooted.txt" results/
cp "$RES/Comparative_Genomics_Statistics/Statistics_Overall.tsv" results/
echo "OrthoFinder results in $RES"
