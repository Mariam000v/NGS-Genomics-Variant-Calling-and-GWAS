# Whole-exome sequencing depth and library complexity

**Can a paired-read subset reproduce 10× mean depth over the same genomic positions?** I retained both mates in each sampling decision, aligned the subset independently and included positions that lost all coverage in the denominator.

![Comparison of three sequencing metrics](coverage.svg)

## Data and measurements

[SRR38680526 on ENA](https://www.ebi.ac.uk/ena/browser/view/SRR38680526) · [SRA experiment](https://www.ncbi.nlm.nih.gov/sra/SRX33486006) · Human blood · NovaSeq X · IDT xGen Exome V2

The submitter reported 100× mean depth on capture targets. My calculation used the 432,786,599 GRCh38 positions covered by at least one original read, including positions outside those targets. These two means answer different questions.

| Observed or estimated metric | Original | Subsampled |
| --- | ---: | ---: |
| Input read pairs | 40,704,436 | 15,171,800 |
| Depth sum over fixed region | 11,613,673,588 | 4,324,430,738 |
| Mean depth over fixed region | 26.835× | 9.992× |
| Pairs examined by Picard | 40,596,760 | 15,131,773 |
| Duplicate pairs | 6,114,944 | 926,878 |
| Picard duplication | 15.11% | 6.15% |
| Estimated library size | 120,857,422 | 118,419,922 |
| Predicted unique yield at double sequencing | 1.714690× | 1.880046× |

The sampling probability was 10 / 26.834642 ≈ 0.372653 (seed 42). Averaging only over positions still covered in the subset gave **15.35×**. Keeping the original denominator and restricting both sums to that region gave **9.992×**. Dropping zero-depth positions would have obscured how close the result was to 10×.

The smaller sample contained fewer repeated observations of the same molecules. Both samples came from one library, and their complexity estimates differed by about 2%. Picard’s ROI histogram at bin 2.0 predicts a larger relative gain from additional sequencing for the less saturated subset.

## Run

Use Python 3, BWA-MEM, SAMtools, Java and Picard. The original alignment used BWA 0.7.19 and SAMtools 1.3.1. Keep both scripts together. In a fresh directory, provide the paired FASTQs under `fastq/SRR38680526_{1,2}.fastq.gz` and the uncompressed Ensembl release 113 primary assembly at `reference/GRCh38.fa`.

```bash
export PICARD_JAR=/path/to/picard.jar
bash coverage.sh
```

[coverage.sh](coverage.sh) calls [subsample.py](subsample.py), writes depth summaries and Picard metrics under `results/` and leaves duplicates marked in the output BAMs. Fixed-region verification and Picard steps were reconstructed from the recorded methods. Processing the full exome requires substantial local storage and memory.
