# ANJPT-OS · Gogs Personalizado

> Fork de [Gogs](https://github.com/gogs/gogs) adaptado como controlador de versiones privado para la organización **Made in Code** (madeincode.online), con un tema visual Cyberpunk/Synthwave completo llamado **ANJPT-OS**.

---

## Estado del proyecto

| Área | Estado |
|---|---|
| Tema visual ANJPT-OS (CSS Cyberpunk) | ✅ Completado |
| Configuración Docker local | ✅ Completado |
| Repositorio de trabajo de prueba (`anjpt-os`) | ✅ Activo |
| Inyección CSS vía `custom/` de Gogs | ✅ Activo |
| Refactorización y limpieza del repositorio | 🔄 En curso |
| Integración Discord Webhook (notificaciones) | 🔧 Pendiente |
| CI/CD con Jenkins | 🔧 Pendiente |
| Variables de entorno para producción | 🔧 Pendiente |

---

## Arquitectura del proyecto

Este proyecto está compuesto por dos capas bien diferenciadas:

### 1. Capa de aplicación (código fuente de Gogs)

El código Go del servidor Gogs vive en la raíz del repositorio. No se modifica directamente; las personalizaciones se inyectan mediante el mecanismo `custom/` propio de Gogs.

```
/
├── cmd/               # Punto de entrada del binario Gogs
├── internal/          # Lógica de negocio, modelos, controladores
├── public/            # Assets estáticos originales de Gogs (CSS, JS, imágenes)
│   └── css/
│       └── cyberpunk.css  # Versión v0.1 del tema (OBSOLETA, ver nota abajo)
├── templates/         # Plantillas HTML originales de Gogs
├── conf/              # Configuración por defecto de Gogs
├── custom/            # ⭐ Punto de inyección de personalizaciones
│   ├── conf/
│   │   └── app.ini         # Configuración base de ejemplo (plantilla)
│   └── templates/
│       └── inject/
│           └── head.tmpl   # Inyecta el CSS personalizado en el <head>
└── docker-compose.yml # Entorno de desarrollo local
```

### 2. Capa de datos en tiempo de ejecución (`gogs-data/`)

Este directorio es el volumen montado por Docker. Contiene la instancia activa de Gogs con sus datos reales. **Esta es la fuente de verdad del tema visual.**

```
gogs-data/
├── git/               # Datos de los repositorios Git
├── ssh/               # Claves SSH del servidor (generadas automáticamente)
└── gogs/
    ├── conf/
    │   └── app.ini    # ⭐ Configuración ACTIVA del servidor
    ├── gogs.db        # Base de datos SQLite
    ├── public/
    │   └── css/
    │       └── cyberpunk.css  # ⭐ VERSIÓN ACTIVA del tema (v1.0+, 1700+ líneas)
    └── templates/
        └── inject/
            └── head.tmpl      # Carga el CSS personalizado
```

---

## Tema visual ANJPT-OS

El tema sobreescribe el framework **Semantic UI** (usado por Gogs nativamente) mediante selectores CSS de alta especificidad e `!important`. La estrategia es **no-destructiva**: no se modifica el código fuente de Gogs, todo se inyecta vía la carpeta `custom/` y el volumen de datos.

### Paleta de colores

| Variable CSS | Valor | Uso |
|---|---|---|
| `--c-cyan` | `#25BCFF` | Color principal, enlaces, texto técnico |
| `--c-blue` | `#1781E8` | Bordes, detalles técnicos |
| `--c-purple` | `#9223FF` | Separadores, acento secundario |
| `--c-magenta` | `#E62DE8` | Pestañas activas, avisos |
| `--c-hotpink` | `#FF0DC0` | Hover, íconos destacados, CTA |
| `--bg-absoluto` | `#050505` | Fondo global |
| `--bg-paneles` | `#0d0d12` | Panels, segmentos, dropdowns |
| `--bg-secundario` | `#15151c` | Cabeceras de tablas, menús internos |
| `--texto-base` | `#e0f2fe` | Texto principal (blanco cian) |
| `--texto-mutado` | `#6b8eb3` | Fechas, texto secundario |

### Tipografía

- **JetBrains Mono** (Google Fonts) — toda la interfaz usa tipografía monoespaciada técnica.

### Secciones del CSS completadas (33 bloques)

1. Base y tipografía general
2. Protección de iconos (escudo anti-roturas de Semantic UI)
3. Estructuras, contenedores y paneles
4. Barra de navegación superior
5. Pestañas (tabs)
6. Menú desplegable (dropdown / login)
7. Botones e inputs de formulario
8. Listados básicos de tablas
9. Visor de código (sintaxis con colores)
10. Panel principal (dashboard) y cajas
11. Iconos especiales (estrellas neón)
12. Correcciones finales vía inspector HTML
13. Cabecera de repositorio y selector de ramas
14. Desplegable de ramas y visor de archivos
15. Incidencias y botones de estado
16. Corrección definitiva de desplegables (ordenar y filtros)
17. Pantalla Explorar y mega iconos
18. Formularios globales y checkboxes
19. Aniquilación del fondo blanco en código
20. Panel de estadísticas (Commits / Ramas / Releases)
21. Menú secundario (botones de archivos y rutas)
22. Alineación cabecera repositorio
24. Alineación total y eliminación de huecos
25. Bordes de la descripción del repositorio
26. URL de clonación y menú de ramas
27. Botones de clonación (estilo recto)
28. Fix definitivo botones de archivo (#file-buttons)
29. Footer del sistema (telemetría ANJPT-OS)
30. Menú lateral (configuración y ajustes)
31. Editor de código CodeMirror (Dark Mode completo)
32. Vista de diferencias (Diff View)
33. Vista de diferencias extrema (fix completo)

---

## Regla de oro del CSS

> El código CSS en `gogs-data/gogs/public/css/cyberpunk.css` es **estable y no debe ser refactorizado de forma masiva**. Gogs usa Semantic UI que inyecta estilos mediante pseudo-elementos (`::before`, `::after`), sombras (`box-shadow`) y contenedores flotantes. Cualquier cambio debe analizar primero el DOM renderizado antes de modificar selectores.

---

## Entorno de desarrollo

### Requisitos

- Docker Desktop
- Git

### Levantar el entorno local

```bash
docker compose up -d
```

Gogs queda disponible en: `http://localhost:3000`

### Detener el entorno

```bash
docker compose down
```

### Aplicar cambios al CSS

El archivo activo del tema se encuentra en:

```
gogs-data/gogs/public/css/cyberpunk.css
```

Los cambios son efectivos inmediatamente después de guardar. No es necesario reiniciar Docker, solo refrescar el navegador (Ctrl+Shift+R para limpiar caché).

---

## Configuración activa del servidor

El archivo `gogs-data/gogs/conf/app.ini` contiene la configuración activa. Los valores más relevantes:

| Clave | Valor actual |
|---|---|
| Base de datos | SQLite3 (`/data/gogs/gogs.db`) |
| Puerto HTTP | 3000 |
| Puerto SSH | 10022 |
| Email | Deshabilitado |
| Registro público | Habilitado (con captcha) |

> ⚠️ **Para producción**, actualizar `DOMAIN`, `EXTERNAL_URL`, deshabilitar el registro público y configurar un servidor de email.

---

## Ecosistema Made in Code

Este proyecto forma parte del ecosistema `madeincode.online`:

- **Dashboard de gestión:** https://dashboard.madeincode.online/home
- **Repositorio espejo (Gogs propio):** http://gogs.madeincode.online/GgogsMIC/Gogs-customizado.git
- **Repositorio GitHub (principal):** https://github.com/SirGeorge-ux/gogs-asociacion

### Notificaciones (Discord Webhook)

Tras implementar funcionalidades importantes o subir código crítico, notificar vía el webhook de Discord del proyecto (ver `.agents/workflows/customizar-gogs.md` para el endpoint).

---

## Tareas pendientes

### Corto plazo
- [ ] Variables de entorno para producción (dominio, email, SMTP)
- [ ] Deshabilitar registro público en producción (`[auth] DISABLE_REGISTRATION = true`)
- [ ] Sincronizar `custom/templates/inject/head.tmpl` con la versión de `gogs-data/` (hay divergencia de ruta)
- [ ] Eliminar o consolidar `public/css/cyberpunk.css` (versión obsoleta v0.1)

### Medio plazo
- [ ] Integración Discord Webhook para notificaciones automáticas de push
- [ ] Pipeline CI/CD con Jenkins
- [ ] Configurar Gogs como servidor SSH de producción

### Largo plazo
- [ ] Página de login personalizada con branding ANJPT-OS
- [ ] Página de error 404/500 personalizada
- [ ] Explorar soporte para avatares y logotipos de organización personalizados

---

## Archivos pendientes de revisión / limpieza

| Archivo | Motivo de revisión |
|---|---|
| `public/css/cyberpunk.css` | Versión obsoleta v0.1 del tema. El tema activo vive en `gogs-data/`. Candidato a eliminación o marcado como archivo de referencia histórico. |
| `CAMBIOS_GOGS.md` | Archivo creado pero vacío. Rellenar con el historial de cambios o eliminar. |
| `personalizacion/NOTAS-BRANDING.md` | Archivo vacío. Rellenar o eliminar. |
| `personalizacion/NOTAS-INTEGRACIONES.md` | Archivo vacío. Rellenar o eliminar. |
| `custom/templates/inject/head.tmpl` | Usa `{{AppSubUrl}}/css/cyberpunk.css` (ruta relativa con variable de template). La versión activa en `gogs-data/templates/inject/head.tmpl` usa `/css/cyberpunk.css` (ruta absoluta). Verificar cuál es la correcta para el entorno de producción. |
| `test-proyecto/` | Repositorio Git de prueba local. No forma parte del código fuente. Decidir si se incluye en `.gitignore`. |

---

## Testing

Este proyecto tiene una suite de tests propia dividida en tres niveles. No reemplazan los tests unitarios upstream de Gogs (que se ejecutan con `task test`), sino que validan específicamente las personalizaciones de ANJPT-OS.

### Estructura de tests

```
tests/
├── Run-AllTests.ps1          # Orquestador principal
├── css/
│   └── Test-CyberpunkCSS.ps1 # Validación del tema CSS (sin Docker)
├── config/
│   └── Test-AppIni.ps1       # Validación de app.ini (sin Docker)
└── smoke/
    └── Test-Docker.ps1       # Tests de humo del entorno Docker
```

### Niveles de testing

#### Nivel 1 — Tests estáticos (sin Docker)

Validan los artefactos del repositorio directamente, sin necesidad de levantar ningún servicio. Se pueden ejecutar en cualquier momento, incluso sin tener Docker arriba.

```powershell
# Validar el CSS del tema
task test:css
# O directamente:
pwsh -File tests/css/Test-CyberpunkCSS.ps1

# Validar el app.ini activo
task test:config
pwsh -File tests/config/Test-AppIni.ps1
```

**`Test-CyberpunkCSS.ps1`** verifica:

| Check | Descripción |
|---|---|
| Existencia y tamaño | El archivo tiene más de 10 KB (descarta la versión obsoleta v0.1). |
| Import de fuente | `@import` de JetBrains Mono presente. |
| Variables CSS declaradas | Todas las `var(--xxx)` usadas tienen su declaración en `:root`. |
| Paleta exacta | Los 10 colores clave tienen los valores `#` exactos del tema (ej. `--c-hotpink: #FF0DC0`). |
| Secciones críticas | Los comentarios de bloque de las 9 secciones más importantes existen. |
| Balance de llaves | El número de `{` y `}` coincide (sin errores de sintaxis). |
| Protección de iconos | Las reglas `font-family: 'Icons'`, `'octicons'`, `'FontAwesome'` están presentes. |

**`Test-AppIni.ps1`** verifica:

| Check | Descripción |
|---|---|
| Secciones requeridas | `[database]`, `[server]`, `[security]`, `[session]`, `[log]`, `[repository]` presentes. |
| `INSTALL_LOCK` | Debe ser `true` para evitar que el wizard de instalación sea accesible. |
| `SECRET_KEY` | No vacío y no igual al valor de ejemplo por defecto. |
| Base de datos | Tipo `sqlite3` y el archivo `.db` físico existe en `gogs-data/`. |
| Puerto HTTP | Coincide con el mapeo del `docker-compose.yml` (3000). |
| Advertencias de producción | Avisa si el email está deshabilitado o el registro público está abierto. |

#### Nivel 2 — Smoke tests (requiere Docker)

Validan que el entorno Docker está en funcionamiento y que Gogs responde correctamente a las peticiones HTTP.

```powershell
# Levantar el contenedor antes:
docker compose up -d

# Ejecutar smoke tests:
task test:smoke
pwsh -File tests/smoke/Test-Docker.ps1
```

**`Test-Docker.ps1`** verifica:

| Check | Descripción |
|---|---|
| Docker daemon | El daemon Docker está activo y responde. |
| Contenedor corriendo | `gogs-asociacion-dev` está en estado `running`. |
| Puerto 3000 (TCP) | El puerto HTTP es accesible a nivel de red. |
| Puerto 10022 (TCP) | El puerto SSH es accesible (aviso, no fallo si inactivo). |
| HTTP 200 en `/` | La página de inicio responde y contiene el branding `ANJPT`. |
| CSS servido | `GET /css/cyberpunk.css` devuelve HTTP 200 y contiene `ANJPT-OS`. |
| Página de login | `GET /user/login` devuelve HTTP 200. |
| API de versión | `GET /api/v1/version` devuelve HTTP 200. |
| Volumen de datos | Los 4 archivos clave de `gogs-data/` existen en el sistema de archivos. |

#### Nivel 3 — Tests upstream de Go (código fuente de Gogs)

Los tests unitarios e integración del proyecto Gogs upstream. Se ejecutan con:

```bash
task test
# Equivale a: go test -cover -race ./...
```

Cubren la lógica de negocio interna de Gogs (`internal/`). No deben modificarse como parte de las personalizaciones de ANJPT-OS.

### Ejecutar toda la suite

```powershell
# Todos los tests estáticos + smoke en secuencia
task test:all

# Solo smoke
task test:smoke

# Solo CSS (más rápido para desarrollo de tema)
task test:css
```

### Cuándo ejecutar cada suite

| Evento | Suites recomendadas |
|---|---|
| Editar `cyberpunk.css` | `test:css` |
| Editar `app.ini` | `test:config` |
| Después de `docker compose up` | `test:smoke` |
| Antes de un commit importante | `test:all` |
| Antes de un push a producción | `test:all` + revisión manual |

---

## Control de versiones

La rama principal de trabajo de personalización es `feature/ui-custom`.

```bash
# Subir cambios al repositorio principal
git add .
git commit -m "feat: descripción del cambio"
git push origin feature/ui-custom
```

> ⚠️ No hacer commits directamente en `main` salvo que sea explícitamente necesario.

---

## Referencia completa de carpetas y archivos

Esta sección está pensada para **nuevos colaboradores**. Explica la función de cada directorio y archivo relevante del repositorio, tanto del código fuente de Gogs como de las capas de personalización de ANJPT-OS.

> Los archivos marcados con ⭐ son los **puntos de entrada clave** para trabajar en las personalizaciones. El resto pertenece al código upstream de Gogs y normalmente no se toca.

---

### Raíz del repositorio

| Archivo / Carpeta | Tipo | Función |
|---|---|---|
| `README.md` | ⭐ Doc | Este documento. Punto de entrada para cualquier colaborador. |
| `docker-compose.yml` | ⭐ Config | Define el entorno Docker de desarrollo local. Levanta el contenedor `gogs-asociacion-dev` en los puertos 3000 (HTTP) y 10022 (SSH). Es el único archivo que necesitas para arrancar el proyecto. |
| `Taskfile.yml` | ⭐ Config | Automatiza las tareas del proyecto (`task build`, `task test`, `task test:css`, etc.). Equivalente a un `Makefile` pero en YAML. Ver sección de comandos en el README. |
| `Dockerfile` | Config | Dockerfile oficial de Gogs para construir la imagen del servidor. Usado en producción, no en desarrollo local (que usa la imagen pública). |
| `Dockerfile.next` | Config | Variante experimental del Dockerfile para la próxima generación de la imagen. No se usa actualmente. |
| `go.mod` / `go.sum` | Config | Declaración de dependencias del módulo Go `gogs.io/gogs`. No editar `go.sum` manualmente; se regenera con `go mod tidy`. |
| `mockgen.go` / `mockgen.yaml` | Herramienta | Configuración de `go-mockgen` para generar mocks automáticos de interfaces usados en los tests. Se ejecuta con `task generate`. |
| `trivy.yaml` | Config | Configuración del escáner de vulnerabilidades Trivy. Filtra falsos positivos en el análisis de seguridad de la imagen Docker. |
| `CHANGELOG.md` | Doc | Historial de versiones del proyecto Gogs upstream. No se modifica para ANJPT-OS. |
| `CAMBIOS_GOGS.md` | ⭐ Doc | Archivo reservado para documentar los cambios específicos de ANJPT-OS (actualmente vacío, pendiente de rellenar). |
| `AGENTS.md` | Doc | Reglas de comportamiento para los agentes de IA que colaboran en este proyecto (guías de estilo, herramientas, control de versiones). |
| `CLAUDE.md` | Doc | Archivo de contexto para el asistente de IA Claude (vacío actualmente). |
| `CODEOWNERS` | Config | Define quién es responsable del código para revisiones de PRs en GitHub. |
| `SECURITY.md` | Doc | Política de reporte de vulnerabilidades de seguridad del proyecto Gogs. |
| `LICENSE` | Legal | Licencia MIT del proyecto Gogs. |
| `.gitignore` | Config | Archivos y carpetas excluidos del control de versiones (binarios `.bin/`, logs, `.idea/`). Nota: `custom/` está ignorado por defecto en Gogs upstream, pero en este repo se incluye explícitamente para versionar la plantilla de inyección. |
| `.editorconfig` | Config | Reglas de formateo de código (indentación, saltos de línea) para editores compatibles. |
| `.golangci.yml` | Config | Configuración del linter de Go `golangci-lint`. Se ejecuta con `task lint`. |
| `.deepsource.toml` | Config | Configuración del analizador de código estático DeepSource (CI). |
| `.pkgr.yml` | Config | Configuración del empaquetador de binarios `pkgr` para distribución. |
| `.mailmap` | Config | Mapeo de nombres/emails de autores para el historial de Git. |

---

### `custom/` — Inyección de personalizaciones ⭐

Esta es la carpeta clave del mecanismo de personalización **no-destructivo** de Gogs. Los archivos aquí sobrescriben o se añaden a los del core sin modificar el código fuente.

```
custom/
├── conf/
│   └── app.ini          # Plantilla de configuración de referencia (no es la activa)
└── templates/
    └── inject/
        └── head.tmpl    # Inyecta el <link> del CSS en el <head> de todas las páginas
```

| Archivo | Función |
|---|---|
| `custom/conf/app.ini` | Plantilla de ejemplo con la configuración mínima para ANJPT-OS. **No es el archivo activo** — el activo está en `gogs-data/gogs/conf/app.ini`. Sirve como referencia documentada para configurar nuevos entornos. |
| `custom/templates/inject/head.tmpl` | Plantilla Go que Gogs carga automáticamente e inyecta en el `<head>` de todas las páginas. Contiene la línea `<link rel="stylesheet" href="...cyberpunk.css">`. Es el punto de entrada del tema visual. |

> **Importante:** En el entorno Docker, Gogs lee las personalizaciones desde el volumen montado (`gogs-data/`), no desde esta carpeta `custom/` del repositorio. Esta carpeta es la **fuente de verdad para control de versiones**; el contenido debe mantenerse sincronizado con `gogs-data/gogs/templates/inject/` y `gogs-data/gogs/public/css/`.

---

### `gogs-data/` — Volumen de datos Docker ⭐

Directorio montado como volumen en el contenedor Docker. Contiene todos los datos de la instancia activa de Gogs. **No se commitea a Git** (excepto los archivos de personalización intencionalmente incluidos). Es la capa de ejecución real.

```
gogs-data/
├── git/
│   ├── .gitconfig               # Configuración global de Git para el usuario interno del contenedor
│   ├── .ssh/                    # Claves SSH autorizadas para el usuario 'git'
│   └── gogs-repositories/       # Todos los repositorios Git alojados en Gogs
├── ssh/
│   ├── ssh_host_ecdsa_key       # Clave privada ECDSA del servidor SSH (generada automáticamente)
│   ├── ssh_host_ecdsa_key.pub
│   ├── ssh_host_ed25519_key     # Clave privada Ed25519 del servidor SSH
│   ├── ssh_host_ed25519_key.pub
│   ├── ssh_host_rsa_key         # Clave privada RSA del servidor SSH
│   └── ssh_host_rsa_key.pub
└── gogs/
    ├── conf/
    │   └── app.ini              # ⭐ Configuración ACTIVA del servidor Gogs
    ├── gogs.db                  # Base de datos SQLite con todos los datos (usuarios, repos, issues...)
    ├── data/                    # Avatares, adjuntos y otros datos de la aplicación
    ├── log/                     # Logs del servidor Gogs
    ├── public/
    │   └── css/
    │       └── cyberpunk.css    # ⭐ ARCHIVO ACTIVO DEL TEMA (1700+ líneas, v1.0+)
    └── templates/
        └── inject/
            └── head.tmpl        # ⭐ Plantilla que carga el CSS en el <head>
```

| Archivo | Función |
|---|---|
| `gogs-data/gogs/conf/app.ini` | La configuración real del servidor en ejecución. Gogs la genera en el primer arranque y la modifica mediante la interfaz de administración. Para cambiarlo manualmente, editar este archivo y reiniciar Docker. |
| `gogs-data/gogs/gogs.db` | Base de datos SQLite. Contiene toda la información de la plataforma: cuentas de usuario, repositorios, issues, PRs, webhooks, tokens de API, etc. Hacer backup antes de cualquier operación destructiva. |
| `gogs-data/gogs/public/css/cyberpunk.css` | El CSS completo del tema ANJPT-OS. **Este es el archivo que se edita para cambiar el aspecto visual.** Los cambios son visibles inmediatamente sin reiniciar Docker (solo refrescar con Ctrl+Shift+R). |
| `gogs-data/gogs/templates/inject/head.tmpl` | Actualmente contiene una sola línea: `<link rel="stylesheet" href="/css/cyberpunk.css">`. Si en el futuro se añaden scripts JS personalizados u otros estilos, van aquí. |
| `gogs-data/git/gogs-repositories/` | Los repositorios Git reales almacenados como bare repos. Uno por cada repositorio creado en la plataforma. |
| `gogs-data/ssh/` | Las claves del servidor SSH que identifican a este servidor como entidad única. Se generan solas al primer arranque. No commitear estas claves. |

---

### `personalizacion/` — Notas del proyecto ⭐

Carpeta de documentación interna para las decisiones de diseño. Actualmente vacía, pendiente de rellenar.

| Archivo | Función prevista |
|---|---|
| `NOTAS-BRANDING.md` | Decisiones de diseño: paleta de colores, tipografía, iconografía y guía de estilo del tema ANJPT-OS. |
| `NOTAS-INTEGRACIONES.md` | Documentación de integraciones externas: Discord Webhook, Jenkins, dashboard de Made in Code. |

---

### `tests/` — Suite de tests ANJPT-OS ⭐

Tests propios del proyecto de personalización. No forman parte del código upstream de Gogs.

```
tests/
├── Run-AllTests.ps1          # Orquestador: ejecuta las tres suites en secuencia
├── css/
│   └── Test-CyberpunkCSS.ps1 # Valida el CSS del tema (sin Docker)
├── config/
│   └── Test-AppIni.ps1       # Valida el app.ini activo (sin Docker)
└── smoke/
    └── Test-Docker.ps1       # Tests de humo: verifica que Docker y Gogs responden
```

Ver la sección **Testing** de este README para el detalle completo de cada suite.

---

### `internal/` — Lógica de negocio de Gogs (código upstream)

Paquetes Go que implementan toda la funcionalidad del servidor. **No se modifica para las personalizaciones de ANJPT-OS**, salvo que se quiera añadir funcionalidad nueva al servidor.

| Paquete | Función |
|---|---|
| `internal/database/` | Modelos de datos y operaciones sobre la base de datos. Aquí viven usuarios, repositorios, issues, PRs, webhooks, etc. Es el paquete más grande (~60 archivos). |
| `internal/route/` | Controladores HTTP (patrón MVC). Organizados por área: `route/repo/`, `route/user/`, `route/admin/`, `route/api/`, `route/org/`. Cada subcarpeta maneja las rutas de una entidad. |
| `internal/conf/` | Carga y valida la configuración desde `app.ini`. Define los structs de configuración (`ServerOpts`, `DatabaseOpts`, etc.). |
| `internal/auth/` | Autenticación: sesiones, tokens, login. |
| `internal/context/` | Contexto de petición HTTP: usuario actual, repositorio activo, permisos. Pasado a todos los controladores. |
| `internal/template/` | Funciones de ayuda disponibles en las plantillas HTML de Gogs (helpers). |
| `internal/gitx/` | Abstracción sobre operaciones Git (wraps del módulo `gogs/git-module`). |
| `internal/markup/` | Renderizado de Markdown, texto plano, Jupyter Notebooks, etc. |
| `internal/email/` | Envío de emails (notificaciones, confirmaciones de cuenta). |
| `internal/testx/` | Helpers para los tests: ejecutor de comandos, archivos dorados (golden files), logger noop. |
| `internal/dbtest/` | Helpers para tests de base de datos: conexión a una DB de test aislada. |
| `internal/mocks/` | Mocks generados automáticamente de interfaces internas (usados en tests unitarios). |
| `internal/cryptox/` | Utilidades de criptografía (hashing, tokens seguros). |
| `internal/errx/` | Wrappers de errores específicos del dominio de Gogs. |
| `internal/ssh/` | Servidor SSH interno de Gogs (alternativa al servidor SSH nativo del sistema). |
| `internal/repox/` | Operaciones de alto nivel sobre repositorios (fork, transferencia, archivado). |
| `internal/userx/` | Operaciones de alto nivel sobre usuarios (creación, email de bienvenida). |

---

### `cmd/` — Punto de entrada del binario

```
cmd/
└── gogs/
    ├── main.go    # Entry point del binario; registra los subcomandos (web, serv, admin, backup...)
    ├── web.go     # Subcomando 'gogs web': arranca el servidor HTTP
    ├── serv.go    # Subcomando 'gogs serv': hook de servidor SSH (ejecutado por Git en push)
    ├── admin.go   # Subcomando 'gogs admin': gestión desde línea de comandos
    └── backup.go  # Subcomando 'gogs backup': exporta datos
```

El binario compilado se llama `gogs` y soporta múltiples subcomandos. En el entorno Docker, el contenedor ejecuta `gogs web` automáticamente al arrancar.

---

### `conf/` — Configuración estática embebida

Archivos de configuración que se compilan dentro del binario de Gogs como assets estáticos (mediante `embed.go`).

| Contenido | Función |
|---|---|
| `conf/app.ini` | Valores por defecto de todas las opciones de configuración. Actúa como documentación ejecutable de las opciones disponibles. |
| `conf/auth.d/` | Fuentes de autenticación por defecto (LDAP, SMTP, etc.). |
| `conf/locale/` | Archivos de localización (`locale_es-ES.ini`, `locale_en-US.ini`, etc.). Más de 31 idiomas. |
| `conf/gitignore/` | Plantillas de `.gitignore` predefinidas por lenguaje (ofrecidas al crear un repositorio). |
| `conf/label/` | Colecciones de etiquetas predefinidas para issues. |
| `conf/license/` | Textos de licencias disponibles al inicializar un repositorio. |
| `conf/readme/` | Plantillas de README por lenguaje para repositorios nuevos. |

---

### `public/` — Assets estáticos del servidor

Assets web servidos directamente por el servidor HTTP de Gogs. Se compilan en el binario con `embed.go`.

| Subcarpeta | Contenido |
|---|---|
| `public/css/` | Hojas de estilo: `gogs.min.css` (CSS compilado de Semantic UI + estilos de Gogs), `cyberpunk.css` (la versión v0.1 obsoleta del tema, **no la activa**). |
| `public/js/` | JavaScript de la aplicación. |
| `public/img/` | Imágenes: logo de Gogs, avatares por defecto, iconos. |
| `public/less/` | Fuentes LESS de los estilos de Gogs (se compilan con `task less`). |
| `public/plugins/` | Librerías JavaScript de terceros (CodeMirror, Chart.js, etc.). |
| `public/assets/` | Otros activos estáticos (fuentes, etc.). |

> ⚠️ El `public/css/cyberpunk.css` en este directorio es la versión **v0.1 obsoleta** del tema (125 líneas, paleta diferente). El tema activo en producción es el de `gogs-data/gogs/public/css/cyberpunk.css` (1700+ líneas).

---

### `templates/` — Plantillas HTML de Gogs (código upstream)

Plantillas Go (`.tmpl`) que generan el HTML de la interfaz de Gogs. Organizadas por área de la aplicación. **No se modifican directamente** — las personalizaciones se hacen mediante el mecanismo `inject/` de `custom/templates/`.

| Subcarpeta | Contenido |
|---|---|
| `templates/base/` | Plantillas base (cabecera, pie, navegación) que incluyen todas las páginas. |
| `templates/repo/` | Vistas relacionadas con repositorios (árbol de archivos, commits, diff, issues, PRs). |
| `templates/user/` | Vistas de usuario (perfil, configuración, login, registro). |
| `templates/org/` | Vistas de organizaciones. |
| `templates/admin/` | Panel de administración del servidor. |
| `templates/inject/` | Punto de extensión oficial: archivos `.tmpl` aquí se inyectan en partes específicas de la página (`head.tmpl` → en el `<head>`, `footer.tmpl` → antes del cierre del `<body>`, etc.). |

---

### `docker/` — Scripts de la imagen Docker oficial

Scripts y configuración que usa la imagen Docker oficial de Gogs (`gogs/gogs`). Relevante si se quiere construir una imagen personalizada desde el `Dockerfile`.

| Archivo | Función |
|---|---|
| `docker/start.sh` | Script de inicio del contenedor: configura el usuario `git`, inicializa SSH y arranca el servidor Gogs. |
| `docker/nsswitch.conf` | Configuración de resolución de nombres dentro del contenedor. |
| `docker/sshd_config` | Configuración del servidor SSH del sistema dentro del contenedor. |
| `docker/s6/` | Scripts del supervisor de procesos `s6` (gestiona los procesos dentro del contenedor). |

---

### `docker-next/` — Próxima generación de imagen Docker

Prototipo experimental de una imagen Docker simplificada. No se usa actualmente en este proyecto.

---

### `docs/` — Documentación oficial de Gogs

Documentación del proyecto Gogs en formato Mintlify. Se sirve localmente con `task docs` (requiere Mintlify instalado).

| Subcarpeta | Contenido |
|---|---|
| `docs/getting-started/` | Guía de instalación y primeros pasos con Gogs. |
| `docs/api-reference/` | Referencia de la API REST de Gogs. |
| `docs/advancing/` | Guías avanzadas: personalización, localización, configuración. |
| `docs/asking/` | Solución de problemas frecuentes. |
| `docs/dev/` | Guías de contribución para desarrolladores de Gogs. |
| `docs/styles/` | Estilos CSS de la documentación (incluye `style.css` con pequeñas personalizaciones). |

---

### `scripts/` — Scripts de despliegue e inicialización

Scripts de sistema operativo para instalar Gogs como servicio en distintos entornos. Solo relevantes para despliegue en servidor sin Docker.

| Subcarpeta | Contenido |
|---|---|
| `scripts/systemd/` | Unidad systemd para Linux (distribuciones modernas). |
| `scripts/init/` | Scripts de init para distribuciones Linux antiguas. |
| `scripts/launchd/` | Plist para macOS (launchd). |
| `scripts/windows/` | Scripts para Windows Service. |
| `scripts/mysql.sql` | Script SQL para crear el esquema de base de datos en MySQL/PostgreSQL. |

---

### `.github/` — Automatización GitHub

| Archivo | Función |
|---|---|
| `.github/workflows/` | Pipelines de GitHub Actions: CI (tests, lint), publicación de releases. |
| `.github/CONTRIBUTING.md` | Guía de contribución al proyecto Gogs upstream. |
| `.github/ISSUE_TEMPLATE/` | Plantillas para abrir issues en GitHub. |
| `.github/pull_request_template.md` | Plantilla para abrir Pull Requests. |
| `.github/dependabot.yml` | Configuración de Dependabot para actualizaciones automáticas de dependencias. |

---

### `.agents/` — Workflows de IA ⭐

Archivos de contexto y flujos de trabajo para agentes de IA que colaboran en el proyecto.

| Archivo | Función |
|---|---|
| `.agents/workflows/customizar-gogs.md` | Workflow principal para personalización de Gogs. Define el contexto del proyecto, la arquitectura ANJPT-OS, las reglas de desarrollo CSS, el ecosistema Made in Code y las directrices para los agentes de IA. **Leer antes de cualquier modificación al tema o infraestructura.** |

---

### Archivos de configuración en raíz

| Archivo | Función |
|---|---|
| `.gitattributes` | Define cómo Git trata ciertos archivos (normalización de saltos de línea, archivos binarios). |
| `.deepsource.toml` | Activa y configura los analizadores de DeepSource (Go, Docker, secrets). |
| `.pkgr.yml` | Configuración del sistema de empaquetado de binarios para distribución. |
| `.mailmap` | Normaliza nombres de autores en el historial de Git. Útil para `git shortlog`. |
| `CODEOWNERS` | Asigna propietarios de código a rutas específicas para revisión automática de PRs. |

---

*Proyecto basado en [Gogs](https://gogs.io) · MIT License*
