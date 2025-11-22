#!/usr/bin/env nextflow

process BAMCOVERAGE {
    label 'process_medium'
    container 'ghcr.io/bf528/deeptools:latest'
    publishDir "${params.outdir}/bigwig", mode: 'copy'

    input:
    tuple val(sample_id), path(sorted_bam), path(indexed_bam)

    output:
    tuple val(sample_id), path('*.bw'), emit: bigwig

    script:
    """
    bamCoverage -b $sorted_bam -o ${sample_id}.bw -p $task.cpus
    """

    stub:
    """
    touch ${sample_id}.bw
    """
}