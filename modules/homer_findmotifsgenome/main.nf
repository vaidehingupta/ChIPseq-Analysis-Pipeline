#!/usr/bin/env nextflow

process FIND_MOTIFS_GENOME {
    label 'process_high'
    container 'ghcr.io/bf528/homer_samtools:latest'
    publishDir "${params.outdir}/motif_analysis", mode: 'copy'

    input: 
    path(filtered_peaks)
    path(genome)

    output: 
    path("motifs/"), emit: motif_results

    script: 
    """
    findMotifsGenome.pl ${filtered_peaks} \
        ${genome} \
        motifs/ \
        -size 200 \
        -mask
    """

    stub:
    """
    mkdir motifs
    """
}


