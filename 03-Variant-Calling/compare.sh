#!/usr/bin/env bash
set -euo pipefail
ref=dog_chr5.fa
input=BD143_TGACCA_merged.dedup.bam
gatk BaseRecalibrator -R "$ref" -I "$input" --known-sites canis_fam_chr5.vcf -O recal.table
gatk ApplyBQSR -R "$ref" -I "$input" --bqsr-recal-file recal.table --emit-original-quals -O recal.bam
for label in before after; do
    bam=$input
    if [[ $label == after ]]; then bam=recal.bam; fi
    gatk HaplotypeCaller -R "$ref" -I "$bam" -O "$label.vcf" -bamout "$label.bamout.bam"
    for baq in off on; do
        opts=()
        if [[ $baq == off ]]; then opts=(-B); fi
        bcftools mpileup "${opts[@]}" -Ou -f "$ref" "$bam" |
            bcftools call -Ov -mv > "${label}_${baq}.vcf"
    done
done
compare_sites() {
    vcftools --vcf "$1" --diff "$2" --diff-site --out "$3"
    echo "$3"
    tail -n +2 "$3.diff.sites_in_files" | cut -f4 | sort | uniq -c
}
compare_sites before.vcf after.vcf GATK
for callset in {before,after}_{on,off}; do
    compare_sites after.vcf "$callset.vcf" "$callset"
done
