use clap::Parser;

#[derive(Parser, Debug)]
#[command(version, about, long_about = None)]
struct Args {
    #[arg(short, long)]
    code_dir: std::path::PathBuf,
}

fn main() {
    let args = Args::parse();
    let dir = std::fs::read_dir(args.code_dir).unwrap();
    for item in dir {
        let Ok(item) = item else { continue };
    }
}
