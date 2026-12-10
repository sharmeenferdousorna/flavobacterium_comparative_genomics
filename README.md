# Comparative genomics of environmental and pathogenic *Flavobacterium*

A small comparative-genomics pipeline asking a single question: **do fish-pathogenic
*Flavobacterium* species share genes that free-living species of the same genus lack?**

Twelve complete or draft genomes (6 environmental, 6 pathogenic, every one a different
species) were annotated, grouped into orthogroups, and screened for group-specific genes.
Everything ran on a Windows laptop under WSL2.

---

## Key findings

**Six gene families are present in all six pathogens and in no environmental strain.**
All six encode secreted or cell-envelope proteins:

| Orthogroup | Protein | Evidence |
|---|---|---|
| OG0002514 | M43 zinc metalloprotease | Peptidase M43 domain (PF05572) + Sec signal peptide |
| OG0002515 | T9SS-secreted protein, function unknown | T9SS type A sorting domain (TIGR04183) |
| OG0002708 | HlyD-family secretion protein | HlyD-like fold, lipoprotein signal |
| OG0002709 | TolC-family outer membrane channel | Outer membrane efflux protein (PF02321) |
| OG0002710 | Lipoprotein, function unknown | PF13557, no InterPro name |
| OG0000168 | Secreted protein, function unknown | signal peptide only |

OG0002708 and OG0002709 sit side by side in all six genomes, so they likely form one
TolC-dependent export system. The M43 protease is the most interesting candidate:
secreted metalloproteases are the best-studied virulence factors in *F. psychrophilum*.

**Five gene families are present in all six environmental strains and in no pathogen**:
a SusD/RagB outer-membrane protein and a GH130 phosphorylase (sitting close together, as
a polysaccharide utilisation locus), an ACR3 arsenite efflux transporter, a small
heat-shock protein, and a phospholipase A1.

**The split tracks lifestyle, not ancestry.** The species tree places five of the six
pathogens on one branch, but the sixth — *F. tructae* — sits among the environmental
strains. It carries all six pathogen-only families and lacks all five environment-only
families, even though its closest relatives in the tree carry them.

**The pattern looks like gene loss, not recent transfer.** The gene tree of each
pathogen-only family mirrors the species tree: copies differ in proportion to how distant
the species are, which is not what recent horizontal transfer between pathogens would look
like.

**Known virulence factors do not explain the difference.** A VFDB screen found a similar
number and profile of hits in both groups (46–82 per genome), mostly cell-surface sugar
and housekeeping genes. None of the six pathogen-only families matched VFDB at all — VFDB
contains very few fish-pathogen proteins.

---

## Dataset

12 NCBI genome assemblies; see [`data/genome_metadata.tsv`](data/genome_metadata.tsv).

- **Environmental:** *F. sediminis*, *F. arcticum*, *F. marginilacus*, *F. pectinovorum*,
  *F. johnsoniae*, *F. omnivorum*
- **Pathogenic:** *F. psychrophilum*, *F. columnare*, *F. tructae*, *F. davisii*,
  *F. oreochromis*, *F. covae*

All pairwise ANI values fall below the 95% species threshold, and only 6 of 66 pairs were
above skani's ~80% reporting floor — this is a genus-wide comparison, not a within-species one.

---

## Pipeline

| Script | Step | Tool |
|---|---|---|
| `01_download.sh` | Fetch and label genomes | NCBI datasets |
| `02_qc.sh` | Assembly stats, completeness, contamination | seqkit, CheckM2 1.1.0 |
| `03_ani.sh` | Pairwise genome relatedness | skani 0.4.0 |
| `04_annotate.sh` | Gene calling and annotation | Bakta 1.12.2 (light DB v6.0) |
| `05_orthofinder.sh` | Orthogroups and species tree | OrthoFinder 3.2 |
| `06_candidates.sh` | Group-specific gene families | awk, grep |
| `07_vfdb.sh` | Virulence factor screen | DIAMOND 2.2.9, VFDB set A |

Two steps were run through web services and are not scripted: **BLASTP against nr**
(NCBI, for protein identification) and **InterProScan** (EBI, for domain architecture).
Their outputs are in `results/`.

### Why OrthoFinder and not a pangenome tool

Panaroo was tried first and returned only 37 core genes with 22,124 singletons. Its default
clustering treats proteins as the same gene at ~98% identity, which is right for strains of
one species but far too strict across a genus, where orthologues are often 70–85% identical.
OrthoFinder, designed for cross-species comparison, recovered 1,233 orthogroups shared by
all 12 genomes.

---

## Reproducing

```bash
# One conda environment per tool, built with conda-forge and bioconda only:
conda create -n thesis      --override-channels -c conda-forge -c bioconda seqkit skani ncbi-datasets-cli
conda create -n checkm2     --override-channels -c conda-forge -c bioconda checkm2
conda create -n bakta       --override-channels -c conda-forge -c bioconda bakta
conda create -n orthofinder --override-channels -c conda-forge -c bioconda orthofinder

# Reference databases (not in this repo; several GB):
#   CheckM2:  checkm2 database --download --path databases
#   Bakta:    bakta_db download --output databases/bakta --type light
#   VFDB:     download VFDB_setA_pro.fas.gz manually from
#             http://www.mgc.ac.cn/VFs/download.htm

bash scripts/01_download.sh    # then 02 … 07, activating the matching environment first
```

Genomes, annotation output and reference databases are excluded from the repository
(see `.gitignore`). Everything is rebuilt from `data/accessions.txt`.

---

## Repository layout

```
data/        accession list and genome metadata
scripts/     the pipeline, one script per stage
results/     small output tables, the species tree, candidate sequences
docs/        full analysis walkthrough (PDF)
```

---

## Limitations

- Gene content shows **correlation, not causation**. Confirming a role in virulence would
  need gene knockouts and infection experiments.
- 11 gene families out of 5,216; the two groups share 1,233 families present in all 12 genomes.
- Both groups carry T9SS and TolC-family proteins. What differs is the particular version
  and its cargo, not the presence of a secretion system.
- Five of six pathogens are close relatives, so lifestyle and lineage are partly confounded.
  *F. tructae* mitigates this but does not remove it.
- Six genomes per group, no statistical test applied. This is a pilot, not a survey.
- Gene content says nothing about regulation or expression.

---

## Further reading

Full step-by-step walkthrough, including the reasoning behind each tool choice and the
dead ends: [`docs/`](docs/).
