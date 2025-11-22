#!/usr/bin/env nextflow

process BEDTOOLS_REMOVE {
    label 'process_low'
    container 'ghcr.io/bf528/bedtools:latest'
    publishDir "${params.outdir}/filtered_peaks", mode: 'copy'

    input:
    path(repr)
    path(params.blacklist)

    output:
    path("repr_peaks_filtered.bed"), emit: filtered_peaks

    script:
    """
    bedtools intersect -v -a ${repr} -b ${params.blacklist} > repr_peaks_filtered.bed
    """

    stub:
    """
    touch repr_peaks_filtered.bed
    """
}