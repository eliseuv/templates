use std::env;

pub(crate) enum Tool {
    Cargo,
    Exec(&'static str),
}

/// One pipeline step: a command run from the workspace root.
pub struct Step {
    pub name: &'static str,
    pub(crate) tool: Tool,
    pub(crate) args: &'static [&'static str],
    pub(crate) env: &'static [(&'static str, &'static str)],
}

impl Step {
    pub(crate) const fn cargo(name: &'static str, args: &'static [&'static str]) -> Self {
        Step {
            name,
            tool: Tool::Cargo,
            args,
            env: &[],
        }
    }

    pub(crate) fn program(&self) -> String {
        match self.tool {
            // The cargo that launched xtask, so the toolchain matches.
            Tool::Cargo => env::var("CARGO").unwrap_or_else(|_| "cargo".into()),
            Tool::Exec(program) => program.into(),
        }
    }

    /// The command as a shell line, for logs and `cargo xtask list`.
    pub fn display(&self) -> String {
        let tool = match self.tool {
            Tool::Cargo => "cargo",
            Tool::Exec(program) => program,
        };
        let env: String = self
            .env
            .iter()
            .map(|(key, value)| format!("{key}='{value}' "))
            .collect();
        format!("{env}{tool} {}", self.args.join(" "))
            .trim_end()
            .to_string()
    }
}
