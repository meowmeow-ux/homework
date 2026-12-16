import gzip
import random

with open("sars_cov2.fasta") as f:
    seq = "".join(line.strip() for line in f if not line.startswith(">")).upper()

read_len = 100
n_reads = 300
qual = "I" * read_len

def revcomp(s):
    return s.translate(str.maketrans("ACGTNacgtn", "TGCANtgcan"))[::-1]

for sample in ["sample_1", "sample_2"]:
    with gzip.open(f"test_data/{sample}_R1.fastq.gz", "wt") as r1, \
         gzip.open(f"test_data/{sample}_R2.fastq.gz", "wt") as r2:
        for i in range(n_reads):
            pos = random.randint(0, max(0, len(seq) - read_len - 1))
            frag = seq[pos:pos + read_len]
            r1.write(f"@{sample}_read_{i}/1\n{frag}\n+\n{qual}\n")
            r2.write(f"@{sample}_read_{i}/2\n{revcomp(frag)}\n+\n{qual}\n")
