#!/usr/bin/env nextflow

process PLOTPROFILE {
    label 'process_low'
    container 'ghcr.io/bf528/deeptools:latest'
    publishDir "${params.outdir}/signal_plots", mode: 'copy'

    input: 
    tuple val(sample_id), path(matrix)

    output: 
    tuple val(sample_id), path("${sample_id}_profile.png"), emit: signal_plot

    script:
    """
    plotProfile \
        -m ${matrix} \
        -o ${sample_id}_profile.png \
        --perGroup \
        --plotTitle "${sample_id} Signal Profile"
    
    """

    stub:
    """
    touch ${sample_id}_profile.png
    """
}