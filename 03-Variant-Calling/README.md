# Variant calling on canine chromosome 5

**How much did base quality score recalibration (BQSR) change the call set?** I compared GATK HaplotypeCaller results for BD143 before and after BQSR, then varied BQSR and base alignment quality (BAQ) in BCFtools.

## Comparing GATK calls

The two lanes contributed 243,217 and 246,646 alignment records. Picard marked 4,166 duplicates among 489,863 records. HaplotypeCaller reported **9,158 records before** and **9,240 after** recalibration.

| VCFtools site comparison | Rows |
| --- | ---: |
| Shared | 9,125 |
| Before only | 31 |
| After only | 113 |
| Overlapping, different positions | 2 |

The net change of 82 hides changes in both directions. At chr5:63869861 the original call was a G-to-T substitution. The recalibrated call set contained a deletion anchored at 63869856 spanning the same base. Checking overlapping records helps distinguish changes in local representation from simple additions or losses.

## Comparing callers

Each row uses the same post-BQSR GATK baseline. BAQ refers to the BCFtools default when enabled.

| BQSR | BAQ | BCFtools records | Shared | GATK only | BCFtools only | Overlap |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| Off | Off | 9,515 | 6,951 | 942 | 1,217 | 1,347 |
| Off | On | 8,904 | 6,715 | 1,206 | 870 | 1,319 |
| On | Off | 9,450 | 6,923 | 971 | 1,181 | 1,346 |
| On | On | 8,868 | 6,686 | 1,233 | 861 | 1,321 |

Enabling BAQ reduced BCFtools calls by 611 before BQSR and 582 after it. Recalibration changed totals by 65 and 36 respectively. Shared positions alone cannot establish genotype agreement or accuracy. Assessing accuracy would require independent validation.

## Run

The [comparison script](compare.sh) begins after alignment, lane merging and duplicate marking. I aligned paired reads with BWA-MEM using separate lane read groups, sorted with SAMtools and used Picard 2.27.5 to merge lanes and mark duplicates.

Use indexed `dog_chr5.fa` with a sequence dictionary, indexed `BD143_TGACCA_merged.dedup.bam` and indexed `canis_fam_chr5.vcf` containing matching chr5 known sites from Ensembl release 103. Confirm assembly and contig compatibility before use. Run with GATK 4.3.0.0, BCFtools and VCFtools.

```bash
bash compare.sh
```

[Course reference and preparation steps](https://github.com/drtamermansour/nu-ngs02/blob/master/Day2/gatk.md)
