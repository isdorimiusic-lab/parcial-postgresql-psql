# Teoría básica de SQL con ejemplos

[← Volver al índice de los dos talleres](README.md)

**SQL es el lenguaje que se utiliza para crear, consultar y modificar una base de datos.** Esta guía explica las instrucciones empleadas en los dos trabajos, con ejemplos de `parcial_universidad` y una sección de roles y permisos para el [Taller 3 de calzado](TALLER_3_CALZADO.md).

Los bloques SQL están escritos en **una sola línea** para copiarlos en **PSQL Tool de pgAdmin 4**. Pega el código donde aparece `parcial_universidad=#` y presiona Enter; el indicador de la consola no forma parte del código.

## Índice

- [Conceptos básicos](#conceptos)
- [Consultar información](#consultas)
- [JOIN: relacionar tablas](#join)
- [Contar, sumar y calcular](#funciones)
- [Establecer condiciones](#condiciones)
- [WHERE y HAVING](#where-having)
- [Crear y modificar información](#modificaciones)
- [Claves y reglas de las tablas](#restricciones)
- [Funciones y disparadores](#triggers)
- [Transacciones](#transacciones)
- [Roles, usuarios y permisos](#roles)
- [Comandos de psql](#psql)

<a id="conceptos"></a>
## Conceptos básicos

| Concepto | Significado | Ejemplo del parcial |
|---|---|---|
| Base de datos | Conjunto organizado de tablas y otros objetos relacionados. | `parcial_universidad` |
| Tabla | Guarda información de un tema. | `detalle_estudiante` |
| Fila o registro | Representa un elemento. | Un estudiante |
| Columna o campo | Contiene un dato específico de cada registro. | `nombre_completo` |
| Relación | Conecta los datos de diferentes tablas mediante campos relacionados. | El `id_carrera` de un estudiante referencia una carrera. |
| `NULL` | Representa un valor ausente o desconocido; no equivale a cero ni a texto vacío. | Una fecha todavía no registrada |

<a id="consultas"></a>
## Consultar información

| Instrucción | ¿Para qué sirve? | Ejemplo de uso |
|---|---|---|
| `SELECT` | Indica qué información se mostrará. | Nombre y promedio del estudiante. |
| `FROM` | Indica la tabla de la que salen los datos. | `detalle_estudiante`. |
| `WHERE` | Filtra registros antes de agruparlos. | Estudiantes con promedio mayor a 4. |
| `JOIN` | Combina información de tablas relacionadas. | Estudiantes junto con su carrera. |
| `ON` | Define la condición que relaciona las tablas de un JOIN. | Comparar sus campos `id_carrera`. |
| `AS` | Asigna un nombre temporal o alias; no cambia el nombre original de la tabla o columna. | Mostrar una columna como `cantidad_estudiantes`. |
| `GROUP BY` | Agrupa registros que comparten los valores indicados. | Agrupar estudiantes por carrera. |
| `HAVING` | Filtra grupos después de calcular cantidades o promedios. | Carreras con más de 10 estudiantes. |
| `ORDER BY` | Ordena el resultado. | Ordenar por promedio. |
| `ASC` | Ordena de menor a mayor; en texto, según la ordenación de la base. | Promedios de 3 a 5. |
| `DESC` | Ordena de mayor a menor. | Promedios de 5 a 3. |
| `LIMIT` | Limita la cantidad de filas devueltas. Conviene combinarlo con ORDER BY para definir cuáles aparecen primero. | Mostrar los primeros 5 resultados. |

**Ejemplo: estudiantes con promedio de 4 o más, comenzando por el promedio más alto.**

```sql
SELECT nombre_completo, promedio_general FROM detalle_estudiante WHERE promedio_general >= 4 ORDER BY promedio_general DESC;
```

<a id="join"></a>
## JOIN: relacionar tablas

En esta base el estudiante tiene un `id_carrera`, pero el nombre de la carrera se encuentra en otra tabla. `JOIN` permite reunir esos datos:

```sql
SELECT d.nombre_completo, c.nombre AS carrera FROM detalle_estudiante AS d JOIN carrera AS c ON d.id_carrera = c.id_carrera;
```

Se lee así: **muestra el nombre del estudiante y el nombre de su carrera, relacionando ambas tablas cuando coincida el identificador de la carrera**.

`d` es el alias de `detalle_estudiante` y `c` es el alias de `carrera`. Por eso `d.id_carrera` identifica la columna de la tabla de estudiantes y `c.id_carrera` identifica la de carreras.

| Tipo | ¿Qué devuelve? |
|---|---|
| `JOIN` o `INNER JOIN` | Únicamente las filas que encuentran coincidencia en ambas tablas. |
| `LEFT JOIN` | Todas las filas de la tabla izquierda y sus coincidencias en la derecha. Cuando no hay coincidencia, los campos de la derecha aparecen como NULL. |
| `CROSS JOIN` | Cada fila de una tabla combinada con todas las filas de la otra. |

**Unión implícita:** coloca las tablas separadas por comas y sus relaciones en WHERE. Es la forma solicitada en el punto 7. Este ejemplo equivale al INNER JOIN anterior:

```sql
SELECT d.nombre_completo, c.nombre AS carrera FROM detalle_estudiante AS d, carrera AS c WHERE d.id_carrera = c.id_carrera;
```

Una unión puede producir varias filas por estudiante si este tiene varias matrículas. Para contar estudiantes únicos en ese caso se usa `COUNT(DISTINCT d.id_detalle_estudiante)`.

<a id="funciones"></a>
## Contar, sumar y calcular

| Función o palabra | ¿Para qué sirve? | Ejemplo |
|---|---|---|
| `COUNT(*)` | Cuenta todas las filas del resultado o grupo. | Cantidad de estudiantes. |
| `COUNT(columna)` | Cuenta los valores que no son NULL. | Cantidad de promedios registrados. |
| `SUM(columna)` | Suma los valores de una columna. | Total de créditos aprobados. |
| `AVG(columna)` | Calcula el promedio de los valores no nulos. | Promedio de notas. |
| `MAX(columna)` | Obtiene el valor mayor. | La nota más alta. |
| `MIN(columna)` | Obtiene el valor menor. | La nota más baja. |
| `ROUND(valor, 2)` | Redondea a dos decimales. | Mostrar 3.876 como 3.88. |
| `DISTINCT` | Elimina duplicados de los valores seleccionados. | Contar estudiantes sin repetirlos. |
| `COALESCE(valor, 0)` | Usa cero cuando el valor es NULL. | Mostrar cero créditos si no hay historial. |

**COUNT y SUM hacen cosas diferentes.** En una zapatería, tres registros de venta con cantidades de 2, 4 y 1 pares producen:

- `COUNT(*)`: **3 registros**.
- `SUM(cantidad)`: **7 pares vendidos**.

En el punto 9 primero se suman los créditos por estudiante y después se promedian esos totales por carrera. Promediar directamente las filas de períodos daría un significado diferente al resultado.

<a id="condiciones"></a>
## Establecer condiciones

| Expresión | Significado |
|---|---|
| `=` | Igual a. |
| `<>` | Diferente de. |
| `>` / `<` | Mayor que / menor que. |
| `>=` / `<=` | Mayor o igual / menor o igual. |
| `AND` | Deben cumplirse todas las condiciones conectadas. |
| `OR` | Basta con que se cumpla alguna condición. |
| `IN (...)` | El valor debe estar dentro de una lista. |
| `NOT IN (...)` | El valor debe estar fuera de una lista. |
| `BETWEEN 3 AND 5` | El valor está entre 3 y 5, incluidos ambos extremos. |
| `LIKE 'Ana%'` | Busca textos que comiencen por Ana. `%` representa cualquier secuencia de caracteres. |
| `IS NULL` | Comprueba que no haya un valor registrado. |
| `IS NOT NULL` | Comprueba que haya un valor registrado. |

Para comprobar valores ausentes se utiliza `IS NULL`, no `= NULL`. En una lista utilizada por `NOT IN`, la presencia de NULL puede impedir que se obtengan los resultados esperados; la lista del parcial contiene el texto `'Graduado'`, sin NULL.

<a id="where-having"></a>
## WHERE y HAVING

- **WHERE selecciona registros individuales:** por ejemplo, estudiantes activos.
- **HAVING selecciona grupos:** por ejemplo, carreras con más de cinco estudiantes activos.

```sql
SELECT c.nombre AS carrera, COUNT(d.id_detalle_estudiante) AS cantidad_activos FROM carrera AS c JOIN detalle_estudiante AS d ON d.id_carrera = c.id_carrera JOIN estado_academico AS e ON e.id_estado = d.id_estado WHERE e.nombre = 'Activo' GROUP BY c.id_carrera, c.nombre HAVING COUNT(d.id_detalle_estudiante) > 5 ORDER BY cantidad_activos DESC, carrera;
```

En este ejemplo, WHERE conserva los activos antes de contarlos; GROUP BY los agrupa por carrera y HAVING conserva los grupos con más de cinco.

<a id="modificaciones"></a>
## Crear y modificar información

| Instrucción | ¿Para qué sirve? |
|---|---|
| `CREATE DATABASE` | Crea una base de datos. |
| `CREATE TABLE` | Crea una tabla y define sus columnas. |
| `INSERT INTO` | Agrega registros nuevos a una tabla. |
| `UPDATE` | Modifica valores de registros existentes. |
| `DELETE FROM` | Elimina registros de una tabla. |
| `ALTER TABLE` | Modifica la estructura de una tabla. |
| `DROP TABLE` | Elimina la tabla completa, incluida su estructura y sus datos. |

**Ejemplo de INSERT:** agrega una facultad. Requiere que el identificador 5 y ese nombre todavía no existan.

```sql
INSERT INTO facultad (id_facultad, nombre) VALUES (5, 'Ciencias de la Salud');
```

Se lee así: inserta en la tabla facultad un registro cuyo identificador sea 5 y cuyo nombre sea Ciencias de la Salud.

**Ejemplo de UPDATE:** cambia el nombre de esa facultad.

```sql
UPDATE facultad SET nombre = 'Salud' WHERE id_facultad = 5;
```

**En UPDATE y DELETE, WHERE determina qué registros se modifican o eliminan. Si lo omites, la operación afecta a todas las filas de la tabla.**

Para practicar ambos ejemplos juntos y conservar los datos iniciales del parcial, ejecuta este bloque en lugar de los dos anteriores:

```sql
BEGIN; INSERT INTO facultad (id_facultad, nombre) VALUES (5, 'Ciencias de la Salud'); UPDATE facultad SET nombre = 'Salud' WHERE id_facultad = 5; SELECT id_facultad, nombre FROM facultad WHERE id_facultad = 5; ROLLBACK;
```

El SELECT muestra `5` y `Salud`; ROLLBACK revierte la inserción y la modificación de esa transacción.

<a id="restricciones"></a>
## Claves y reglas de las tablas

| Regla | ¿Para qué sirve? |
|---|---|
| `PRIMARY KEY` | Identifica de forma única cada registro. No admite duplicados ni NULL. |
| `FOREIGN KEY` / `REFERENCES` | Relaciona un campo con una clave de otra tabla y comprueba que la referencia exista. |
| `NOT NULL` | Exige que el campo tenga un valor. |
| `UNIQUE` | Impide valores duplicados según la restricción. En PostgreSQL, de forma predeterminada, varios NULL no se consideran duplicados; puede combinarse con NOT NULL. |
| `CHECK` | Exige que se cumpla una condición, como una nota entre 0 y 5. Para exigir además un valor se combina con NOT NULL. |
| `DEFAULT` | Define el valor usado cuando no se proporciona uno o se solicita DEFAULT. |
| `GENERATED ... AS IDENTITY` | Genera automáticamente identificadores numéricos. La unicidad se asegura con PRIMARY KEY o UNIQUE. |

En el parcial, `carrera.id_facultad` referencia `facultad.id_facultad`: esto evita asignar una carrera a una facultad que no existe.

<a id="triggers"></a>
## Funciones y disparadores

Estos elementos explican el funcionamiento del punto 10:

| Elemento | ¿Para qué sirve? |
|---|---|
| `CREATE FUNCTION` | Define una función con instrucciones que se pueden ejecutar. |
| `TRIGGER` | Ejecuta automáticamente una función cuando ocurre un evento en una tabla. |
| `AFTER INSERT` | Indica que se ejecutará después de insertar un registro. |
| `FOR EACH ROW` | Ejecuta la función una vez por cada fila afectada. |
| `NEW` | Permite consultar los datos nuevos de la fila. |
| `TG_OP` | Indica la operación que activó el disparador, como INSERT. |
| `clock_timestamp()` | Obtiene la fecha y hora actuales. |

En el parcial, insertar un estudiante activa la función que guarda un evento con su nombre, su identificador y la fecha y hora. Puedes consultar el [código del punto 10](README.md#punto-10) y su [prueba completa](README.md#prueba-trigger).

<a id="transacciones"></a>
## Transacciones

Una transacción permite tratar varias operaciones como una unidad:

- `BEGIN;`: inicia la transacción.
- `COMMIT;`: confirma sus cambios.
- `ROLLBACK;`: deshace sus cambios.

Por eso la prueba del punto 10 muestra el evento de Laura Prueba y luego lo revierte con ROLLBACK. Tanto el estudiante como su evento pertenecen a la misma transacción. Los identificadores automáticos pueden dejar saltos aunque se reviertan las filas.

Dentro de una función PL/pgSQL, el bloque `BEGIN ... END` agrupa instrucciones del cuerpo de la función; ese BEGIN no inicia una transacción independiente.

<a id="roles"></a>
## Roles, usuarios y permisos

Un **rol** reúne privilegios. Un **usuario** es un rol que tiene habilitado `LOGIN`. Los roles existen en todo el servidor; los privilegios sobre tablas se conceden sobre objetos de la base correspondiente.

| Instrucción | Para qué sirve |
|---|---|
| `CREATE ROLE ... NOLOGIN` | Crea un grupo de permisos que no inicia sesión directamente. |
| `CREATE USER ... INHERIT` | Crea un usuario; las pertenencias con herencia habilitada permiten usar permisos de sus roles. |
| `GRANT SELECT ON ... TO ...` | Concede lectura sobre tablas. |
| `GRANT INSERT, UPDATE ON ... TO ...` | Permite agregar y modificar filas. |
| `GRANT USAGE ON SCHEMA ...` | Permite acceder a los objetos del esquema, según sus propios permisos. |
| `GRANT USAGE ON SEQUENCE ...` | Permite usar una secuencia, por ejemplo para obtener un identificador autoincremental. |
| `GRANT rol_padre TO usuario` | Asigna pertenencia a un rol. |
| `REVOKE SELECT ON ... FROM ...` | Retira una concesión de lectura. |
| `SET ROLE usuario` | Cambia el rol activo para comprobar sus permisos. |
| `RESET ROLE` | Recupera el rol original de la sesión en estas pruebas. |
| `SET LOCAL ROLE usuario` | Cambia el rol solamente durante la transacción actual. |
| `CURRENT_USER` | Muestra el rol con el que se evalúan los permisos. |
| `has_table_privilege(...)` | Comprueba si un rol tiene un privilegio sobre una tabla. |

Ejemplo del Taller 3, ejecutado una sola vez por el administrador sobre la base de calzado:

```sql
CREATE ROLE query_rol WITH NOLOGIN; GRANT USAGE ON SCHEMA public TO query_rol; GRANT SELECT ON ALL TABLES IN SCHEMA public TO query_rol; CREATE USER usuario_query WITH INHERIT; GRANT query_rol TO usuario_query;
```

Para probar la lectura desde una sesión administrativa:

```sql
SET ROLE usuario_query; SELECT CURRENT_USER; SELECT * FROM public.ciudad; RESET ROLE;
```

Para retirar el permiso sin borrar ni recrear al usuario:

```sql
REVOKE SELECT ON ALL TABLES IN SCHEMA public FROM query_rol;
```

Después se repite la prueba, no la creación. Si el usuario recibe `SELECT` por otro rol o una concesión directa, esa otra vía puede seguir permitiendo la lectura. [Documentación: GRANT](https://www.postgresql.org/docs/18/sql-grant.html) y [SET ROLE](https://www.postgresql.org/docs/18/sql-set-role.html).

`UPDATE` necesita además permiso `SELECT` sobre las columnas cuyos valores lee en una expresión o condición. Por ejemplo, filtrar por `ciudad_id` requiere lectura de esa columna. El [Taller 3](TALLER_3_CALZADO.md#punto-3) explica una prueba con valor constante dentro de una transacción que se revierte. [Documentación: UPDATE](https://www.postgresql.org/docs/18/sql-update.html).

<a id="psql"></a>
## Comandos de psql

Estos comandos pertenecen a la consola psql y se ejecutan sin punto y coma:

| Comando | ¿Para qué sirve? |
|---|---|
| `\c parcial_universidad` | Conectarse a la base del parcial. |
| `\dt` | Listar las tablas visibles. |
| `\d detalle_estudiante` | Consultar columnas y restricciones de esa tabla. |
| `\conninfo` | Mostrar la conexión actual. |
| `\pset pager off` | Mostrar resultados largos sin pausas del paginador. |
| `\r` | Limpiar el texto pendiente de la consulta. |

El indicador `parcial_universidad=#` muestra que estás en esa consola; no se copia junto con los códigos. Para ejecutar SQL, pega el bloque completo y finalízalo con `;`.

[← Volver al índice de los dos talleres](README.md)
