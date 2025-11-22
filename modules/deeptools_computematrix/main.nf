#!/usr/bin/env nextflow

process COMPUTEMATRIX {
    label 'process_medium'
    container 'ghcr.io/bf528/deeptools:latest'
    publishDir "${params.outdir}/matrix", mode: 'copy'

    input: 
    tuple val(sample_id), path(bigwig)
    path(ucsc_genes)

    output:
    tuple val(sample_id), path("${sample_id}_matrix.gz"), emit: matrix

    script: 
    """
    computeMatrix scale-regions \
        -S ${bigwig} \
        -R ${params.ucsc_genes} \
        -b ${params.window} \
        -a ${params.window} \
        -o ${sample_id}_matrix.gz \
        -p ${task.cpus}
    """

    stub:
    """
    touch ${sample_id}_matrix.gz
    """
}