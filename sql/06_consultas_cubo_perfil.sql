-- Consultas 12 a 14: roll-up, drill-down y pivot con la dimension Perfil del usuario.
-- Solo usan SQL estandar, por lo que corren igual en SQL Server 2016 SP1+ y en SQLite.
-- Se ejecutan sobre la vista v_cubo_calidad; no cambian el esquema.

-- 12) ROLL-UP de ubicacion (ciudad -> estado -> pais) con la dimension Perfil en columnas
SELECT pais, COUNT(*) sesiones, ROUND(AVG(latencia),1) lat_prom,
  ROUND(AVG(CASE WHEN experiencia_vr='ninguna'   THEN latencia END),1) lat_ninguna,
  ROUND(AVG(CASE WHEN experiencia_vr='basica'    THEN latencia END),1) lat_basica,
  ROUND(AVG(CASE WHEN experiencia_vr='frecuente' THEN latencia END),1) lat_frecuente
FROM v_cubo_calidad GROUP BY pais ORDER BY lat_prom;

-- 13) DRILL-DOWN de tiempo (mes -> semana) con la dimension Perfil (rango de edad)
SELECT mes, COUNT(*) sesiones, ROUND(AVG(latencia),1) lat_prom,
  ROUND(AVG(CASE WHEN rango_edad='18-24' THEN latencia END),1) lat_18_24,
  ROUND(AVG(CASE WHEN rango_edad='25-34' THEN latencia END),1) lat_25_34,
  ROUND(AVG(CASE WHEN rango_edad='35+'   THEN latencia END),1) lat_35_mas
FROM v_cubo_calidad GROUP BY mes ORDER BY mes;
-- (segundo nivel: se agrega semana al GROUP BY y se filtra el mes de interes)

-- 14) PIVOT: rango de edad (filas) contra categoria de error (columnas)
SELECT COALESCE(rango_edad,'sin dato') rango_edad, COUNT(*) sesiones,
  SUM(CASE WHEN categoria_error='red'           THEN 1 ELSE 0 END) red,
  SUM(CASE WHEN categoria_error='dispositivo'   THEN 1 ELSE 0 END) dispositivo,
  SUM(CASE WHEN categoria_error='autenticacion' THEN 1 ELSE 0 END) autenticacion,
  SUM(CASE WHEN categoria_error IS NULL         THEN 1 ELSE 0 END) sin_error
FROM v_cubo_calidad GROUP BY COALESCE(rango_edad,'sin dato') ORDER BY rango_edad;
