use crate::step::{Step, Tool};

/// CI steps on the order they are run
pub const PIPELINE: &[Step] = &[
    Step::cargo("fmt", &["fmt", "--all", "--check"]),
    Step::cargo(
        "check",
        &["check", "--workspace", "--all-targets", "--locked"],
    ),
    Step::cargo(
        "clippy",
        &[
            "clippy",
            "--workspace",
            "--all-targets",
            "--locked",
            "--",
            "-D",
            "warnings",
        ],
    ),
    Step::cargo("deny", &["deny", "--locked", "check"]),
    // Called directly: as `$CARGO machete` it takes "machete" for a path.
    Step {
        tool: Tool::Exec("cargo-machete"),
        ..Step::cargo("machete", &[])
    },
    Step::cargo(
        "test",
        &[
            "nextest",
            "run",
            "--workspace",
            "--locked",
            "--no-tests=warn",
        ],
    ),
    // nextest does not run doctests.
    Step::cargo("doctest", &["test", "--workspace", "--doc", "--locked"]),
    Step {
        env: &[("RUSTDOCFLAGS", "-D warnings")],
        ..Step::cargo("doc", &["doc", "--workspace", "--no-deps", "--locked"])
    },
];
