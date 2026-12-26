#!/usr/bin/env bash
set -euo pipefail
# Quality control
plink1.9 --file hapmap1 --mind 0.01 --maf 0.05 --geno 0.10 --recode --out filter_HM

# Convert the trait and count both sets of labels
awk '{print $1,$2,($3 < 8 ? 1 : 2)}' qt.phe > qt_QL.phe
awk '{print $3}' qt_QL.phe | sort | uniq -c
cut -d ' ' -f6 filter_HM.ped | sort | uniq -c

# Update the phenotype and write binary files
plink1.9 --file filter_HM --pheno qt_QL.phe --make-bed --out filter_HM_QL
grep 'Among remaining phenotypes' filter_HM_QL.log

# Cluster and test for association
plink1.9 --bfile filter_HM_QL --cluster --K 2 --out HM_clusters
awk '{print $3}' HM_clusters.cluster2 | sort | uniq -c
plink1.9 --bfile filter_HM_QL --mh --within HM_clusters.cluster2 --adjust --out HM_CMH
head -n 2 HM_CMH.cmh.adjusted
Rscript "$(dirname "$0")/Manhattan.R"
