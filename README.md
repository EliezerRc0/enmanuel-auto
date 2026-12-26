# Enmanuel Auto Miami

Aplicación web para un negocio de venta de vehículos. El sitio público permite explorar el inventario, filtrar vehículos y consultar sus fichas y galerías. El panel privado incluye un resumen comercial y gestión de inventario. La API también permite captar consultas, gestionar citas y registrar ventas.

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
