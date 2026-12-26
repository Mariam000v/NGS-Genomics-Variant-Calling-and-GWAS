# How does sample filtering change allele counts?

I used the [YRI exon pilot files from the VCFtools tutorial](https://github.com/drtamermansour/nu-ngs02/blob/master/Day3/vcftools.md) to examine missing genotypes and recalculate allele counts after sample removal.

## Findings

| Measure | Result |
| --- | ---: |
| SNP records in pilot.vcf | 5,175 |
| Records flagged for HapMap3 membership | 1,070 |
| Genotypes sampled for depth | 112 individuals at two positions |
| Individuals with more than 10% missing genotypes | 36 |
| Individuals retained | 76 |
| Sites with unchanged allele number (AN) | 88 |

At position 1:1105324, AN fell from 126 to 118 while the alternate allele count (AC) stayed at 4. That changes the observed alternate allele frequency from 3.17% to 3.39%. Removing samples can shift the frequency even when no alternate alleles are lost.

The HapMap3 extraction used chromosome and position. I calculated missingness on the full genotype file, independently of that extraction. At the 88 sites with unchanged AN, the excluded individuals contributed no called alleles, assuming consistent original annotations.

## Run

Place `pilot.vcf` and `gt.vcf` in a fresh working directory. Run [variant_qc.sh](variant_qc.sh) with Bash, VCFtools, BCFtools and the [fill-tags plugin](https://samtools.github.io/bcftools/howtos/plugin.fill-tags.html).

```bash
bash variant_qc.sh
```

The script verifies matching site order and alleles before comparing AN. Sample-level genotype and depth files stay local.
