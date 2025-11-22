#!/usr/bin/env nextflow

process PLOTCORRELATION {
    label 'process_single'
    container 'ghcr.io/bf528/deeptools:latest'
    publishDir "${params.outdir}/correlation_plot", mode: 'copy'

    input: 
    path(npz)

    output:
    path "correlation_heatmap.png", emit: correlation_plot
    path "correlation_values.tab", emit: table

    script:
    """
    plotCorrelation \
        --corData ${npz} \
        --corMethod ${params.corrtype} \
        --whatToPlot heatmap \
        --plotNumbers \
        --plotTitle "Sample Correlation Heatmap" \
        -o correlation_heatmap.png \
        --outFileCorMatrix correlation_values.tab
    
    """

    stub:
    """
    touch correlation_heatmap.png
    touch correlation_values.tab
    """
}






