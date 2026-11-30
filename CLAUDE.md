<!-- GSD:project-start source:PROJECT.md -->
## Project

**Tempus**

Tempus es una CLI en Go para generar ficheros ICS (RFC 5545) diseñada específicamente para usuarios neurodivergentes (ADHD, ASD, Dislexia). Permite crear eventos de calendario únicos, en batch desde CSV/JSON/YAML, o a través de lenguaje natural, con features como spell-checking, alarmas adaptadas, detección de conflictos y soporte multiidioma. Los ficheros generados son compatibles con cualquier cliente de calendario estándar.

**Core Value:** Un usuario neurodivergente puede crear un evento de calendario correcto con el mínimo fricción posible — sin conocer la sintaxis ICS, sin lidiar con timezones complejos, y con recordatorios configurados automáticamente.

### Constraints

- **Compatibilidad**: No romper la API de comandos existente — flags y outputs deben mantenerse
- **Tests**: Coverage no debe bajar del 79% — cada cambio debe mantener o mejorar tests
- **Go modules**: Mantener `go.mod` limpio — no añadir dependencias innecesarias (`huh` ya está como dep)
- **RFC 5545**: Todos los ICS generados deben seguir siendo válidos — `tempus lint` como gate
- **Sin vendor lock-in**: Herramienta offline, sin deps de APIs externas de calendario
<!-- GSD:project-end -->

<!-- GSD:stack-start source:research/STACK.md -->
## Technology Stack

### Layout
- `main.go` is a thin entry point; commands live in `internal/cli/`, domain code in the other `internal/` packages. There is no `pkg/` directory: tempus is a CLI, not a library.
- Do not use `cobra-cli init` scaffolding: it generates a flat `cmd/` package that does not match this layout.
- Group packages by domain, not by file count: a package holding one 30-line file is too granular.

### Cobra commands
Each command is built by a `NewXxxCmd(app *App)` factory in `internal/cli/`: dependencies come in through `App` (no globals), flags are defined next to the command, and the `run*` functions are callable from tests with a test `App` and command.

### i18n
Keep the homegrown catalog in `internal/i18n`, with no go-i18n or x/text migration. The CLI has about 130 keys per locale and needs no pluralization; a parity test keeps the locales in sync.

### Env vars
`internal/config/config.go` binds `TEMPUS_*` env vars through Viper (`SetEnvPrefix`, `AutomaticEnv`, key replacer). Env overrides the config file, not command-line flags.

| Env Var | Config Key | Type |
|---------|-----------|------|
| `TEMPUS_TIMEZONE` | `timezone` | string |
| `TEMPUS_LANGUAGE` | `language` | string |
| `TEMPUS_OUTPUT_DIR` | `output_dir` | string |
| `TEMPUS_DATE_FORMAT` | `date_format` | string |
| `TEMPUS_TIME_FORMAT` | `time_format` | string |

### Interactive prompts
The wizards (`init`, `create -i`, `quick`) use `charmbracelet/huh`. Only `create -i` is covered end to end through a PTY harness (`internal/testutil/golden/wizard_pty_test.go`, `TERM=dumb` forces accessible mode); `init` and `quick` have no PTY test.
<!-- GSD:stack-end -->

<!-- GSD:workflow-start source:GSD defaults -->
## GSD Workflow Enforcement

Before using Edit, Write, or other file-changing tools, start work through a GSD command so planning artifacts and execution context stay in sync.

Use these entry points:
- `/gsd:quick` for small fixes, doc updates, and ad-hoc tasks
- `/gsd:debug` for investigation and bug fixing
- `/gsd:execute-phase` for planned phase work

Do not make direct repo edits outside a GSD workflow unless the user explicitly asks to bypass it.
<!-- GSD:workflow-end -->



<!-- GSD:profile-start -->
## Developer Profile

> Profile not yet configured. Run `/gsd:profile-user` to generate your developer profile.
> This section is managed by `generate-claude-profile` -- do not edit manually.
<!-- GSD:profile-end -->
