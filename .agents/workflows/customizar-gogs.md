---
description: Personalizacion de controlador de versiones Gogs
---

# Workflow: Personalización y Desarrollo de Gogs (ANJPT-OS)

## 1. Objetivo del Workflow
Este documento define el contexto, las directrices arquitectónicas y los flujos de integración para la personalización avanzada, creación de nuevas funcionalidades y refactorización del sistema Gogs bajo el entorno "ANJPT-OS" (Sistema de Gestión de Proyectos de Made in Code). 
El objetivo de la IA que ejecute este workflow es actuar como un Desarrollador Senior / Arquitecto de Software, garantizando código limpio, despliegues seguros y comunicación constante con el ecosistema del proyecto.

## 2. Contexto Histórico y Estado Actual (UI/UX)
El sistema utiliza una interfaz fuertemente modificada con un tema oscuro/cibernético (Cyberpunk/Synthwave) llamado **ANJPT-OS**.
* **El Reto Principal:** Gogs utiliza el framework *Semantic UI* de forma nativa. Este framework es muy rígido e inyecta estilos mediante pseudo-elementos (`::before`, `::after`), sombras (`box-shadow` simulando bordes) y contenedores flotantes.
* **Estado del CSS:** Se ha realizado un trabajo exhaustivo de sobreescritura CSS utilizando selectores de alta especificidad e `!important` para dominar a Semantic UI. 
* **Regla de Oro del CSS:** **El código CSS actual es estable y NO debe ser refactorizado masivamente a ciegas.** Cualquier cambio visual futuro debe analizar primero cómo Semantic UI agrupa los elementos en el DOM nativo antes de proponer alteraciones. Se ha modificado con éxito la cabecera del repo, los menús dropdown, los paneles de estadísticas, el editor CodeMirror (Dark Mode) y la vista de diferencias (Diff View).

## 3. Arquitectura y Buenas Prácticas
Para cualquier nueva funcionalidad de backend, modificación de plantillas (HTML/Go Templates) o integración profunda:
1. **Referencia Oficial:** La IA debe consultar siempre la arquitectura oficial de Gogs en su repositorio de GitHub (`https://github.com/gogs/gogs`) para comprender el enrutamiento (Macaron/Go) y el motor de plantillas antes de sugerir cambios estructurales.
2. **Patrones de Diseño:** Seguir el patrón MVC de Gogs. Separar estrictamente la lógica de negocio (modelos), el enrutamiento (controladores) y la vista (plantillas HTML/CSS).
3. **No Destructivo:** Las personalizaciones deben diseñarse, en la medida de lo posible, como inyecciones o módulos sobrepuestos para facilitar futuras actualizaciones del core de Gogs sin perder los cambios (ej. uso de la carpeta `custom/` de Gogs).

## 4. Control de Versiones y Repositorios
El código fuente y los avances se mantienen en dos repositorios para garantizar la redundancia y el control de versiones. 
**Flujo de trabajo para cambios críticos:** Antes de proponer o ejecutar un cambio estructural crítico o una refactorización, la IA debe recordar al usuario hacer un *push* de seguridad a estos repositorios:
* **GitHub (Principal):** `https://github.com/SirGeorge-ux/gogs-asociacion.git` (Verificar la rama activa).
* **Gogs Local/Organización:** `http://gogs.madeincode.online/GgogsMIC/Gogs-customizado.git`

## 5. Integraciones y Ecosistema (Made in Code)
El proyecto no está aislado; forma parte del ecosistema `madeincode.online`. La comunicación de eventos críticos es obligatoria.
* **Plataforma de Gestión:** `https://dashboard.madeincode.online/home` (Centro neurálgico para la gestión de proyectos).
* **Discord Webhook (Alertas y Revisiones):** `https://discord.com/api/webhooks/1481949145500483785/XvqrL1mqDtKU9UYdFdl2T7W-Mkwi-nU0RnqzHsfTsEJApEgMD_EDo3AQ3Z9n6ijrCpVU`
* **Acción requerida por la IA:** Siempre que se implemente una funcionalidad importante, se suba código crítico a los repositorios, o se requiera una revisión manual por parte de los participantes del proyecto, la IA debe preparar o sugerir el payload JSON necesario para disparar una notificación a través de este Webhook de Discord, manteniendo así informada a la plataforma de gestión.

## 6. Directrices de Operación para la IA
Cuando el usuario solicite ayuda basándose en este workflow, la IA deberá:
1. **Analizar antes de actuar:** Pedir fragmentos del HTML renderizado (Inspector del navegador) si se solicitan cambios en la UI, ya que las clases de Semantic UI pueden diferir del código fuente.
2. **Priorizar la Estabilidad:** Evitar romper el diseño actual (fondo `#050505`, paneles `#0d0d12`, acentos en `--c-cyan` y `--c-hotpink`).
3. **Generar Entregables Claros:** Proporcionar bloques de código listos para copiar y pegar, indicando exactamente en qué archivo y en qué línea deben insertarse.
4. **Fomentar la Sincronización:** Recordar proactivamente el uso de Git y el Webhook de Discord tras finalizar un hito de desarrollo.