use std::process::ExitCode;

use clap::builder::PossibleValuesParser;
use clap::{Parser, Subcommand};

use xtask::ci::ci;
use xtask::pipeline::PIPELINE;

/// Project automation
#[derive(Parser)]
#[command(bin_name = "cargo xtask")]
struct Cli {
    #[command(subcommand)]
    command: Command,
}

#[derive(Subcommand)]
enum Command {
    /// Run the pipeline, or only the named steps
    Ci {
        /// Stop at the first failure; later steps show as skipped
        #[arg(long)]
        fail_fast: bool,
        /// Steps to run, always in pipeline order [default: all]
        #[arg(
            value_name = "STEP",
            value_parser = PossibleValuesParser::new(PIPELINE.iter().map(|step| step.name)),
        )]
        steps: Vec<String>,
    },
    /// List the pipeline steps
    List,
}

fn main() -> ExitCode {
    match Cli::parse().command {
        Command::Ci { fail_fast, steps } => ci(fail_fast, &steps),
        Command::List => {
            for step in PIPELINE {
                println!("{:<14} {}", step.name, step.display());
            }
            ExitCode::SUCCESS
        }
    }
}
