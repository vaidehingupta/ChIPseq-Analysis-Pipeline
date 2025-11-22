#!/usr/bin/env nextflow

process BOWTIE2_ALIGN {
    label 'process_veryhigh'
    container 'ghcr.io/bf528/bowtie2:latest'
    publishDir "${params.outdir}/bowtie2align", mode: "copy" 

    input:
    tuple val(sample_id), path(trimmed)
    path(index)
    val(name)

    output:
    tuple val(sample_id), path('*bam'), emit: bam

    script:
    """
    bowtie2 -x $index/$name -U $trimmed | samtools view -bS - > ${sample_id}.bam
    """

    stub:
    """
    touch ${sample_id}.bam
    """
}