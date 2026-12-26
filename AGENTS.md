# Flujo de Git

- Trabaja en `backend` y `frontend` como repositorios Git independientes. Cada uno tiene su propio historial.
- Al completar una funcionalidad, crea un commit con sus cambios en cada repositorio hijo que corresponda. Si la funcionalidad abarca ambos, crea un commit en `backend` y otro en `frontend`.
- Después de esos commits, crea un commit en el repositorio padre que actualice las referencias de los submódulos afectados por esa funcionalidad.
- Mantén `/openspec/` en el `.gitignore` de los tres repositorios.
