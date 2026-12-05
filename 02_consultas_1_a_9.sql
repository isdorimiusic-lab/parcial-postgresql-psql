-- Punto 1
SELECT f.nombre AS facultad, COUNT(c.id_carrera) AS cantidad_carreras, ROUND(AVG(c.semestres), 2) AS promedio_semestres FROM facultad AS f JOIN carrera AS c ON c.id_facultad = f.id_facultad GROUP BY f.id_facultad, f.nombre HAVING COUNT(c.id_carrera) > 3 ORDER BY cantidad_carreras DESC, facultad;

-- Punto 2
SELECT c.nombre AS carrera, COUNT(d.id_detalle_estudiante) AS cantidad_estudiantes, ROUND(AVG(d.promedio_general), 2) AS promedio_general_acumulado FROM carrera AS c JOIN detalle_estudiante AS d ON d.id_carrera = c.id_carrera JOIN estado_academico AS e ON e.id_estado = d.id_estado WHERE e.nombre IN ('Activo', 'Retenido') GROUP BY c.id_carrera, c.nombre HAVING COUNT(d.id_detalle_estudiante) >= 2 ORDER BY AVG(d.promedio_general) DESC, carrera;

-- Punto 3
SELECT f.nombre AS facultad, COUNT(d.id_detalle_estudiante) AS cantidad_graduados FROM facultad AS f JOIN carrera AS c ON c.id_facultad = f.id_facultad JOIN detalle_estudiante AS d ON d.id_carrera = c.id_carrera JOIN estado_academico AS e ON e.id_estado = d.id_estado WHERE e.nombre = 'Graduado' GROUP BY f.id_facultad, f.nombre HAVING COUNT(d.id_detalle_estudiante) >= 10 ORDER BY cantidad_graduados DESC, facultad;

-- Punto 4
SELECT c.nombre AS carrera, COUNT(d.id_detalle_estudiante) AS cantidad_no_graduados FROM carrera AS c JOIN detalle_estudiante AS d ON d.id_carrera = c.id_carrera JOIN estado_academico AS e ON e.id_estado = d.id_estado WHERE e.nombre NOT IN ('Graduado') GROUP BY c.id_carrera, c.nombre ORDER BY cantidad_no_graduados DESC, carrera;

-- Punto 5
SELECT p.codigo AS periodo_academico, COUNT(m.id_matricula) AS cantidad_matriculas FROM periodo_academico AS p JOIN matricula AS m ON m.id_periodo = p.id_periodo GROUP BY p.id_periodo, p.codigo HAVING COUNT(m.id_matricula) > 50 ORDER BY p.codigo ASC;

-- Punto 6
SELECT c.nombre AS carrera, anterior.nombre AS estado_anterior, nuevo.nombre AS estado_nuevo, COUNT(h.id_cambio) AS cantidad_cambios FROM historial_estado AS h JOIN detalle_estudiante AS d ON d.id_detalle_estudiante = h.id_detalle_estudiante JOIN carrera AS c ON c.id_carrera = d.id_carrera JOIN estado_academico AS anterior ON anterior.id_estado = h.id_estado_anterior JOIN estado_academico AS nuevo ON nuevo.id_estado = h.id_estado_nuevo GROUP BY c.id_carrera, c.nombre, anterior.id_estado, anterior.nombre, nuevo.id_estado, nuevo.nombre HAVING COUNT(h.id_cambio) > 5 ORDER BY cantidad_cambios DESC, carrera, estado_anterior, estado_nuevo;

-- Punto 7
SELECT f.nombre AS facultad, COUNT(DISTINCT d.id_detalle_estudiante) AS cantidad_estudiantes FROM facultad AS f, carrera AS c, detalle_estudiante AS d, matricula AS m WHERE c.id_facultad = f.id_facultad AND d.id_carrera = c.id_carrera AND m.id_detalle_estudiante = d.id_detalle_estudiante AND c.modalidad IN ('Presencial', 'Virtual', 'A distancia') GROUP BY f.id_facultad, f.nombre ORDER BY cantidad_estudiantes DESC, facultad;

-- Punto 8
SELECT d.codigo AS codigo_estudiante, d.nombre_completo AS nombre_estudiante, c.nombre AS carrera, COUNT(DISTINCT m.id_periodo) AS cantidad_periodos FROM detalle_estudiante AS d JOIN carrera AS c ON c.id_carrera = d.id_carrera JOIN matricula AS m ON m.id_detalle_estudiante = d.id_detalle_estudiante GROUP BY d.id_detalle_estudiante, d.codigo, d.nombre_completo, c.id_carrera, c.nombre HAVING COUNT(DISTINCT m.id_periodo) > 3 ORDER BY cantidad_periodos DESC, codigo_estudiante;

-- Punto 9
SELECT f.nombre AS facultad, c.nombre AS carrera, COUNT(d.id_detalle_estudiante) AS cantidad_estudiantes, ROUND(AVG(COALESCE(h.creditos_aprobados, 0)), 2) AS promedio_creditos_aprobados, ROUND(AVG(d.promedio_general), 2) AS promedio_academico_general FROM facultad AS f JOIN carrera AS c ON c.id_facultad = f.id_facultad JOIN detalle_estudiante AS d ON d.id_carrera = c.id_carrera LEFT JOIN ( SELECT m.id_detalle_estudiante, SUM(ha.creditos_aprobados) AS creditos_aprobados FROM matricula AS m JOIN historial_academico AS ha ON ha.id_matricula = m.id_matricula GROUP BY m.id_detalle_estudiante ) AS h ON h.id_detalle_estudiante = d.id_detalle_estudiante GROUP BY f.id_facultad, f.nombre, c.id_carrera, c.nombre HAVING AVG(COALESCE(h.creditos_aprobados, 0)) > 50 ORDER BY AVG(COALESCE(h.creditos_aprobados, 0)) DESC, carrera;
