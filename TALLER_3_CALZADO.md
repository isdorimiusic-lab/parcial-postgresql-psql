# Taller 3: calzado, roles y permisos

[← Volver al índice de los dos talleres](README.md) · [Consultar la teoría SQL](TEORIA_SQL.md)

Guía de las **seis preguntas del Taller 3**, con su solución, explicación y resultados esperados. Los bloques SQL están en **una sola línea**, listos para PSQL Tool de pgAdmin 4. También puedes descargar el [script del taller](06_taller_3_calzado.sql).

Las preguntas y los nombres de tablas y columnas se tomaron del taller resuelto proporcionado. Se normalizó la redacción y se incorporaron estas aclaraciones:

- **Punto 4 corregido:** se repiten las pruebas de permisos del punto 3 con los usuarios existentes; no se vuelven a crear. Esta es la corrección confirmada para el taller.
- **Punto 5:** el filtro usa la fecha del pedido, porque el documento indica que `referencia` no tiene fecha de registro. Por tanto, obtiene presentaciones que aparecen en pedidos recientes; no demuestra existencias actuales en inventario.
- Las pruebas que modifican datos comienzan con `BEGIN` y terminan con `ROLLBACK`.

## Índice

- [Antes de comenzar](#preparacion)
- [1. Crear roles padre](#punto-1)
- [2. Asignar permisos](#punto-2)
- [3. Crear usuarios y probar permisos](#punto-3)
- [4. Revocar SELECT y repetir las pruebas](#punto-4)
- [5. Referencias de los últimos dos meses](#punto-5)
- [6. Distribuidores sin pedidos](#punto-6)
- [Cómo adaptar estos ejercicios](#adaptacion)

<a id="preparacion"></a>
## Antes de comenzar

Abre PSQL Tool conectado a la base **Calzado** provista por el profesor, con el administrador `postgres`. Esta guía utiliza esa estructura; no crea ni sustituye la base de calzado. El PDF no incluye el respaldo completo de sus 13 tablas. Para ejecutar el taller en otro PC necesitas restaurar también esa base; para leer las preguntas y códigos basta el enlace de GitHub.

Comprueba la conexión:

```text
\conninfo
```

Muestra las tablas:

```text
\dt public.*
```

Muestra los roles existentes:

```text
\du
```

Las tablas utilizadas son `ciudad`, `referencia`, `tipo_calzado`, `referencia_presentacion`, `talla`, `color`, `detalle_pedido`, `pedido_proveedor_distribuidor`, `pedido` y `distribuidor`.

Ejecuta los puntos en orden. `CREATE ROLE` y `CREATE USER` se ejecutan una sola vez: si esos roles ya existen por un intento anterior, revisa sus permisos y continúa con los pasos que correspondan. Los roles pertenecen al servidor, no solamente a una base de datos. Las pruebas suponen usuarios sin privilegios adicionales, sin permisos de lectura recibidos de `PUBLIC` u otros roles y que no son propietarios de las tablas ni superusuarios.

No copies `Calzado=#`: es el indicador de la consola. Cada bloque SQL termina en `;`; los comandos que comienzan con `\` se ejecutan aparte. Se esperan algunos errores de permiso como parte del ejercicio. Si una prueba falla dentro de una transacción, ejecuta `ROLLBACK;` antes de continuar. Para volver al administrador usa `RESET ROLE;`.

<a id="punto-1"></a>
## Punto 1. Crear roles padre

**Pregunta:** cree un rol padre llamado `query_rol` y otro llamado `upsert_rol`, sin inicio de sesión, para asignarlos a otros usuarios que hereden sus permisos.

```sql
CREATE ROLE query_rol WITH NOLOGIN; CREATE ROLE upsert_rol WITH NOLOGIN;
```

**Por qué se usa:** `CREATE ROLE` crea los roles que agrupan privilegios; `NOLOGIN` impide que inicien sesión directamente. La sintaxis correcta es `WITH NOLOGIN`, escrito junto, no `WITH NO LOGIN`.

**Resultado esperado:** dos mensajes `CREATE ROLE`. En `\du`, ambos muestran `Cannot login` o su traducción.

<a id="punto-2"></a>
## Punto 2. Asignar permisos

**Pregunta:** asigne permisos de consulta a `query_rol` y de actualización y creación de datos a `upsert_rol`.

```sql
GRANT USAGE ON SCHEMA public TO query_rol, upsert_rol; GRANT SELECT ON ALL TABLES IN SCHEMA public TO query_rol; GRANT INSERT, UPDATE ON ALL TABLES IN SCHEMA public TO upsert_rol; GRANT USAGE ON ALL SEQUENCES IN SCHEMA public TO upsert_rol;
```

**Por qué se usa:** `GRANT` concede privilegios. `SELECT` permite leer; `INSERT` agrega registros y `UPDATE` modifica registros. `USAGE` permite utilizar el esquema y las secuencias empleadas por columnas autoincrementales. Crear **datos** aquí significa insertar filas, no crear tablas. El nombre `upsert_rol` no ejecuta automáticamente un `INSERT ... ON CONFLICT`.

Los permisos se aplican a las tablas y secuencias que existen en ese momento. No se conceden automáticamente a objetos creados después. [Referencia: GRANT](https://www.postgresql.org/docs/18/sql-grant.html).

Comprueba los permisos de la tabla de prueba:

```text
\dp public.ciudad
```

**Resultado esperado:** `query_rol=r` y `upsert_rol=aw` entre los permisos: `r` es lectura, `a` inserción y `w` actualización.

<a id="punto-3"></a>
## Punto 3. Crear usuarios hijos y probar permisos

**Pregunta:** cree dos usuarios hijos y asigne a cada uno el rol correspondiente del punto 1. Evidencie que el usuario de consulta puede leer y el otro puede crear y actualizar registros.

```sql
CREATE USER usuario_query WITH INHERIT; CREATE USER usuario_upsert WITH INHERIT; GRANT query_rol TO usuario_query; GRANT upsert_rol TO usuario_upsert;
```

**Por qué se usa:** `CREATE USER` crea un rol con inicio de sesión habilitado. `INHERIT` y la pertenencia otorgada por `GRANT` permiten utilizar los permisos del rol padre. En este ejercicio se prueban con `SET ROLE` desde la sesión de `postgres`; no se necesita establecer una contraseña ni publicarla. `SET ROLE` comprueba permisos, no prueba una nueva conexión ni la autenticación. [Referencia: pertenencia a roles](https://www.postgresql.org/docs/18/role-membership.html).

**Prueba A: el usuario de consulta puede leer.**

```sql
SET ROLE usuario_query; SELECT CURRENT_USER AS usuario_activo; SELECT * FROM public.ciudad; RESET ROLE;
```

Debe aparecer `usuario_query` y el contenido de `ciudad`. En el PDF había cinco ciudades; la cantidad depende de tus datos. `RESET ROLE` devuelve la sesión al administrador.

**Prueba B: el usuario de consulta no puede insertar.** Copia estos bloques por separado y en orden:

```sql
SET ROLE usuario_query; SELECT CURRENT_USER AS usuario_activo;
```

```sql
INSERT INTO public.ciudad (nombre, departamento) VALUES ('Cartagena', 'Bolivar');
```

```sql
RESET ROLE;
```

El `INSERT` debe producir `ERROR: permission denied for table ciudad` o `ERROR: permiso denegado a la tabla ciudad`. Este error es el resultado esperado.

**Prueba C: el usuario de escritura inserta y actualiza; después se deshace la prueba.**

```sql
BEGIN; SET LOCAL ROLE usuario_upsert; SELECT CURRENT_USER AS usuario_activo; INSERT INTO public.ciudad (nombre, departamento) VALUES ('Cartagena', 'Bolivar'); UPDATE public.ciudad SET departamento = 'Prueba'; ROLLBACK;
```

Debe aparecer `INSERT 0 1`, `UPDATE N` y `ROLLBACK`. Si había cinco ciudades, `N` será 6 durante la transacción. `SET LOCAL ROLE` limita el cambio de rol a esa transacción; al terminar se recupera el rol anterior.

**Detalle importante del UPDATE:** esta prueba copia el enfoque del PDF: asigna un valor constante a todas las filas y luego lo revierte. No consulta valores de columnas. Un `UPDATE ... WHERE ciudad_id = 1` sí necesita `SELECT` sobre `ciudad_id`, además de `UPDATE`; lo mismo sucede si la expresión lee una columna. Por eso no se debe añadir ese filtro y esperar que funcione con estos permisos. No concedemos `SELECT` a `upsert_rol`, porque alteraría la condición del punto 4. [Referencia: permisos de UPDATE](https://www.postgresql.org/docs/18/sql-update.html).

`ROLLBACK` deshace las filas insertadas o modificadas, aunque una secuencia puede avanzar y dejar saltos en los identificadores.

**Prueba D: el usuario de escritura no puede consultar.**

```sql
SET ROLE usuario_upsert; SELECT CURRENT_USER AS usuario_activo; SELECT * FROM public.ciudad;
```

La consulta a `ciudad` debe dar permiso denegado. Después ejecuta:

```sql
RESET ROLE;
```

`SELECT CURRENT_USER` sí funciona: muestra el usuario activo, sin leer los datos de `ciudad`.

**Resumen antes de revocar:**

| Usuario | SELECT sobre ciudad | INSERT | UPDATE |
|---|---|---|---|
| `usuario_query` | Sí | No | No |
| `usuario_upsert` | No | Sí | Sí, con las limitaciones explicadas |

<a id="punto-4"></a>
## Punto 4. Revocar SELECT y repetir las pruebas

**Pregunta original:** revoque los permisos al rol `query_rol` y realice nuevamente el punto 3; ninguno de los dos debería poder hacer consultas.

**Corrección:** se revoca `SELECT` y se repiten las **pruebas** con los usuarios ya creados. No ejecutes otra vez `CREATE USER` ni `CREATE ROLE`.

```sql
RESET ROLE; REVOKE SELECT ON ALL TABLES IN SCHEMA public FROM query_rol;
```

**Por qué se usa:** `REVOKE` retira el permiso de lectura del rol padre. `usuario_query` deja de recibirlo por esa pertenencia. `usuario_upsert` ya carecía de lectura y conserva sus permisos de escritura.

Repite la consulta con el primer usuario:

```sql
SET ROLE usuario_query; SELECT CURRENT_USER AS usuario_activo; SELECT * FROM public.ciudad;
```

Debe mostrar `usuario_query` y un error de permiso denegado al consultar `ciudad`. Recupera el administrador:

```sql
RESET ROLE;
```

Repite con el segundo:

```sql
SET ROLE usuario_upsert; SELECT CURRENT_USER AS usuario_activo; SELECT * FROM public.ciudad;
```

Debe mostrar `usuario_upsert` y el mismo error. Después:

```sql
RESET ROLE;
```

Comprueba el resultado desde el administrador:

```sql
SELECT rol AS usuario, has_table_privilege(rol, 'public.ciudad', 'SELECT') AS puede_consultar, has_table_privilege(rol, 'public.ciudad', 'INSERT') AS puede_insertar, has_table_privilege(rol, 'public.ciudad', 'UPDATE') AS puede_actualizar FROM (VALUES ('usuario_query'), ('usuario_upsert')) AS usuarios(rol);
```

| usuario | puede_consultar | puede_insertar | puede_actualizar |
|---|---|---|---|
| usuario_query | f | f | f |
| usuario_upsert | f | t | t |

En psql, `t` significa verdadero y `f`, falso. Si aún se puede leer, revisa concesiones directas, pertenencias a otros roles y permisos de `PUBLIC`: revocar un permiso no borra otras vías de acceso. La prohibición se refiere a leer las tablas del taller; no impide consultas como `SELECT CURRENT_USER`.

<a id="punto-5"></a>
## Punto 5. Referencias de los últimos dos meses

**Pregunta:** el área comercial necesita consultar las referencias de calzado disponibles, incluyendo nombre de la referencia, tipo, precio unitario, talla y color; ordenadas por código de referencia y talla, dentro del rango de los últimos dos meses.

Ejecuta `RESET ROLE;` antes de los puntos 5 y 6 para trabajar como administrador.

```sql
SELECT DISTINCT r.codigo AS codigo_referencia, r.nombre AS referencia, tc.nombre AS tipo_calzado, r.precio_unitario, t.valor AS talla, co.nombre AS color FROM public.referencia AS r JOIN public.tipo_calzado AS tc ON tc.tipo_calzado_id = r.tipo_calzado_id JOIN public.referencia_presentacion AS rp ON rp.referencia_id = r.referencia_id JOIN public.talla AS t ON t.talla_id = rp.talla_id JOIN public.color AS co ON co.color_id = rp.color_id JOIN public.detalle_pedido AS dp ON dp.referencia_presentacion_id = rp.referencia_presentacion_id JOIN public.pedido_proveedor_distribuidor AS ppd ON ppd.pedido_proveedor_distribuidor_id = dp.pedido_proveedor_distribuidor_id JOIN public.pedido AS p ON p.pedido_id = ppd.pedido_id WHERE p.fecha_pedido BETWEEN CURRENT_DATE - INTERVAL '2 months' AND CURRENT_DATE ORDER BY r.codigo, t.valor, co.nombre;
```

**Por qué se usa:** los `JOIN` conectan referencia, tipo, presentación, talla, color y pedidos. `DISTINCT` evita repetir una misma presentación si aparece en varios detalles. `BETWEEN` delimita el período desde hace dos meses calendario hasta hoy, incluidos los extremos; `ORDER BY` ordena por código, talla y, como desempate, color.

**Criterio usado en el taller:** se filtra `pedido.fecha_pedido` porque `referencia` no tiene fecha de registro. Esta consulta lista referencias **incluidas en pedidos del período**. Si se quisiera todo el catálogo con stock disponible, haría falta definir el criterio de inventario y su tabla; el PDF no proporciona esa condición. Si `fecha_pedido` es `timestamp` y quieres incluir todo el día de hoy, sustituye el filtro por `p.fecha_pedido >= CURRENT_DATE - INTERVAL '2 months' AND p.fecha_pedido < CURRENT_DATE + INTERVAL '1 day'`.

**Resultado esperado:** columnas `codigo_referencia`, `referencia`, `tipo_calzado`, `precio_unitario`, `talla` y `color`. Cero filas es un resultado válido cuando no hay pedidos dentro del período. En el PDF los pedidos originales eran de septiembre de 2026.

**Prueba opcional con fechas temporales:**

```sql
BEGIN; UPDATE public.pedido SET fecha_pedido = CURRENT_DATE - 10; SELECT DISTINCT r.codigo AS codigo_referencia, r.nombre AS referencia, tc.nombre AS tipo_calzado, r.precio_unitario, t.valor AS talla, co.nombre AS color FROM public.referencia AS r JOIN public.tipo_calzado AS tc ON tc.tipo_calzado_id = r.tipo_calzado_id JOIN public.referencia_presentacion AS rp ON rp.referencia_id = r.referencia_id JOIN public.talla AS t ON t.talla_id = rp.talla_id JOIN public.color AS co ON co.color_id = rp.color_id JOIN public.detalle_pedido AS dp ON dp.referencia_presentacion_id = rp.referencia_presentacion_id JOIN public.pedido_proveedor_distribuidor AS ppd ON ppd.pedido_proveedor_distribuidor_id = dp.pedido_proveedor_distribuidor_id JOIN public.pedido AS p ON p.pedido_id = ppd.pedido_id WHERE p.fecha_pedido BETWEEN CURRENT_DATE - INTERVAL '2 months' AND CURRENT_DATE ORDER BY r.codigo, t.valor, co.nombre; ROLLBACK;
```

Ahora los pedidos se consideran de hace diez días. En los datos del PDF se mostraron once presentaciones; en otra base la cantidad puede variar. Al terminar, `ROLLBACK` devuelve las fechas anteriores.

**Corrección de la prueba del PDF:** allí hubo un primer `UPDATE` antes de `BEGIN`, por lo que `ROLLBACK` no podía deshacer ese primer cambio. En el bloque anterior, `BEGIN` va antes de toda modificación y no es necesario reconstruir fechas con una fórmula.

<a id="punto-6"></a>
## Punto 6. Distribuidores sin pedidos

**Pregunta:** identifique los distribuidores que todavía no han participado en ningún pedido y muestre su nombre y ciudad.

```sql
SELECT d.razon_social AS distribuidor, c.nombre AS ciudad FROM public.distribuidor AS d JOIN public.ciudad AS c ON c.ciudad_id = d.ciudad_id WHERE NOT EXISTS (SELECT 1 FROM public.pedido_proveedor_distribuidor AS ppd WHERE ppd.distribuidor_id = d.distribuidor_id) ORDER BY d.razon_social;
```

**Por qué se usa:** `JOIN` obtiene el nombre de la ciudad. `NOT EXISTS` conserva un distribuidor únicamente si no existe una fila suya en `pedido_proveedor_distribuidor`. El `SELECT 1` comprueba la existencia de filas; no cuenta pedidos.

**Resultado esperado:** las columnas `distribuidor` y `ciudad`, con una fila por distribuidor sin pedidos. Cero filas significa que todos los distribuidores incluidos en la relación tienen al menos un pedido.

**Prueba opcional con un distribuidor ficticio:** ejecuta los siguientes bloques en orden, como administrador. El código `DIST-PRUEBA` debe estar libre. Se utiliza la ciudad llamada `Bucaramanga`, sin asumir que su identificador sea siempre 1.

```sql
BEGIN; INSERT INTO public.distribuidor (codigo, razon_social, nit, direccion, correo, telefono, ciudad_id) SELECT 'DIST-PRUEBA', 'Distribuidor de prueba SQL', '900000000-0', 'Direccion de prueba', 'prueba@example.com', '0000000000', c.ciudad_id FROM public.ciudad AS c WHERE c.nombre = 'Bucaramanga' ORDER BY c.ciudad_id LIMIT 1;
```

```sql
SELECT d.razon_social AS distribuidor, c.nombre AS ciudad FROM public.distribuidor AS d JOIN public.ciudad AS c ON c.ciudad_id = d.ciudad_id WHERE NOT EXISTS (SELECT 1 FROM public.pedido_proveedor_distribuidor AS ppd WHERE ppd.distribuidor_id = d.distribuidor_id) ORDER BY d.razon_social;
```

```sql
ROLLBACK;
```

Debe aparecer `INSERT 0 1` y una fila `Distribuidor de prueba SQL | Bucaramanga`, además de otros distribuidores que ya estuvieran sin pedidos. Si aparece `INSERT 0 0`, no existe una ciudad con ese nombre: cambia el nombre por uno presente en tu base. `ROLLBACK` elimina la inserción de prueba. Los valores de contacto son ficticios.

<a id="adaptacion"></a>
## Cómo adaptar estos ejercicios a otra base

La lógica de roles, `GRANT`, `REVOKE`, `JOIN`, `DISTINCT` y `NOT EXISTS` sigue siendo útil. Debes revisar nombres, claves y relaciones reales, además del significado del filtro. Por ejemplo, «sin pedidos» puede convertirse en «sin ventas», pero hay que localizar la tabla y la clave que relacionan cliente y venta; no siempre basta con cambiar el nombre de una tabla.

Para reconocer las columnas y relaciones de una tabla:

```text
\d public.distribuidor
```

[← Volver al índice](README.md) · [Teoría: roles y permisos](TEORIA_SQL.md#roles)
