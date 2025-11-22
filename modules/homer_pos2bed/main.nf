#!/usr/bin/env nextflow

process POS2BED {
    label 'process_single'
    container 'ghcr.io/bf528/homer_samtools:latest'
    publishDir "${params.outdir}/peaks_bed", mode: 'copy'

    input:
    tuple val(rep), path(peaks)

    output:
    tuple val(rep), path("${rep}_peaks.bed"), emit: bed

    script:
    """
    pos2bed.pl ${peaks} > ${rep}_peaks.bed
    """

    stub:
    """
    touch ${rep}_peaks.bed
    """
}


