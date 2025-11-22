#!/usr/bin/env nextflow

// Ensure that multiqc collects the outputs from FastQC, Trimmomatic and flagstat.

process MULTIQC {
    label "process_low"
    container "ghcr.io/bf528/multiqc:latest"
    publishDir "${params.outdir}/multiqc", mode: "copy"

    input: 
    path(qc_files)

    output:
    path("multiqc_report.html"), emit: html

    shell:
    """
    multiqc .
    """

    stub:
    """
    touch multiqc_report.html
    """
}