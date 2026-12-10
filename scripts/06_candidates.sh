#!/usr/bin/env bash
# Find gene families present in all pathogens and no environmental strain,
# and vice versa, then look up what those genes are annotated as.
set -euo pipefail

RES=$(ls -d orthofinder_results/Results_* | head -n 1)
COUNTS="$RES/Orthogroups/Orthogroups.GeneCount.tsv"

# Columns 2-7 are the environmental genomes, 8-13 the pathogens
# (alphabetical order puts environmental_* before pathogenic_*).
# Reduce each orthogroup to: how many of each group carry it.
awk -F'\t' '
  BEGIN { print "Orthogroup\tenv_present\tpath_present" }
  NR>1 {
    e=0; p=0
    for (i=2;  i<=7;  i++) if ($i>0) e++
    for (i=8;  i<=13; i++) if ($i>0) p++
    print $1"\t"e"\t"p
  }' "$COUNTS" > results/og_env_path_counts.tsv

# Group-specific orthogroups: all of one group, none of the other.
awk -F'\t' '$2==0 && $3==6 {print $1}' results/og_env_path_counts.tsv > results/pathogen_only_ids.txt
awk -F'\t' '$2==6 && $3==0 {print $1}' results/og_env_path_counts.tsv > results/env_only_ids.txt

# The individual gene IDs belonging to those orthogroups.
grep -wFf results/pathogen_only_ids.txt "$RES/Orthogroups/Orthogroups.tsv" > results/pathogen_only_genes.tsv
grep -wFf results/env_only_ids.txt     "$RES/Orthogroups/Orthogroups.tsv" > results/env_only_genes.tsv

# Bakta's predicted function for every member, so names can be compared
# across all genomes rather than trusting a single annotation.
annotate () {   # $1 = ids file, $2 = genes file, $3 = genome glob, $4 = output
    while read -r og; do
        echo "== $og"
        grep -w "^$og" "$2" | cut -f2- | tr '\t,' '\n\n' | tr -d ' ' | grep -v '^$' \
            | grep -h -wFf - bakta_results/$3/*.[0-9].tsv | cut -f6,8
    done < "$1" > "$4"
}
annotate results/pathogen_only_ids.txt results/pathogen_only_genes.tsv 'pathogenic_*' results/pathogen_only_functions.txt
annotate results/env_only_ids.txt      results/env_only_genes.tsv      'environmental_*' results/env_only_functions.txt

# One representative sequence per candidate family, for BLAST and InterProScan.
: > results/candidates.fa
for og in $(cat results/pathogen_only_ids.txt results/env_only_ids.txt); do
    awk '/^>/{n++} n==1' "$RES/Orthogroup_Sequences/$og.fa" | sed "1s/^>/>${og}_/" >> results/candidates.fa
done

echo "Pathogen-only families: $(wc -l < results/pathogen_only_ids.txt)"
echo "Environment-only families: $(wc -l < results/env_only_ids.txt)"
