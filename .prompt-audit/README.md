# Agente incluido

Esta carpeta contiene todo lo del agente de auditoría de prompts: los ejecutables
autónomos, los lanzadores, la configuración del proyecto y el registro de prompts.
El proyecto del trabajador vive en la raíz del repositorio, sin mezclarse con esto.

## Contenido

- `bin/<sistema>/<arquitectura>/prompt-audit[.exe]` — binarios del agente para
  Windows, Linux y macOS (`amd64` y `arm64`). No requieren instalar nada.
- `prompt-audit` / `prompt-audit.cmd` — lanzadores que los hooks invocan; localizan
  la raíz del repo con Git y ejecutan el binario de la plataforma.
- `project.json` — configuración del proyecto (nombre, organización, herramientas
  habilitadas, redacción). `"local_store": true` activa el modo registro-en-el-repo.
- `config.example.json` — ejemplo de configuración.
- `registry/<usuario>.jsonl` — los prompts registrados, **versionados y commiteados**.
  Un archivo por usuario, con `merge=union` para que no choquen entre trabajadores.

## Dónde se guardan los datos

- **Registro** (`registry/`): dentro del repo, se sube en los commits. Es lo que la
  empresa revisa.
- **Respaldo** (`local-store/`): **ignorado por Git**, es la fuente de verdad local
  e inmune a operaciones de Git; desde aquí se reconstruye el registro sin perder
  nada. No se sube.
- **Reporte** (`report.html`): artefacto local que genera `report`; ignorado por Git.

Solo se guarda el **prompt del usuario** (nunca respuestas de la IA), redactado, y
solo de sesiones enviadas desde este repositorio y posteriores al clon.

## Activar el registro en un clon nuevo (importante para Codex)

Al clonar, el registro se activa instalando un pequeño hook `pre-commit`. Esto
ocurre **automáticamente** con Claude Code y Copilot en su primer prompt. Pero
**Codex no llama al agente por sí solo** (exige confiar cada hook a mano), así que
un trabajador que use **solo Codex** debe activar el registro una vez tras clonar:

```powershell
.\.prompt-audit\prompt-audit.cmd init
```

En Linux/macOS: `./.prompt-audit/prompt-audit init`. Es **un solo comando, una sola
vez por clon**. A partir de ahí, cada commit del trabajador incluye sus prompts
(Codex, Claude y Copilot) automáticamente. Correr `report`, `log` o `status`
también activa el clon. Sin este paso, los prompts de Codex de ese trabajador no se
guardan ni se suben.

## Comandos (opcionales)

Desde la raíz del repositorio, en Windows:

```powershell
.\.prompt-audit\prompt-audit.cmd report   # genera .prompt-audit/report.html
.\.prompt-audit\prompt-audit.cmd log      # lista los prompts en la terminal
.\.prompt-audit\prompt-audit.cmd status   # resumen
```

En Linux/macOS use `./.prompt-audit/prompt-audit …`. Los hooks (`.claude/`,
`.github/hooks/`) llaman al lanzador automáticamente; estos comandos son solo para
revisar o depurar.

`bin/SHA256SUMS` permite comprobar los binarios incluidos. Para recompilarlos se usa
el código fuente Go del agente, que se conserva por separado (esta plantilla mínima
no lo incluye).
