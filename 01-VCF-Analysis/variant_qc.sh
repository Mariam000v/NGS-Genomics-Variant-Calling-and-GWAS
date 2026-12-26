#!/usr/bin/env bash
set -euo pipefail
bcftools view -H -v snps pilot.vcf | wc -l
vcftools --vcf gt.vcf --chr 1 --from-bp 1105124 --to-bp 1105424 --geno-depth --out region_depth
vcftools --vcf pilot.vcf --keep-INFO HM3 --recode --recode-INFO-all --out pilot_HM3
awk '!/^#/ {print $1"\t"$2}' pilot_HM3.recode.vcf > HM3.positions.tsv
vcftools --vcf gt.vcf --positions HM3.positions.tsv --recode --recode-INFO-all --out gt_HM3

# Apply the sample filter to the full cohort.
vcftools --vcf gt.vcf --missing-indv --out missing
awk 'NR>1 && $5>0.10 {print $1}' missing.imiss > exclude.txt
wc -l exclude.txt
vcftools --vcf gt.vcf --remove exclude.txt --recode --recode-INFO-all --out gt_filtered
bcftools view -Oz -o gt_filtered.vcf.gz gt_filtered.recode.vcf
bcftools index gt_filtered.vcf.gz
bcftools +fill-tags gt_filtered.vcf.gz -Ov -o gt_filtered.filled.vcf -- -t all

fmt='%CHROM\t%POS\t%REF\t%ALT\t%INFO/AN\t%INFO/AC\n'
bcftools query -f "$fmt" gt.vcf > original.tsv
bcftools query -f "$fmt" gt_filtered.filled.vcf > filtered.tsv
paste original.tsv filtered.tsv | awk -F '\t' '
NF!=12 || $1!=$7 || $2!=$8 || $3!=$9 || $4!=$10 || $5=="." || $11=="." {bad=1; exit}
$5==$11 {n++}
END {if (bad || !NR) {print "Check site order and AN fields" > "/dev/stderr"; exit 1}
     print "Sites with unchanged AN", n+0, "of", NR}'
