#!/bin/nu
 
let $time = "20.0s";
let $build_dir = "build"
let $globs = [
  ./sv-benchmarks/c/memsafety,
  ./sv-benchmarks/c/memsafety-ext,
  ./sv-benchmarks/c/memsafety-ext2,
  ./sv-benchmarks/c/memsafety-ext3
];
let $c_files = $globs
  | each --flatten {|x| ls $x}
  | where {|in| $in.name | str contains ".c" }
let $paths = $c_files
  | $in.name
  | each { str substring ..(($in | str length) - 3) }

print $"Running with timout of ($time)"
print $"------------------------------"

$paths | par-each {|$path|
  let $build_dir = ([$build_dir, ($path | path basename)] | path join)
  if ($build_dir | path exists | not $in) {
    print ($"(ansi purple)Skipping, path missing: (ansi reset) ($build_dir)")
    return
  }
  let $base_path = ([$build_dir, ($path | path basename)] | path join)

  let $bpl_file = $base_path + ".bpl"
  let $log_file = $base_path + ".log"

  try {
    timeout --kill-after=1.0s $time boogie /useArrayAxioms /proverOpt:SOLVER=cvc5 $bpl_file o+e> $log_file
  } catch {|e|
    print $"($bpl_file) (ansi red)Timeout or Error(ansi reset)"
  }

  let $unusual = not (cat $log_file | str contains "Boogie program verifier")

  if not $unusual {
    let $message = cat $log_file | grep "Boogie program verifier"
    print ($"($bpl_file) (ansi green)Ran to Completion(ansi reset) ($log_file) \n \t ($message)")
  } else {
    print ($"($bpl_file) (ansi green)Ran to Completion(ansi reset) ($log_file) \n \t (ansi yellow)(tail -n 1 $log_file)(ansi reset)")
  }
}

print "Done"
