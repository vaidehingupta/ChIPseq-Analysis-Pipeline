#!/usr/bin/env nextflow

include {FASTQC} from './modules/fastqc'
include {TRIM} from './modules/trimmomatic'
include {BOWTIE2_BUILD} from './modules/bowtie2_build'
include {BOWTIE2_ALIGN} from './modules/bowtie2_align'
include {SAMTOOLS_SORT} from './modules/samtools_sort'
include {SAMTOOLS_IDX} from './modules/samtools_idx'
include {SAMTOOLS_FLAGSTAT} from './modules/samtools_flagstat'
include {MULTIQC} from './modules/multiqc'
include {BAMCOVERAGE} from './modules/deeptools_bamcoverage'
include {MULTIBWSUMMARY} from './modules/deeptools_multibwsummary'
include {PLOTCORRELATION} from './modules/deeptools_plotcorrelation'
include {TAGDIR} from './modules/homer_maketagdir'
include {FINDPEAKS} from './modules/homer_findpeaks'
include {POS2BED} from './modules/homer_pos2bed'
include {BEDTOOLS_INTERSECT} from './modules/bedtools_intersect'
include {BEDTOOLS_REMOVE} from './modules/bedtools_remove'
include {ANNOTATE} from './modules/homer_annotatepeaks'
include {FIND_MOTIFS_GENOME} from './modules/homer_findmotifsgenome'
include {COMPUTEMATRIX} from './modules/deeptools_computematrix'
include {PLOTPROFILE} from './modules/deeptools_plotprofile'

workflow { 
    
    // Make a channel for the reads
    Channel.fromPath(params.samplesheet)
    | splitCsv( header: true )
    | map{ row -> tuple(row.name, file(row.path)) }
    | set { read_ch }

    // Quality control on the raw reads with FASTQC
    // Trim low-quality reads with TRIM 
    FASTQC(read_ch)
    TRIM(read_ch).trimmed.set { align_ch }

    // Build a Bowtie2 index for the reference genome and align the reads
    BOWTIE2_BUILD(params.genome)
    BOWTIE2_ALIGN(align_ch, BOWTIE2_BUILD.out.index, BOWTIE2_BUILD.out.name)

    // Sort and index BAM files using SAMTOOLS
    // Assess alignment statistics with SAMTOOLS FLAGSTAT
    SAMTOOLS_FLAGSTAT(BOWTIE2_ALIGN.out)
    SAMTOOLS_SORT(BOWTIE2_ALIGN.out)
    SAMTOOLS_IDX(SAMTOOLS_SORT.out)

    // Convert BAM files into bigWig files
    BAMCOVERAGE(SAMTOOLS_IDX.out)
    
    // Collect all QC results with MULTIQC
    multiqc_ch = FASTQC.out.zip
        .mix(TRIM.out.log.map { it[1] })
        .mix(SAMTOOLS_FLAGSTAT.out.map { it[1] })
        .collect()

    MULTIQC(multiqc_ch)

    // Create a matrix with the bigwig files with MULTIBWSUMMARY
    MULTIBWSUMMARY(BAMCOVERAGE.out.bigwig.map { it[1] }.collect())

    // Generate a plot of the distances between correlation coefficients with PLOTCORRELATION
    PLOTCORRELATION(MULTIBWSUMMARY.out.npz)

    // Make tag directory on BAM files with TAGDIR
    TAGDIR(BOWTIE2_ALIGN.out).set {tagdir_ch}

    // Split tag directories into IP and INPUT groups
    tagdir_ch.filter { sample_id, td -> sample_id.startsWith('IP') }.set {ip_ch}
    tagdir_ch.filter { sample_id, td -> sample_id.startsWith('INPUT') }.set {input_ch}

    // Pair IP and INPUT tag directories based on matching replicates
    paired_ch = ip_ch
    .map { sample_id, td -> 
        def rep = sample_id.replaceAll('IP_', '')
        tuple(rep, sample_id, td)
    }
    .join(
        input_ch.map { sample_id, td ->
            def rep = sample_id.replaceAll('INPUT_', '')
            tuple(rep, sample_id, td)
        }
    )
    .map { rep, ip_id, ip_td, input_id, input_td ->
        tuple(rep, ip_td, input_td)
    }

    // Find peaks on each of the TAG directories with FINDPEAKS
    FINDPEAKS(paired_ch)

    // Convert the HOMER peak text file into BED format
    POS2BED(FINDPEAKS.out)

    // Collect both replicate BED files for intersection
    bed_pairs = POS2BED.out.bed
        .map { rep, bed -> bed }
        .collect()
        .map { beds -> tuple(beds[0], beds[1]) }
    
    // Generate a set of reproducible peaks with BEDTOOLS_INTERSECT
    BEDTOOLS_INTERSECT(bed_pairs)

    // Filter peaks found in ENCODE blacklist regions with BEDTOOLS_REMOVE
    BEDTOOLS_REMOVE(BEDTOOLS_INTERSECT.out.repr, params.blacklist)

    // Annotate filtered peaks using HOMER
    ANNOTATE(BEDTOOLS_REMOVE.out.filtered_peaks, params.genome, params.gtf)

    // Perform motif enrichment analysis on the reproducible and filtered peaks using HOMER
    FIND_MOTIFS_GENOME(BEDTOOLS_REMOVE.out.filtered_peaks, params.genome)

    // Compute matrix for IP samples only (exclude INPUT samples)
    ip_bigwig_ch = BAMCOVERAGE.out.bigwig
        .filter { sample_id, bigwig -> sample_id.startsWith('IP') }
    
    COMPUTEMATRIX(ip_bigwig_ch, params.ucsc_genes)

    // Generate a signal intensity plot from the IP samples 
    PLOTPROFILE(COMPUTEMATRIX.out.matrix)

}