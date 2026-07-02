# Comparación de herramientas de desarrollo asistido por IA: Codex vs Antigravity

---

## 1. Qué es cada una

**OpenAI Codex** es un agente de código construido sobre la familia de modelos GPT-5.x-Codex (actualmente GPT-5.5 / GPT-5.3-Codex), pensado originalmente para programar y hoy extendido a "casi cualquier tarea de computadora": hojas de cálculo, documentos, navegación web, automatizaciones. Corre en cuatro superficies conectadas por una misma cuenta: CLI de código abierto (Rust), app de escritorio (macOS/Windows), extensión de IDE (VS Code/JetBrains) y la nube vía ChatGPT.

**Google Antigravity** es una plataforma de desarrollo "agent-first" construida sobre Gemini 3 Pro / Gemini 3.5 Flash. En su versión 2.0 (mayo 2026) dejó de ser solo un fork de VS Code con agente integrado, y pasó a ser un ecosistema de 4 superficies que comparten un mismo "agent harness": la app standalone (Manager View, centro de mando para orquestar agentes en paralelo), el Antigravity IDE (fork de VS Code), un CLI escrito en Go, y un SDK para correr agentes en infraestructura propia.

---

## 2. Tabla comparativa

| Criterio | **OpenAI Codex** | **Google Antigravity** |
|---|---|---|
| **Modelo base** | GPT-5.5 / GPT-5.3-Codex (familia optimizada para ingeniería de software vía RL) | Gemini 3 Pro / Gemini 3.5 Flash, con soporte también para Claude y modelos abiertos |
| **Filosofía de producto** | Agente que ejecuta tareas de principio a fin (PRs, refactors, migraciones) y se extiende a tareas de "conocimiento" en general | El desarrollador pasa a ser "Mission Controller": describe el objetivo y el agente planea, ejecuta, verifica visualmente y despliega |
| **Superficies** | CLI open source (Rust, +67.000 estrellas en GitHub), app de escritorio (macOS/Windows), extensión IDE, web/ChatGPT, ejecución en sandbox de nube | App standalone (Manager View), Antigravity IDE (fork de VS Code), CLI en Go, SDK para agentes propios |
| **Verificación visual** | Navegador integrado dentro de la app para comentar directamente sobre páginas y guiar al agente en tareas frontend | Subagente de navegador (Chrome real) que interactúa con la UI que está construyendo: hace clic, llena formularios, saca capturas y corrige solo si algo falla |
| **Orquestación en paralelo** | Subagentes coordinados por un manager, con *worktrees* integrados para que varios agentes trabajen sobre el mismo repo sin pisarse | Manager View para orquestar hasta 5 agentes en paralelo entre distintos workspaces, con notificaciones estilo bandeja de entrada |
| **Automatizaciones** | Tareas que el agente programa para sí mismo y retoma automáticamente (incluso días/semanas después); memoria de contexto entre sesiones; integraciones con Slack, Gmail, Notion | *Scheduled Tasks* tipo cron (ej. agente diario de actualización de dependencias); cada corrida programada usa un *worktree* aislado |
| **Seguridad** | "Codex Security": modela amenazas de un repo, busca vulnerabilidades y las prueba en sandbox (proyecto Aardvark); créditos gratis para proyectos open source | Ejecución 100% local con Ollama u otros runners para código propietario que no debe salir de la máquina |
| **Modelo de costos** | Facturación por créditos basada en tokens (desde abril 2026): input × tarifa + input cacheado (~1/10 del costo) + output. Una tarea típica consume entre 5 y 45 créditos, sin estimación previa exacta | Free tier limitado; plan Ultra desde ~USD 100/mes con 5x más uso que el plan Pro. El pricing cambió varias veces desde el lanzamiento, generando quejas frecuentes en la comunidad |
| **Adopción / madurez** | +2 millones de usuarios semanales activos a marzo 2026; ecosistema de más de 90 plugins nuevos (Jira, GitLab, CircleCI, Notion, etc.) | Relanzada como 2.0 en mayo 2026; todavía consolidando límites de uso y modelo de precios |
| **Integración de ecosistema** | Fuerte integración con herramientas de terceros vía plugins/MCP | Integración nativa con Google Workspace (Sheets, Docs, Drive, Calendar) y Google Cloud |
| **Calidad de código en comparativas ciegas** | Prioriza velocidad y eficiencia de tokens; en revisiones ciegas de calidad pierde frente a Claude Code aprox. 2 a 1, lo que a veces exige una ronda extra de revisión | No hay datos públicos de comparativas ciegas equivalentes; su fortaleza reportada está más en verificación visual que en pulido de código en el primer intento |
| **Punto débil principal** | Sin estimación de costo previa a ejecutar una tarea; consumo de créditos poco predecible en sesiones largas | Límites de uso más restrictivos y cambios de pricing frecuentes; en codebases legacy muy grandes el agente puede perder contexto |

---

## 3. Fortalezas por tipo de tarea

| Tarea | Herramienta recomendada | Por qué |
|---|---|---|
| Refactors grandes / múltiples archivos en backend | **Codex** | CLI scriptable, eficiente en tokens, buen manejo de tareas largas en background |
| Verificar que un flujo de UI (login, checkout, formulario) funcione realmente en pantalla | **Antigravity** | El subagente de navegador prueba la app como lo haría un usuario, con capturas de evidencia |
| Automatizar tareas recurrentes de mantenimiento (dependencias, tests, PRs) | **Codex** | Automatizaciones con memoria entre sesiones y programación de tareas futuras |
| Proyectos ya integrados al ecosistema Google (Sheets, Drive, Cloud) | **Antigravity** | Integración nativa, sin necesidad de conectores externos |
| Trabajo 100% desde terminal, con control fino del agente | **Codex** | CLI open source en Rust, altamente configurable (`AGENTS.md`, permisos, etc.) |
| Código propietario que no puede salir de la máquina | **Antigravity** | Soporta ejecución local completa con modelos abiertos vía Ollama |

---

## 4. Conclusión

Codex y Antigravity no son mutuamente excluyentes — de hecho, varios reportes de uso en 2026 muestran equipos combinando ambas herramientas según la tarea. **Codex** brilla en tareas de backend bien delimitadas, automatización de mantenimiento y eficiencia de costos por token, apoyado en un CLI abierto muy scriptable. **Antigravity** brilla en tareas donde la verificación visual real importa (frontend, flujos de usuario) y en equipos que ya viven dentro del ecosistema Google.

Para un flujo de trabajo como el tuyo (Flutter + Supabase, con configuraciones de Android/iOS y políticas RLS que suelen ser tediosas de depurar), **Codex** probablemente rinda mejor para tareas de backend y configuración repetitiva vía CLI, mientras que **Antigravity** puede ser más útil al validar que una pantalla de Flutter (compilada a Web, por ejemplo) realmente se vea y funcione como se espera antes de darla por terminada.
