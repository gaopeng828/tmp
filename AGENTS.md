# Repository Guidelines

## Project Structure & Module Organization
This repository is organized for RTL development and simulation:
- `rtl/`: synthesizable Verilog/SystemVerilog modules (one primary module per file).
- `tb/`: testbenches, drivers, monitors, and checkers.
- `sim/`: simulator scripts, filelists, and generated wave/config files.
- `scripts/`: helper automation (build, lint, regression).
- `docs/`: interface notes, timing assumptions, and architecture diagrams.

Keep module boundaries clean: datapath/control in separate files when practical, and place shared constants in a dedicated include file under `rtl/include/`.

## Build, Test, and Development Commands
Use Make targets as the primary interface:
- `make lint`: run Verilator lint checks on RTL and testbench sources.
- `make sim`: compile and run the default testbench.
- `make test TEST=<name>`: run a specific test (example: `make test TEST=alu_random`).
- `make regress`: run the full regression suite.
- `make clean`: remove generated simulation artifacts.

If `Makefile` is not present yet, add one first and keep command names stable.

## Coding Style & Naming Conventions
- Indentation: 2 spaces, no tabs.
- File names: `snake_case.sv` (example: `axi_lite_slave.sv`).
- Modules: `snake_case`; parameters: `UPPER_SNAKE_CASE`; signals: `snake_case`.
- Clocks/resets: `clk`, `rst_n` (active-low reset explicitly suffixed `_n`).
- Use `always_comb`, `always_ff`, and `logic` in SystemVerilog code; avoid implicit nets (`default_nettype none`).

Run formatting/lint checks before opening a PR.

## Testing Guidelines
- Place testbenches in `tb/` as `<module>_tb.sv`.
- Name directed tests clearly (example: `fifo_overflow_tb.sv`).
- Include at least one reset test, one nominal-flow test, and one corner-case test per module.
- Track functional coverage for critical interfaces and require regressions to pass before merge.

## Commit & Pull Request Guidelines
No project history is available yet, so use this convention:
- Commit format: `type(scope): summary` (example: `feat(fifo): add programmable almost_full`).
- Keep commits focused and buildable.
- PRs should include: purpose, design impact, verification evidence (`make lint`, `make regress` output), and waveform screenshots only when behavior/timing is discussed.

## Security & Configuration Tips
- Do not commit proprietary test vectors, licensed IP, or tool license files.
- Ignore generated artifacts (`*.vcd`, `*.wlf`, simulator work dirs) via `.gitignore`.
