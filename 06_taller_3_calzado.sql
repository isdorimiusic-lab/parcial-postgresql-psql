\set ON_ERROR_STOP on
\set AUTOCOMMIT on
\pset pager off
-- Taller 3. Ejecutar una sola vez como postgres, conectado a Calzado.
-- Requiere la base del docente. No vuelve a crearla.
-- 1. Roles padre
CREATE ROLE query_rol WITH NOLOGIN; CREATE ROLE upsert_rol WITH NOLOGIN;
-- 2. Permisos
GRANT USAGE ON SCHEMA public TO query_rol, upsert_rol; GRANT SELECT ON ALL TABLES IN SCHEMA public TO query_rol; GRANT INSERT, UPDATE ON ALL TABLES IN SCHEMA public TO upsert_rol; GRANT USAGE ON ALL SEQUENCES IN SCHEMA public TO upsert_rol;
-- 3. Usuarios y pruebas
CREATE USER usuario_query WITH INHERIT; CREATE USER usuario_upsert WITH INHERIT; GRANT query_rol TO usuario_query; GRANT upsert_rol TO usuario_upsert;
SET ROLE usuario_query; SELECT CURRENT_USER AS usuario_activo; SELECT * FROM public.ciudad; RESET ROLE;
SET ROLE usuario_query;
\set ON_ERROR_STOP off
INSERT INTO public.ciudad (nombre, departamento) VALUES ('Cartagena', 'Bolivar');
\set ON_ERROR_STOP on
RESET ROLE;
BEGIN; SET LOCAL ROLE usuario_upsert; SELECT CURRENT_USER AS usuario_activo; INSERT INTO public.ciudad (nombre, departamento) VALUES ('Cartagena', 'Bolivar'); UPDATE public.ciudad SET departamento = 'Prueba'; ROLLBACK;
SET ROLE usuario_upsert;
\set ON_ERROR_STOP off
SELECT * FROM public.ciudad;
\set ON_ERROR_STOP on
RESET ROLE;
-- 4. Se repiten las pruebas; NO se crean otra vez los usuarios.
RESET ROLE; REVOKE SELECT ON ALL TABLES IN SCHEMA public FROM query_rol;
SET ROLE usuario_query; SELECT CURRENT_USER AS usuario_activo;
\set ON_ERROR_STOP off
SELECT * FROM public.ciudad;
\set ON_ERROR_STOP on
RESET ROLE;
SET ROLE usuario_upsert; SELECT CURRENT_USER AS usuario_activo;
\set ON_ERROR_STOP off
SELECT * FROM public.ciudad;
\set ON_ERROR_STOP on
RESET ROLE;
SELECT rol AS usuario, has_table_privilege(rol, 'public.ciudad', 'SELECT') AS puede_consultar, has_table_privilege(rol, 'public.ciudad', 'INSERT') AS puede_insertar, has_table_privilege(rol, 'public.ciudad', 'UPDATE') AS puede_actualizar FROM (VALUES ('usuario_query'), ('usuario_upsert')) AS usuarios(rol);
-- 5. Referencias de pedidos recientes
SELECT DISTINCT r.codigo AS codigo_referencia, r.nombre AS referencia, tc.nombre AS tipo_calzado, r.precio_unitario, t.valor AS talla, co.nombre AS color FROM public.referencia AS r JOIN public.tipo_calzado AS tc ON tc.tipo_calzado_id = r.tipo_calzado_id JOIN public.referencia_presentacion AS rp ON rp.referencia_id = r.referencia_id JOIN public.talla AS t ON t.talla_id = rp.talla_id JOIN public.color AS co ON co.color_id = rp.color_id JOIN public.detalle_pedido AS dp ON dp.referencia_presentacion_id = rp.referencia_presentacion_id JOIN public.pedido_proveedor_distribuidor AS ppd ON ppd.pedido_proveedor_distribuidor_id = dp.pedido_proveedor_distribuidor_id JOIN public.pedido AS p ON p.pedido_id = ppd.pedido_id WHERE p.fecha_pedido BETWEEN CURRENT_DATE - INTERVAL '2 months' AND CURRENT_DATE ORDER BY r.codigo, t.valor, co.nombre;
-- 6. Distribuidores sin pedidos
SELECT d.razon_social AS distribuidor, c.nombre AS ciudad FROM public.distribuidor AS d JOIN public.ciudad AS c ON c.ciudad_id = d.ciudad_id WHERE NOT EXISTS (SELECT 1 FROM public.pedido_proveedor_distribuidor AS ppd WHERE ppd.distribuidor_id = d.distribuidor_id) ORDER BY d.razon_social;
-- Los cuatro errores de permiso anteriores son intencionales.
-- Las pruebas opcionales de fechas y distribuidor estan en TALLER_3_CALZADO.md.
