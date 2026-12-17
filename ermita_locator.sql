WITH st AS (
  SELECT names.primary AS name, geometry g FROM `bigquery-public-data.overture_maps.segment`
  WHERE bbox.xmin BETWEEN -99.20 AND -98.95 AND bbox.ymin BETWEEN 19.28 AND 19.42
    AND names.primary IN ('Calzada Ermita Iztapalapa','Privada Ermita Iztapalapa')
), station AS (
  SELECT ST_CENTROID(ST_UNION_AGG(geometry)) p FROM `bigquery-public-data.overture_maps.place`
  WHERE bbox.xmin BETWEEN -99.11 AND -99.09 AND bbox.ymin BETWEEN 19.35 AND 19.36
    AND names.primary IN ('Transbordo Atlalilco (Líneas 8 y 12)','Metro Atlalilco','Ermita Iztapalapa Metro Atlalilco')
), col AS (SELECT ST_GEOGPOINT(-99.0979577, 19.3539078) p),
rr AS (SELECT sr, cr FROM UNNEST([300, 500, 800]) sr, UNNEST([400, 600, 800, 20000]) cr),
clip AS (
  SELECT sr, cr, st.name, ST_INTERSECTION(st.g, ST_INTERSECTION(ST_BUFFER(station.p, sr), ST_BUFFER(col.p, cr))) g
  FROM st, station, col, rr
  WHERE ST_DWITHIN(st.g, station.p, sr) AND ST_DWITHIN(st.g, col.p, cr)
), cells AS (
  SELECT sr, cr, name, ST_LENGTH(g) len, `carto-un`.carto.H3_POLYFILL_MODE(ST_BUFFER(g, 5), 8, 'intersects') h8, `carto-un`.carto.H3_POLYFILL_MODE(ST_BUFFER(g, 5), 9, 'intersects') h9
  FROM clip WHERE ST_LENGTH(g) > 0
)
SELECT a.sr AS station_m, a.cr AS colonia_m, a.calzada_m, a.privada_m, b.h3_res8_cells, b.h3_res9_cells, b.res8
FROM (SELECT sr, cr, ROUND(SUM(IF(name LIKE 'Calzada%', len, 0))) calzada_m, ROUND(SUM(IF(name LIKE 'Privada%', len, 0))) privada_m FROM cells GROUP BY 1,2) a
JOIN (SELECT sr, cr, COUNT(DISTINCT IF(res=8,h,NULL)) h3_res8_cells, COUNT(DISTINCT IF(res=9,h,NULL)) h3_res9_cells, STRING_AGG(DISTINCT IF(res=8,h,NULL)) res8
      FROM (SELECT sr, cr, 8 res, h FROM cells, UNNEST(h8) h UNION ALL SELECT sr, cr, 9, h FROM cells, UNNEST(h9) h) GROUP BY 1,2) b USING (sr, cr)
ORDER BY 1,2
