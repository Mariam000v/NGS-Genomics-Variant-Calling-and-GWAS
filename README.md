# NGS genomics | Variant calling and GWAS

How much do our results change when we sample fewer reads, recalibrate base qualities or redefine a phenotype? I explored these questions in four independent analyses during my Advanced NGS coursework at Nile University.

| Analysis | Dataset | Main observation |
| --- | --- | --- |
| [01 · VCF quality control](01-VCF-Analysis/) | YRI exon pilot | After filtering 36 of 112 individuals, only 88 of 5,175 sites retained the same number of called alleles. |
| [02 · Whole-exome sequencing](02-WES-Analysis/) | Human blood, SRR38680526 | Retaining 37.27% of read pairs reduced mean depth from 26.83× to 9.992× across a fixed region. |
| [03 · Variant calling](03-Variant-Calling/) | Canine chromosome 5, BD143 | GATK reported 82 more records after recalibration. Inspecting overlaps revealed a change in variant representation. |
| [04 · Genome-wide association](04-GWAS/) | HapMap tutorial, simulated phenotype | One SNP crossed the specified threshold of P < 10⁻⁶ after stratifying by two genetic clusters. |

## Two results to explore

[**Sequencing depth and library complexity**](02-WES-Analysis/) · The duplicate fraction fell after subsampling, while the estimated number of distinct molecules remained similar.

![Original and subsampled depth, duplication and predicted gain from doubling sequencing](02-WES-Analysis/coverage.svg)

[**Stratified association**](04-GWAS/) · The chromosome 2 signal remained significant after Bonferroni correction (adjusted P = 0.00957).

![Manhattan plot of CMH results with rs2222162 above the threshold](04-GWAS/Manhattan_plot.png)

## Using this repository

Each folder contains the analysis question, inputs, commands and aggregate results. The scripts adapt my coursework commands for reuse. Run each module separately in a fresh working directory with its own inputs. The four analyses use different datasets.

I used Bash for sequencing workflows, Python for paired-read sampling and R for the Manhattan plot. The reported values come from the original coursework runs. The reorganized scripts have not been rerun end to end on the source data.

[Advanced NGS course materials by Dr. Tamer Mansour](https://github.com/drtamermansour/nu-ngs02) · [PLINK tutorial](https://zzz.nyspi.org/plink/tutorial.shtml)
