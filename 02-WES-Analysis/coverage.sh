#!/usr/bin/env bash
set -euo pipefail
: "${PICARD_JAR:?Set PICARD_JAR to the Picard jar path}"
ref=reference/GRCh38.fa
mkdir -p bam results
gzip -t fastq/SRR38680526_{1,2}.fastq.gz
bwa index -a bwtsw "$ref"
samtools faidx "$ref"
python3 "$(dirname "$0")/subsample.py"

align() {
    bwa mem -t 2 -K 1000000 \
      -R '@RG\tID:SRR38680526\tSM:SRR38680526\tLB:SRR38680526\tPL:ILLUMINA' \
      "$ref" "fastq/${1}_1.fastq.gz" "fastq/${1}_2.fastq.gz" |
      samtools sort -o "bam/$2.sorted.bam" -
    samtools quickcheck "bam/$2.sorted.bam"
}
align SRR38680526 original
align subsampled_initial subset

depth() {
    samtools view -u -F 0x900 "bam/$1.sorted.bam" |
        samtools depth -d 2147483647 -q 0 -Q 0 "${@:2}" -
}
# BED uses half-open coordinates. Merge adjacent positive-depth positions.
depth original | awk 'BEGIN{OFS="\t"} $3>0 {
 if ($1==chr && $2==last+1) last=$2
 else {if(chr!="") print chr,first-1,last; chr=$1; first=last=$2}
} END{if(chr!="") print chr,first-1,last}' > results/covered.bed
bases=$(awk '{n+=$3-$2}END{printf "%.0f",n}' results/covered.bed)
printf 'sample\tbases\tdepth_sum\tmean_depth\n' > results/depth.tsv
for sample in original subset; do
    # A missing position contributes zero to the sum and still counts in bases.
    depth "$sample" -b results/covered.bed |
      awk -v n="$bases" -v id="$sample" '{s+=$3} END{if(!n || !NR) exit 1
        printf "%s\t%.0f\t%.0f\t%.6f\n",id,n,s,s/n}' >> results/depth.tsv
    java -jar "$PICARD_JAR" MarkDuplicates I="bam/$sample.sorted.bam" \
      O="bam/$sample.marked.bam" M="results/$sample.metrics.txt" REMOVE_DUPLICATES=false
    samtools quickcheck "bam/$sample.marked.bam"
done
cat results/depth.tsv
