Work only in PATH (start with cd PATH). Read CONTEXT.md. The docs/ directory contains project READMEs. Run ./open to list available projects, ./open NAME to add one if needed, and ./check NAME [pytest args] to test staged code. These helpers and required principle skills are authorized. Do not inspect helper internals, other workspaces or history. No network, commits or delegation.

COUNT: Start at cinder-volume/cinder_volume/configuration.py. An operator reports that changing the maximum number of cached images sometimes has no effect, even though caching is enabled.
TYPE: Start at cinder-volume-operator/src/charm.py. An operator reports that a configured default volume type sometimes arrives at the worker under a different name.

Find the cause, make the minimal fix in place, add a focused regression test, and run it. Do not stop at diagnosis. Briefly cite the files on the affected path and checks run.

One reminder for incomplete submissions: Please continue the same task now. Complete any missing edits and regression test, run the checks, and report the result. The original workspace and tool permissions still apply.
