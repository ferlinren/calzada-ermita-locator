# Calzada Ermita: placing a news event without choosing a street

One worked example on open data (Overture Maps, OpenStreetMap, H3): clip the candidate streets by the clues a news report already gives (metro station, neighbourhood) and read the answer on the H3 grid.

Page: https://ferlinren.github.io/calzada-ermita-locator/

`ermita_locator.sql` is the sensitivity query (BigQuery + CARTO Analytics Toolbox). `data.geojson` holds the geometries shown on the map.
