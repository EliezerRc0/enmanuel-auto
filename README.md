# Enmanuel Auto Miami

Aplicación web para un negocio de venta de vehículos. El sitio público permite explorar el inventario, consultar vehículos y solicitar citas. El panel privado conecta inventario, agenda, contactos, ventas y gestión del equipo. El portal de colaboradores permite registrar referidos, proponer horarios y consultar bonificaciones aprobadas o pagadas.

## Estructura

| Componente | Contenido |
| --- | --- |
| `frontend/` | Sitio público y panel privado con React, TypeScript y Vite. |
| `backend/` | API REST con Laravel y PostgreSQL. Incluye el esquema de datos, documentación OpenAPI e instrucciones de instalación. |
| [`design/`](design/enmanuel-auto-miami/) | Maquetas de escritorio y móvil en Pencil. |

## Desarrollo local

Clona el repositorio padre con `git clone --recurse-submodules <url-del-repositorio>`. Si ya lo clonaste, ejecuta `git submodule update --init --recursive` desde la raíz.

Inicia Laravel siguiendo el `README.md` de `backend/`. Después, ejecuta estos comandos desde `frontend/`:

```sh
npm ci
npm run dev
```

Abre la dirección que muestra Vite. En desarrollo, Vite redirige las peticiones de la API, la sesión y las fotos a Laravel en `http://localhost:8000`.

El repositorio padre fija la revisión de cada submódulo. El [flujo de Git](AGENTS.md) describe cómo registrar los cambios por funcionalidad.

## Portal de colaboradores

Aplica las migraciones del backend. Desde el panel, abre **Colaboradores** y crea una cuenta asociada a un concesionario. Al iniciar sesión, esa cuenta abre el portal. Administración puede revisar los referidos, agendar visitas y registrar bonificaciones en las ventas atribuidas. [Contrato de la API](backend/docs/api.md#colaboradores-y-referidos)

## Skills de arquitectura y refactorización

Abre Claude Code o Codex desde la raíz del proyecto para usar las cinco skills de Refactoring.Guru. Claude Code usa el [paquete de `.claude`](.claude/README.md) y Codex lo carga mediante las entradas de [`.agents/skills`](.agents/skills/). Las skills pueden analizar el backend y el frontend desde la misma sesión.

Para validar el paquete, ejecuta `bash .claude/tools/validate-skills.sh` desde la raíz. En Windows, puedes usar Git Bash.

## Skills de React

Abre Claude Code o Codex desde `frontend/` para usar las seis skills específicas de React con la estructura React + Vite del proyecto. Consulta el [catálogo y los comandos de validación](frontend/.claude/README.md).
