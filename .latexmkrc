## Choose TeX engine for PDF generation
$pdf_mode = 1; # pdflatex
# $pdf_mode = 5; # xelatex

## Determine compiler flags for different versions.
if (($ENV{'LATEX_MODE'} // '') eq 'ONLINE') {
    print "--- Building: ONLINE version ---\n";
    set_tex_cmds("--shell-escape --file-line-error -interaction=nonstopmode %O \"\\def\\ONLINEVERSION{1} \\input{%S}\"");
} else {
    print "--- Building: PRINT version ---\n";
    set_tex_cmds("--shell-escape --file-line-error -interaction=nonstopmode %O %S");
}

## Change default `biber` call to help catch errors faster/clearer.
$biber = "biber --validate-datamodel %O %S";

## Show used CPU time.
$show_time = 1;

## Extra extensions of files to remove in a clean-up (`latexmk -c`)
$clean_ext = 'synctex.gz synctex.gz(busy)';
## Delete .bbl file in a clean-up if the bibliography file exists
$bibtex_use = 1.5;

## Keep exported PDFs from Inkscape SVGs when cleaning with `latexmk -C`
$cleanup_includes_cusdep_generated = 0;

## Write all auxiliary files in a separate directory
$aux_dir = '.aux';

## Match source directory structure inside $aux_dir for \include files
print `find . -maxdepth 2 -type f -name "*.tex" |
    sed -nE 's|\\./(.*)/.*|\\1|p' | sort -u |
    xargs -I {} mkdir -pv "$aux_dir"/{}`;
mkdir "$aux_dir" unless -d "$aux_dir";
mkdir "$aux_dir/memoize" unless -d "$aux_dir/memoize";

## Add figure and resource directories to TEXINPUTS
ensure_path('TEXINPUTS', './figures/', './figures/inkscape/', './resources/');

## Automatically export Inkscape .svg files to vector .pdf when missing or updated
add_cus_dep('svg', 'pdf', 0, 'svg2pdf');
sub svg2pdf {
    my $base = $_[0];
    if (!-f "$base.svg" && -f "figures/inkscape/$base.svg") {
        $base = "figures/inkscape/$base";
    }
    return system(
        'inkscape',
        "$base.svg",
        '--export-type=pdf',
        "--export-filename=$base.pdf"
    );
}

## Trigger one rerun when memoize records new externs, and ignore .mmz.log as a source dep
push @generated_exts, 'mmz', 'mmz.log';
add_hook('after_xlatex_analysis', \&mmz_analyze);
sub mmz_analyze {
    my $mmz_file = "$aux_dir1$$Pbase.mmz";
    return 0 unless -e $mmz_file && test_gen_file_time($mmz_file);
    rdb_remove_files($rule, "$mmz_file.log");
    open(my $fh, '<', $mmz_file) or return 0;
    while (<$fh>) {
        if (/^\\mmzNewExtern\s*\{/) {
            $$Pout_of_date = 1;
            last;
        }
    }
    close $fh;
    return 0;
}
