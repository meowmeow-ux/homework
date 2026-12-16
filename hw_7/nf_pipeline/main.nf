nextflow.enable.dsl = 2

params.samplesheet = null
params.fasta       = null
params.outdir      = 'results'
params.min_mapq    = 20

process FASTQC {
    tag "$sample_id"
    publishDir "${params.outdir}/fastqc", mode: 'copy'

    input:
    tuple val(sample_id), path(fastq_1), path(fastq_2)

    output:
    path "*_fastqc.{zip,html}", emit: reports

    script:
    """
    fastqc -t ${task.cpus} ${fastq_1} ${fastq_2}
    """
}

process MULTIQC {
    publishDir "${params.outdir}/multiqc", mode: 'copy'

    input:
    path qc_files

    output:
    path "multiqc_report.html", emit: html
    path "multiqc_data",        emit: data

    script:
    """
    multiqc .
    """
}

process BWA_MEM2_INDEX {
    tag "${fasta.simpleName}"
    publishDir "${params.outdir}/bwa_mem2_index", mode: 'copy'

    input:
    path fasta

    output:
    tuple path(fasta), path("${fasta}.*"), emit: index

    script:
    """
    bwa-mem2 index ${fasta}
    """
}



process BWA_MEM2_ALIGN {
    tag "$sample_id"
    publishDir "${params.outdir}/bam/raw", mode: 'copy'

    input:
    tuple val(sample_id), path(fastq_1), path(fastq_2)
    tuple path(fasta), path(index_files)

    output:
    tuple val(sample_id), path("${sample_id}.bam"), emit: bam

    script:
    """
    bwa-mem2 mem -t ${task.cpus} ${fasta} ${fastq_1} ${fastq_2} \
        | samtools view -@ ${task.cpus} -bS -o ${sample_id}.bam -
    """
}

process FILTER_BAM {
    tag "$sample_id"
    publishDir "${params.outdir}/bam/filtered", mode: 'copy'

    input:
    tuple val(sample_id), path(bam)
    val min_mapq

    output:
    tuple val(sample_id), path("${sample_id}.filtered.bam"), path("${sample_id}.filtered.bam.bai"), emit: filtered_bam

    script:
    """
    samtools sort -@ ${task.cpus} -o ${sample_id}.sorted.bam ${bam}
    samtools view -@ ${task.cpus} -b -q ${min_mapq} -o ${sample_id}.filtered.bam ${sample_id}.sorted.bam
    samtools index -@ ${task.cpus} ${sample_id}.filtered.bam
    """
}

workflow {
    if (!params.samplesheet) {
        error "Не задан параметр --samplesheet (путь к samplesheet.csv)"
    }
    if (!params.fasta) {
        error "Не задан параметр --fasta (путь к референсному геному в FASTA)"
    }

    samples_ch = Channel
        .fromPath(params.samplesheet, checkIfExists: true)
        .splitCsv(header: true, sep: ',')
        .map { row ->
            def sampleId = row.sample_id?.trim()
            def fq1      = file(row.fastq_1?.trim(), checkIfExists: true)
            def fq2      = file(row.fastq_2?.trim(), checkIfExists: true)
            tuple(sampleId, fq1, fq2)
        }

    fasta_ch = Channel.fromPath(params.fasta, checkIfExists: true)

    FASTQC(samples_ch)
    MULTIQC(FASTQC.out.reports.collect())

    BWA_MEM2_INDEX(fasta_ch)
    BWA_MEM2_ALIGN(samples_ch, BWA_MEM2_INDEX.out.index.first())

    FILTER_BAM(BWA_MEM2_ALIGN.out.bam, params.min_mapq)
}




