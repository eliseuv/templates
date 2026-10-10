use std::io::ErrorKind;
use std::path::{Path, PathBuf};
use std::process::{Command, ExitCode};
use std::time::{Duration, Instant};

use crate::pipeline::PIPELINE;
use crate::step::Step;

enum Outcome {
    Passed,
    Failed(String),
    Skipped,
}

/// `names` must already be valid step names; clap checks them against `PIPELINE`.
pub fn ci(fail_fast: bool, names: &[String]) -> ExitCode {
    // Filtering the pipeline keeps named steps in pipeline order and drops duplicates.
    let selected: Vec<&Step> = PIPELINE
        .iter()
        .filter(|step| names.is_empty() || names.iter().any(|name| name == step.name))
        .collect();

    let root = workspace_root();
    let started = Instant::now();
    let mut results: Vec<(&Step, Outcome, Duration)> = Vec::new();
    let mut stop = false;
    for (index, step) in selected.iter().enumerate() {
        if stop {
            results.push((step, Outcome::Skipped, Duration::ZERO));
            continue;
        }
        println!(
            "\n==> [{}/{}] {}: {}",
            index + 1,
            selected.len(),
            step.name,
            step.display()
        );
        let step_started = Instant::now();
        let outcome = run(step, &root);
        let elapsed = step_started.elapsed();
        match &outcome {
            Outcome::Passed => println!("==> {} ok in {}", step.name, format_duration(elapsed)),
            Outcome::Failed(reason) => {
                println!(
                    "==> {} FAILED in {}: {reason}",
                    step.name,
                    format_duration(elapsed)
                );
                stop = fail_fast;
            }
            Outcome::Skipped => {}
        }
        results.push((step, outcome, elapsed));
    }

    summarize(&results, started.elapsed())
}

fn run(step: &Step, root: &Path) -> Outcome {
    let program = step.program();
    let status = Command::new(&program)
        .args(step.args)
        .envs(step.env.iter().copied())
        .current_dir(root)
        .status();
    match status {
        Ok(status) if status.success() => Outcome::Passed,
        Ok(status) => Outcome::Failed(status.to_string()),
        Err(error) if error.kind() == ErrorKind::NotFound => {
            Outcome::Failed(format!("{program} not found; run inside `nix develop`"))
        }
        Err(error) => Outcome::Failed(format!("could not start {program}: {error}")),
    }
}

fn summarize(results: &[(&Step, Outcome, Duration)], total: Duration) -> ExitCode {
    let width = results
        .iter()
        .map(|(step, ..)| step.name.len())
        .chain(["total".len()])
        .max()
        .unwrap_or(0);
    println!("\n==> summary");
    for (step, outcome, elapsed) in results {
        let (status, time) = match outcome {
            Outcome::Passed => ("ok", format_duration(*elapsed)),
            Outcome::Failed(_) => ("FAIL", format_duration(*elapsed)),
            Outcome::Skipped => ("skipped", "-".into()),
        };
        println!("  {:<width$}  {status:<7}  {time:>7}", step.name);
    }
    println!(
        "  {:<width$}  {:<7}  {:>7}",
        "total",
        "",
        format_duration(total)
    );

    let failed: Vec<_> = results
        .iter()
        .filter(|(_, outcome, _)| matches!(outcome, Outcome::Failed(_)))
        .map(|(step, ..)| step.name)
        .collect();
    if failed.is_empty() {
        println!("\nall {} steps passed", results.len());
        ExitCode::SUCCESS
    } else {
        println!("\nfailed: {}", failed.join(", "));
        ExitCode::FAILURE
    }
}

fn workspace_root() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR"))
        .parent()
        .expect("xtask lives one level below the workspace root")
        .to_path_buf()
}

fn format_duration(duration: Duration) -> String {
    let seconds = duration.as_secs_f64();
    if seconds < 60.0 {
        format!("{seconds:.1}s")
    } else {
        let whole = duration.as_secs();
        format!("{}m{:02}s", whole / 60, whole % 60)
    }
}
