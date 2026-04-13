#!/bin/nu
 
let $out_dir = "build"
alias gcc = aarch64-unknown-linux-gnu-gcc

do -i { mkdir $out_dir }

# let $paths = ls ./sv-benchmarks/c/memsafety/*.c | $in.name | each { str substring ..(($in | str length) - 3) }
let $globs = [
  ./sv-benchmarks/c/memsafety,
  # ./sv-benchmarks/c/memsafety-ext,
  # ./sv-benchmarks/c/memsafety-ext2,
  # ./sv-benchmarks/c/memsafety-ext3
];
let $c_files = $globs
  | each --flatten {|x| ls $x}
  | where {|in| $in.name | str contains ".c" }
let $paths = $c_files
  | $in.name
  | each { str substring ..(($in | str length) - 3) }

$paths | par-each -t 15 {|$path|
# for $path in $paths {
  let $out_dir = ([$out_dir, ($path | path basename)] | path join)
  do -i {
    mkdir $out_dir
  }

  let $out_path = ([$out_dir, ($path | path basename)] | path join)

  let $old_c_file = ($path + ".c")
  let $c_file = $out_path + ".c"
  let $out_file = $out_path + ".out"
  let $gtirb_file = $out_path + ".gtirb"
  let $gts_file = $out_path + ".gts"
  let $elf_file = $out_path + ".elf"
  let $il_file = $out_path + "-output.il"
  let $il_file_after = $out_path + "-output-after.il"
  let $bpl_file = $out_path + ".bpl"
  let $sexp_file = $out_path + ".sexp"

  let $changed = (not ($c_file | path exists)) or ((open $old_c_file | sum) != (open $c_file | sum))

  do -i {
    rm $c_file
  }
  cp $old_c_file $c_file

  try {
    if $changed or not ($c_file | path exists) {
      gcc -O3 -include nondet.h $c_file -o $out_file
    }
    if $changed or not ($gtirb_file | path exists) {
      ddisasm $out_file --ir $gtirb_file
    }
    if $changed or not ($gts_file | path exists) {
      gtirb-semantics $gtirb_file $gts_file
    }
    if $changed or not ($elf_file | path exists) {
      aarch64-unknown-linux-gnu-readelf -s -r -W $out_file out+err> $elf_file
    }
    if $changed or not ($il_file| path exists) {
      basil --simplify --noif --dump-il $out_path -i $gts_file
    }

    if $changed or not ($sexp_file | path exists) {
      let $sexp = $"
\(load-il \"($il_file)\"\)
\(run-transforms \"split-memory-encoding\"\)
\(run-transforms \"memory-specification\"\)
\(run-transforms \"intra-function-summaries\"\)
\(dump-il \"($il_file_after)\"\)
\(dump-boogie \"($bpl_file)\"\)
      " | str trim;
      $sexp | save $sexp_file;
    }

    if $changed or not ($bpl_file | path exists) {
      bincaml script $sexp_file
    }
  } catch {
    do -i {
      rm -r $out_dir
    }
  }
}

print "Done"
