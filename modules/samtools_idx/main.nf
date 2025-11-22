#!/usr/bin/env nextflow

process SAMTOOLS_IDX {
    label 'process_single'
    container 'ghcr.io/bf528/samtools:latest'
    publishDir "${params.outdir}/index_bam", mode: 'copy'

    input:
    tuple val(sample_id), path(sorted_bam)

    output:
    tuple val(sample_id), path(sorted_bam), path("*.bai"), emit: indexed_bam

    script:
    """
    samtools index --threads $task.cpus $sorted_bam
    """

    stub:
    """
    touch ${sample_id}.stub.sorted.bam.bai
    """
}