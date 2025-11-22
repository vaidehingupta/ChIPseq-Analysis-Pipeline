#!/usr/bin/env nextflow

process MULTIBWSUMMARY {
    label 'process_single'
    container 'ghcr.io/bf528/deeptools:latest'
    publishDir "${params.outdir}/bw_matrix", mode: 'copy'

    input:
    path(bigwig)

    output: 
    path "bw_all.npz", emit: npz

    script:
    """
    multiBigwigSummary bins -b $bigwig -o bw_all.npz --outRawCounts bw_all.tab
    """

    stub:
    """
    touch bw_all.npz
    """
}