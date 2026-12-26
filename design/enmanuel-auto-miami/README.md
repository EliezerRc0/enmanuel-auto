# Enmanuel Auto Miami · Maqueta de producto

Abre [`enmanuel-auto-miami.pen`](./enmanuel-auto-miami.pen) en Pencil. Mantén `fotos/` junto al archivo: contiene ocho fotografías de stock de Unsplash, incluidas localmente. **Son temporales e ilustrativas**; no representan necesariamente los vehículos ni las personas de los ejemplos. Los datos de la maqueta son ficticios. No se modificó ni se publicó la aplicación.

| Página en Pencil | 1440 px | 390 px | Pruebas a 360 px |
| --- | ---: | ---: | ---: |
| Sitio público | 14 | 14 | 4 |
| Administración y acceso privado | 26 | 26 | 2 |
| Colaboradores | 10 | 10 | 1 |
| **Total de frames de pantalla, incluidos estados** | **50** | **50** | **7** |

Se consolidaron cuatro pares de frames: el acceso y su error se comparten entre los dos roles; el colaborador inicia el registro desde el inventario sin pasar por otra pantalla de selección; y la consulta pública y la solicitud de cita usan un solo formulario.

El sistema visual se cuenta aparte. Usa azul `#101923`, dorado `#C9A66B`, marfil `#F7F6F2`, Manrope y DM Sans. Incluye variables de estilo y bases reutilizables para botón, campo, foco, filtro, estado, navegación, tabla, tarjeta y diálogo. Los estados clave se muestran con texto. Las pantallas se agrupan por área y se nombran `Área · Pantalla · Ancho`.

## Fuente de verdad

`routes/web.php` sirve únicamente `/`, con `resources/views/welcome.blade.php`, la bienvenida predeterminada de Laravel. No se encontraron otras vistas de producto ni una guía visual más reciente en `resources/`; tampoco apareció `enmanuel-auto-miami-v5.1-partners.html` ni fotografía del inventario. Las pantallas abajo son **propuestas de interfaz**, incluso cuando tienen un endpoint en `routes/api.php`. Se distinguen los endpoints registrados de los modelos o flujos todavía no expuestos.

### Sitio público

| Frames | Proyecto | Layout escritorio → móvil |
| --- | --- | --- |
| Inicio | `/` es la bienvenida de Laravel; contenido y asesoría propuestos | Hero con foto full bleed y velo lateral; destacados en cuadrícula. Asesoría con foto dominante a la izquierda, proceso con foto a la derecha y pasos numerados → encuadre vertical con velo inferior y cada foto junto a su texto |
| Inventario; filtros avanzados/abiertos; filtros aplicados; sin coincidencias; error | `GET /api/v1/vehicles`; `Storefront/VehicleIndexRequest`, `VehicleCatalogQuery`; endpoints de marcas, modelos y versiones | Cabecera editorial oscura con buscador; filtros laterales, selector de orden y tres tarjetas uniformes → una columna, controles Filtrar/Ordenar y panel inferior sobre el inventario atenuado, con acciones al final sin cubrir campos |
| Detalle; galería ampliada | `GET /api/v1/vehicles/{slug}`, `PublicVehicleResource`, `VehicleImage` | Split screen con foto grande y miniaturas a la izquierda, ficha de compra a la derecha y especificaciones abajo; masonry con exterior dominante y dos alturas a la derecha → foto, miniaturas, precio y acción antes de la ficha técnica; mosaico de dos columnas |
| Consulta y cita; validación; error; solicitud recibida | `POST /api/v1/leads`. `Appointment` existe, sin endpoint de citas | Formulario compartido con dos intenciones y ficha del vehículo al lado en escritorio. Los campos de fecha/hora aplican solo a la solicitud de cita → una columna con validación junto al campo. La fecha expresa preferencia, no reserva |
| Cita confirmada; salida a WhatsApp | WhatsApp es un canal de contacto admitido, no prueba de envío ni confirmación | Estados separados → flujo vertical |

Filtros: marca, modelo, versión, año o rango, precio mínimo/máximo, millaje máximo, condición, carrocería, combustible, transmisión, tracción, color exterior, vendedor y destacados; búsqueda, orden y paginación. El backend admite órdenes de precio y año en ambos sentidos, millaje ascendente y más/menos reciente. La maqueta no implementa el selector: representa sus controles y un estado con la etiqueta Toyota. Preservar filtros, orden y posición al volver de la ficha es comportamiento propuesto.

### Administración

| Frames | Proyecto | Layout escritorio → móvil |
| --- | --- | --- |
| Acceso privado compartido; error; recuperar y restablecer; enlace solicitado | `/api/v1/auth/{login,forgot-password,reset-password,logout,me}`; el destino por perfil requiere definir el rol de colaborador | Un mismo formulario acotado para ambos roles → una columna |
| Resumen | Composición de datos existentes y trabajo pendiente; sin endpoint de resumen | Bento con navegación lateral: citas y referidos en el módulo dominante, dos métricas pequeñas y un módulo de accesos → prioridades primero, métricas y accesos debajo |
| Inventario; alta/edición; validación, guardado y error | `/api/v1/admin/vehicles`; subrutas de precio, historial, estado, publicación y fotos | Tabla y editor con campos a la izquierda y publicación/fotos a la derecha → tarjetas y formulario vertical con vista previa de portada |
| Agenda; sin citas | `Appointment`, sin endpoint registrado | Fecha y tabla de solicitudes → tarjetas con fecha, vehículo, cliente y estado |
| Revisión y detalle de referido | `/api/v1/admin/leads` y `PATCH .../leads/{lead}/status`; `LeadSource::Referral` | Tabla y detalle de seguimiento → tarjetas y ficha vertical. La atribución a un colaborador está propuesta |
| Ventas y comisiones | `Sale` y `CommissionStatus`, sin endpoint registrado | Tabla de ventas → tarjetas con importe, fecha y estado |
| Usuarios, vendedores, concesionarios: listado y alta/edición | `/api/v1/admin/{users,sellers,dealerships}` | Tabla y formularios → tarjetas y campos apilados |
| Red de colaboradores; bonificaciones; configuración | Propuestas. `bonus_amount` en venta no define reglas de bonificación de colaboradores | Tabla o formulario según la tarea → tarjetas o campos apilados |

Superficies API detectadas sin frame propio: clientes (`admin/customers`), mantenimiento de marcas, modelos, versiones y equipamiento (`admin/brands`, `models`, `trims`, `features`), historial de precios y operaciones detalladas de fotos (reordenar, eliminar, asignar portada). Tampoco hay un frame específico para el escaparate del vendedor (`GET /api/v1/sellers/{slug}` y `…/vehicles`). No se encontró un estimador de financiamiento ni un preparador de publicaciones; no se simularon como funcionalidades disponibles.

### Colaboradores

| Frames | Proyecto | Layout escritorio → móvil |
| --- | --- | --- |
| Acceso privado compartido (ver Administración) | Autenticación genérica existente; rol y permisos de colaborador por definir | Se reutilizan los frames de acceso y error |
| Resumen | Portal propuesto | Bento con navegación lateral: referidos pendientes en el módulo dominante, métricas y accesos rápidos en módulos menores → seguimiento primero |
| Inventario publicado | Catálogo público existente; uso y alcance desde el portal propuestos | Cuadrícula y acción «Registrar referido» directamente en la tarjeta → una sola columna |
| Registrar referido; solicitar cita; solicitud recibida; error y validación | `LeadSource::Referral` y `Appointment`; no hay endpoints de atribución ni de cita de colaborador | Formularios separados y confirmación → campos apilados |
| Historial de referidos; vacío; ganancias | Referidos y ventas como base conceptual; atribución, permisos y reglas de ganancias pendientes | Tabla y resumen → tarjetas; no se muestran pagos ficticios como aprobados |

## Recorridos y estados

1. **Cliente:** `Inventario` → `Filtros aplicados` → `Detalle` → `Consulta y cita` (elegir consulta o visita) → `Solicitud recibida`. `Salida a WhatsApp` es una vía separada: abrir la app no envía un mensaje. `Cita confirmada` requiere coordinación posterior, no se alcanza automáticamente desde la solicitud. En implementación, mapear nombre/apellido a los campos separados del API, exigir teléfono o email según el canal y derivar `seller_id` del vehículo. No confundir una consulta pública con una reserva.
2. **Colaborador:** `Inventario publicado` → acción «Registrar referido» del vehículo → `Registrar referido` → `Solicitar cita` → `Solicitud recibida` → `Historial de referidos` → `Administración · Revisión de referidos` → `Detalle de referido`. En ambas áreas: **María Pérez**, colaborador **Alejandro Ruiz**, **Toyota RAV4 XLE**, **12 jun 2026 · 10:30 a. m.**. El referido sigue `Nuevo` y la cita `Pendiente`. `Marcar como contactado` usa una transición de lead contemplada por el backend; el vínculo de colaborador, la operación de cita y las reglas de ganancias están pendientes.

Estados de dominio: vehículo `draft`, `available`, `reserved`, `sold`, `unavailable` (publicación separada); lead `new`, `contacted`, `qualified`, `appointment_scheduled`, `negotiation`, `won`, `lost`; cita `pending`, `confirmed`, `completed`, `cancelled`, `no_show`, `rescheduled`; comisión `pending`, `approved`, `paid`, `cancelled`.

## Verificación y límites

Se abrió en Pencil el archivo en la ruta de entrega y se revisaron capturas de escritorio y móvil. Hubo revisiones específicas a 360 px de inventario, detalle, filtros, consulta, agenda, alta de vehículo y registro de referido. Se representaron foco visible, etiquetas y estados textuales; los controles principales del inventario están diseñados a 44–52 px. No se realizó auditoría exhaustiva de accesibilidad ni verificación funcional de teclado, foco o elementos fijos: los frames son estáticos y la integración no expone enlaces de prototipado entre ellos. Los recorridos anteriores sirven para revisión manual. Queda pendiente una pasada visual exhaustiva de todos los estados y sustituir las fotos temporales por las del inventario real.
