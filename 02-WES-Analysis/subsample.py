"""Keep both mates together when sampling SRR38680526."""
import gzip
import os
import random
import sys

fraction = 0.372652633
rng = random.Random(42)
prefix = "fastq/subsampled_initial"
out1, out2 = prefix + "_1.fastq.gz", prefix + "_2.fastq.gz"
if os.path.exists(out1) or os.path.exists(out2):
    raise SystemExit("Output already exists; stop to avoid overwriting it.")

total = kept = 0
with gzip.open("fastq/SRR38680526_1.fastq.gz", "rb") as a, \
     gzip.open("fastq/SRR38680526_2.fastq.gz", "rb") as b, \
     gzip.open(out1, "wb", compresslevel=1) as x, \
     gzip.open(out2, "wb", compresslevel=1) as y:
    while True:
        r1 = [a.readline() for _ in range(4)]
        r2 = [b.readline() for _ in range(4)]
        if not r1[0] and not r2[0]:
            break
        if not all(r1 + r2):
            raise SystemExit("Incomplete record or unequal mate counts.")
        if r1[0].split()[0].rsplit(b"/", 1)[0] != r2[0].split()[0].rsplit(b"/", 1)[0]:
            raise SystemExit("Read names do not match between mates.")
        for r in (r1, r2):
            if not r[0].startswith(b"@") or not r[2].startswith(b"+") or len(r[1].strip()) != len(r[3].strip()):
                raise SystemExit("Invalid four-line FASTQ record.")
        total += 1
        if rng.random() < fraction:
            x.writelines(r1)
            y.writelines(r2)
            kept += 1
        if total % 1000000 == 0:
            print("Processed {} pairs".format(total), file=sys.stderr, flush=True)

summary = "Input_read_pairs\t{}\nRetained_read_pairs\t{}\nRetained_fraction\t{:.9f}\n".format(total, kept, kept / total)
with open("results/subsampling_counts.txt", "w") as report:
    report.write(summary)
print(summary)
