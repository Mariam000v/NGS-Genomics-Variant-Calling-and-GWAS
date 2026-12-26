# Stratified genome-wide association analysis

I tested 58,232 SNPs in 82 HapMap individuals using a simulated trait. The Cochran–Mantel–Haenszel test compared cases and controls within two genotype-based clusters of 42 and 40 individuals.

![CMH Manhattan plot with rs2222162 labelled on chromosome 2](Manhattan_plot.png)

## From phenotype definition to association

| Stage | Cases | Controls | Total |
| --- | ---: | ---: | ---: |
| Original labels after QC | 41 | 41 | 82 |
| Threshold-based labels before QC | 27 | 62 | 89 |
| Threshold-based labels after QC | 26 | 56 | 82 |

I required a 99% sample call rate, 90% SNP call rate and 5% minor allele frequency. I classified trait values of 8 or higher as cases and matched both family and individual IDs.

**rs2222162** on chromosome 2 was the only marker above the red line at −log₁₀(P) = 6. Its raw P was 1.643 × 10⁻⁷ and its Bonferroni-adjusted P was 0.00957. The [original tutorial](https://zzz.nyspi.org/plink/tutorial.shtml) reported an adjusted P of 5.89 × 10⁻⁵ for the same marker.

The cutoff changed the balance of cases and controls. Filtering may also change cluster membership and the number of tests. These changes occurred together, so this comparison cannot isolate the effect of each. The tutorial used this marker to generate the trait, making the result a check on the analysis with a known signal.

## Run

Extract [hapmap1.zip](https://zzz.nyspi.org/plink/hapmap1.zip) in a fresh working directory. Use PLINK 1.9 (executable `plink1.9`) and base R. The recorded analysis used PLINK 1.90b5.2 and R 3.4.4.

```bash
bash gwas.sh
```

[gwas.sh](gwas.sh) runs QC, recoding, clustering and association testing. [Manhattan.R](Manhattan.R) plots the unadjusted P column in marker order. The included image comes from the original assignment run.
