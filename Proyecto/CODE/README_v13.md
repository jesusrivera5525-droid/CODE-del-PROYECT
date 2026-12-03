# README — Importadores de datasets de laberinto acuático de Morris → formato MATLAB estándar

Versión del formato: 2.0

## 1. Qué hace

Para cada dataset hay **un importador** (`CODE/import/import_<dataset>.m`) que:

1. Lee los datos originales **sin modificar ninguna coordenada ni tiempo**.
2. Separa **WT (C57BL/6)** de las demás cepas (**OTHER**).
3. Guarda **un archivo `.mat` por trayectoria** (un ensayo de un ratón en un día), con el mismo formato en todos los datasets.
4. Vuelve a leer cada archivo escrito y lo compara con lo convertido.
5. Escribe tablas de metadatos e índices.

## 2. Estructura de carpetas

```
Proyecto/
├── CODE/
│   ├── README.md                      (este archivo)
│   ├── common/                        piezas compartidas por todos los importadores (no tocar)
│   │   ├── standard_schema.m              define el formato Y los nombres de las carpetas
│   │   ├── dataset_name_v1.m                 código de dataset (PF, RT, VC, CD...) -> nombre; una fila por dataset nuevo
│   │   ├── fase_experimento_v2.m             fase del experimento según dataset y día (PF, RT, RD; probe en los demás)
│   │   ├── check_trial_struct.m           revisa el contenido de una trayectoria
│   │   ├── validate_trial_mat.m           revisa un archivo .mat de trayectoria
│   │   ├── write_standard_dataset.m       escribe carpetas, archivos y verifica
│   │   ├── write_concat_dataset_v1.m      escribe el .mat con todas las trayectorias de un dataset concatenadas (sección 26)
│   │   ├── write_dataset_metadata.m       escribe tablas de metadatos
│   │   └── write_indices.m                escribe los índices
│   ├── import/
│   │   ├── import_rtrack_json_v1.m        importador de Rtrack (v1: además escribe el archivo concatenado; sección 26)
│   │   ├── import_pathfinder_csv_v3.m     importador de Pathfinder (v2: ensayo ordenado por hora, sección 23; v3: archivo concatenado, sección 26)
│   │   ├── import_value_complexity_xlsx_v2.m importador de Value-complexity (Amir et al. 2020, código VC)
│   │   ├── import_cyclinD2_mwm_xlsx_v2.m  importador de Cyclin D2 (código CD)
│   │   └── import_RODA_xlsx_v4.m          importador de RODA (código RD); usa write_standard_dataset como los demás
│   ├── extracted_metrics/             funciones de métricas (PF_*, RT_*, RD_*, RODA/); el Tabulador y el Agrupador la agregan al path solos
│   └── analysis/                      funciones de análisis (leen los .mat estándar)
│       ├── Tabulador_Metricas_Trayectorias_v3.m
│       ├── Agrupador_Trayectorias_v3.m
│       ├── Cascada_Pathfinder_v3.m
│       ├── Prueba_metricas_PF_v1.m   dibuja cada métrica de PF sobre la trayectoria de UN ensayo (una figura por métrica)
│       ├── Comparar_Pathfinder_Original_v2.m   compara nuestra versión de PF con los resultados del software original (v1 queda como respaldo)
│       ├── Prueba_Sintetica_Tabulador_Agrupador_v2.m
│       ├── analisis_trayectoria_v8.m
│       ├── graficar_segmentos_tiempo_v6.m
│       ├── graficar_segmentos_distancia_v6.m
│       └── metricas_globales_v6.m
└── DATA/
    ├── ORIGINAL_RAW_DATA/             datos ORIGINALES (puestos a mano, sin modificar); los importadores LEEN de aquí
    │   ├── Rtrack/Raw_Data_Rtrack.json
    │   ├── Pathfinder/*.csv   (los 16 CSV de trayectorias) y Pathfinder/ORIGINAL_OUTPUT_DATA/ (15 CSV de RESULTADOS del software original)
    │   ├── ValueComplexity/MWM_ratones_WT_datos_crudos.xlsx
    │   ├── CyclinD2/  (contiene Raw_MWM_Data: WT|KO/GK-XXXX/Day_N/Trial_M.xlsx)
    │   └── RODA/raw data RODA/  (set1, set2, set3; set3 trae day4_probe, day4_reversal y problem) y calibration_data.mat en RODA/
    ├── METADATA_DATASETS/
    │   └── Metadatos_Rtrack/
    │       ├── metadatos_Rtrack.csv       una fila por trayectoria
    │       ├── resumen_Rtrack.csv         una fila por ratón
    │       └── LEEME_Rtrack.txt           cómo leer IDs, cepas, rutas, notas del dataset
    ├── DATASET_ADAPTED_RAW_DATA/      datos adaptados al formato estándar, ordenados por dataset
    │   └── DATA_Rtrack/
    │       ├── WT/
    │       │   └── RT-B6-09/
    │       │       └── RT-B6-09-01/
    │       │           ├── RT-B6-09-01-01.mat
    │       │           └── RT-B6-09-01-02.mat ...
    │       └── OTHER/RT-D2-09/RT-D2-09-01/RT-D2-09-01-01.mat ...
    ├── All_RAW_BY_DATASET/            un .mat por dataset con TODAS sus trayectorias concatenadas (sección 26)
    │   └── Rtrack/RT_ALL_TRAJECTORIES.mat (+ LEEME_RT_ALL_TRAJECTORIES.txt)
    └── ALL_ADAPTED_RAW_DATA/          los mismos datos adaptados, todos los datasets juntos
        ├── WT/RT-B6-09-01-01.mat ...      todas las trayectorias WT de todos los datasets, juntas
        ├── OTHER/RT-D2-09-01-01.mat ...   todas las demás cepas, juntas
        └── INDICE/
            ├── INDICE_MASTER.txt          cómo leer los IDs + datasets registrados
            └── INDICE_POR_DATASET/
                └── INDICE_Rtrack.txt      lista de IDs convertidos de Rtrack
```

**Qué es cada carpeta de `DATA`** (los nombres se definen una sola vez, en `common/standard_schema.m`):

| Carpeta | Qué contiene | Quién la escribe |
|---|---|---|
| `ORIGINAL_RAW_DATA` | Datos originales tal como se descargaron, una subcarpeta por dataset | Tú, a mano (los importadores solo la leen) |
| `DATASET_ADAPTED_RAW_DATA` | Los mismos datos ya convertidos al formato estándar, ordenados por dataset > grupo > ratón > día | Los importadores |
| `ALL_ADAPTED_RAW_DATA` | Copia idéntica de los adaptados, todos los datasets juntos (`WT` / `OTHER`), más los índices | Los importadores |
| `METADATA_DATASETS` | Tablas y `LEEME` de cada dataset | Los importadores |

Los archivos de `ALL_ADAPTED_RAW_DATA` son **copias idénticas** de los de `DATASET_ADAPTED_RAW_DATA` (misma trayectoria, dos lugares). `ALL_ADAPTED_RAW_DATA` separa `WT` y `OTHER` para que las B6 nunca queden mezcladas con otras cepas.

## 3. Cómo correrlo

Requisito: MATLAB R2016b o posterior.

1. Deja `Raw_Data_Rtrack.json` en `DATA/ORIGINAL_RAW_DATA/Rtrack/`.
2. En MATLAB, en **Current Folder** entra a `CODE/import`.
3. Abre `import_rtrack_json.m` y pulsa **Run** (o escribe `import_rtrack_json` en la Command Window).
4. Al final debe decir `Verificacion OK: 300 archivos en cada carpeta` y `=== listo ===`.

**Qué modificar:** nada, si las carpetas están como en la sección 2. Si no, edita solo el bloque `CONFIGURACION` del importador (`cfg.dataDir` y `cfg.inputFile`), o usa `import_rtrack_json('C:\ruta\al.json', 'C:\ruta\DATA')`.

Si corres el importador otra vez, sobrescribe los mismos archivos con el mismo contenido. No borra nada.

**Los `RT_WT.mat` y `RT_OTHER.mat` de la versión 1.0 ya no sirven:** puedes borrarlos.

## 4. Cómo leer el ID

Formato: **`DATASET-CEPA-RATON-DIA-ENSAYO`**

```
RT-B6-09-01-01
|  |  |  |  +-- ensayo (trial) dentro del día
|  |  |  +----- día
|  |  +-------- número de ratón (el que trae el dataset original)
|  +------------ cepa (B6 = C57BL/6, D2 = DBA/2)
+--------------- dataset (RT = Rtrack, PF = Pathfinder, ...)
```

El ID es también el nombre del archivo (`RT-B6-09-01-01.mat`) y el nombre de las carpetas: `RT-B6-09` es el ratón y `RT-B6-09-01` es su día 1. El número de ratón se repite entre cepas (B6-09 y D2-09 son animales distintos); por eso el ID lleva la cepa.

## 5. Qué contiene cada archivo `.mat` (igual en todos los datasets)

```matlab
load('RT-B6-09-01-01.mat')
```
crea estas variables, y solo estas:

| Variable | Contenido |
|---|---|
| `id` | texto, igual al nombre del archivo sin `.mat` |
| `probe` | `true`/`false`: ensayo marcado como *probe* por el dataset original |
| `t` | tiempo en **segundos** desde el inicio del ensayo (columna) |
| `x`, `y` | posición en las unidades del dataset original (columnas) |
| `arena` | `cx`, `cy`, `r` (centro y radio de la arena) y `goal_x`, `goal_y`, `goal_r` (centro y radio de la plataforma) |

**`t(k)`, `x(k)` y `y(k)` son siempre la misma muestra.** Una muestra sin posición aparece como `NaN` en `x` e `y`, y `t` conserva su instante.

Cepa, ratón, día y ensayo **no** se repiten dentro del archivo: se leen del `id`. Constantes del dataset (unidades, duración nominal) están en su `LEEME`, no en cada archivo.

Ejemplos:

```matlab
load('RT-B6-09-01-01.mat')
th = linspace(0, 2*pi, 200);
figure; hold on; axis equal
plot(x, y, '-')
plot(arena.cx + arena.r*cos(th),         arena.cy + arena.r*sin(th),         'k')   % arena
plot(arena.goal_x + arena.goal_r*cos(th), arena.goal_y + arena.goal_r*sin(th), 'r')   % plataforma

ok = ~isnan(x);  plot(t(ok), x(ok))     % solo muestras con posición
validate_trial_mat('RT-B6-09-01-01.mat') % comprobar que cumple el formato
```

Para abrir todos los ensayos de un día:

```matlab
files = dir('ALL_ADAPTED_RAW_DATA/WT/RT-B6-09-01-*.mat');
for k = 1:numel(files)
    S = load(fullfile(files(k).folder, files(k).name));
    % S.t, S.x, S.y, S.arena, S.id, S.probe
end
```

## 6. Tablas de metadatos (`DATA/METADATA_DATASETS/Metadatos_Rtrack/`)

Todas las rutas son **relativas a la carpeta `DATA`** y usan `/`.

- **`metadatos_Rtrack.csv`**, una fila por trayectoria: `archivo`, `probe`, `ruta_DATASET_ADAPTED_RAW_DATA`, `ruta_ALL_ADAPTED_RAW_DATA`, `archivo_raw_original` (el JSON de donde sale) y `registro_en_original` (qué registro del JSON, p. ej. `Track_4`).
- **`resumen_Rtrack.csv`**, una fila por ratón: `cepa`, `raton`, `n_dias`, `n_trials`, `ruta_carpeta`. Con esto se ve cuántas cepas, cuántos ratones y cuántos ensayos por ratón hay.
- **`LEEME_Rtrack.txt`**: cómo leer los IDs, cepas, rutas, contenido de los archivos y notas propias del dataset.

Se abren con Excel o con `readtable('metadatos_Rtrack.csv')`.

## 7. Índices (`DATA/ALL_ADAPTED_RAW_DATA/INDICE/`)

- **`INDICE_MASTER.txt`**: explica cómo leer los IDs y lista los datasets registrados (se actualiza solo con cada importación).
- **`INDICE_POR_DATASET/INDICE_Rtrack.txt`**: encabezado con totales (registros en el original, convertidos, WT, OTHER) y la lista de IDs. **Solo aparecen trayectorias cuyo archivo se escribió, se volvió a leer y coincide exactamente** con lo convertido.

## 8. Garantías sobre los datos

- `t`, `x`, `y` son los valores **crudos** del original (`raw.t`, `raw.x`, `raw.y`): sin interpolar, suavizar ni recortar. **Único cambio: x e y de Rtrack se pasan a cm** (× 150/95, porque la arena de Rtrack mide 300 cm de diámetro).
- Las muestras vacías del original **no se eliminan**: quedan como `NaN` y `t` conserva su instante.
- Todas las revisiones de los datos ocurren **antes** de escribir: ante un error, el importador se detiene sin crear ninguna carpeta ni archivo (probado con un JSON alterado y con una cepa desconocida).
- Verificación cruzada contra las coordenadas normalizadas que Rtrack guarda aparte en el mismo JSON.
- Después de escribir, cada archivo se lee de nuevo y se compara con lo convertido (comparación exacta, `NaN` incluidos).
- Verificación hecha para los archivos incluidos: las **221 016 muestras** de las 300 trayectorias se compararon contra el JSON con una herramienta independiente (Python): **0 diferencias**; los 600 archivos están, las copias de `ALL_ADAPTED_RAW_DATA` son idénticas byte a byte, y cada trayectoria aparece una sola vez.

## 9. Particularidades del dataset Rtrack

Están también en `LEEME_Rtrack.txt`, generadas desde los datos:

- 300 trayectorias: 10 ratones (números 6 a 10 en cada cepa) × 5 días × 6 ensayos. **150 B6 (WT)** y **150 D2 (OTHER)**.
- **La plataforma cambia de lugar:** días 1–3 (`Arena_SW`) en x=121.893, y=154.683; días 4–5 (`Arena_NE`) en x=140.427, y=51.3235. Usa siempre `arena.goal_*` del ensayo.
- Ensayos *probe* (según la fuente): día 3 y día 5, ensayo 6.
- **366 muestras sin posición** en 80 trayectorias (`NaN`).
- **1 219 muestras** fuera del radio de la arena (hasta 1.07 veces el radio); se conservan tal cual.
- Las unidades originales (arena de radio 95) no están declaradas en el JSON; con la arena de **300 cm** de diámetro y la plataforma de **11 cm** (indicados por el usuario) los archivos quedan en **cm**: `arena.r = 150`, `arena.goal_r = 5.5`.

## 10. Nota de verificación

El código se ejecutó y verificó en GNU Octave 8.4 (compatible con MATLAB). **Aún no se ha ejecutado en MATLAB.** La primera vez, corre `import_rtrack_json`; si aparece cualquier `error:`, copia el mensaje completo y envíamelo.

Los textos generados no llevan acentos a propósito, para evitar problemas de codificación entre sistemas.

## 11. Agregar un dataset nuevo

Cada dataset nuevo necesita **solo un importador nuevo** en `CODE/import/` que lea su formato (sus originales van en `DATA/ORIGINAL_RAW_DATA/<Dataset>/`, y el importador arma esa ruta con `sch.dir_original`, sin escribir nombres de carpeta a mano) y arme las trayectorias; las carpetas, los archivos `.mat`, la verificación, los metadatos y los índices los hace `common/`, así todos quedan idénticos.

---

## 12. Importador de Pathfinder — `import_pathfinder_csv.m` (código `PF`)

**Qué lee:** los 16 archivos `.csv` del dataset de Pathfinder (exportación tipo WaterMaze), que deben estar en `DATA/ORIGINAL_RAW_DATA/Pathfinder/`: 15 con un animal cada uno (`31-1.csv` … `37-3.csv`) y uno con 20 animales (`water-maze_search_data_animals_21-30.csv`), que se **separa por animal** usando la etiqueta de cada ensayo. En cada CSV hay 3 columnas por ensayo (x, y, t) y, arriba, la etiqueta del animal, la fecha y la hora.

**Cómo correrlo:** igual que Rtrack: en MATLAB, Current Folder en `CODE/import` y `import_pathfinder_csv` (o botón Run). Tarda menos de un par de minutos. Los resultados van a las mismas carpetas (`DATASET_ADAPTED_RAW_DATA/DATA_Pathfinder`, `ALL_ADAPTED_RAW_DATA`, `METADATA_DATASETS/Metadatos_Pathfinder`, índices), con el formato 2.0 **idéntico** al de Rtrack. El formato de los `.mat` no cambió; solo cambiaron los nombres de las carpetas (ver sección 14).

**Convenciones de este dataset**

| Tema | Cómo quedó |
|---|---|
| Cepa | Los archivos no la dicen: todos se asignaron a C57BL/6 (`B6`, grupo WT) por indicación del usuario. No hay archivo `OTHER`. |
| ID | `PF-B6-RRR-DD-EE`. Las etiquetas originales son `caja-animal` (p. ej. `30-2`); el `*` no puede ir en nombres de archivo de Windows, así que el ratón se escribe **caja×10 + animal**: `30-2` → `302`, `21-4` → `214`. La etiqueta original se conserva en la columna `registro_en_original` de la tabla de metadatos. |
| Día y ensayo | Día = orden de las fechas de cada animal (25/mayo/2007 = día 1; 15 días); ensayo = posición dentro del día. |
| Asterisco | 197 ensayos tienen `*` pegado a la etiqueta del animal. Se conserva en `registro_en_original` y como `*` junto al ID en `INDICE_Pathfinder.txt`. No se interpretó como probe (ver LEEME). |
| Sondeos | Días 9 y 14 (indicados por el usuario): `probe = true` y `(sondeo)` junto al ID en el índice (70 ensayos). |
| Unidades | Los CSV están en cm y **se dejan en cm** (sin conversión). El tiempo no se modifica. |
| Arena y plataforma | Alberca de **100 cm** y plataforma de 9 cm (indicados por el usuario; el diámetro de 100 cm se confirmó con los ensayos 1 y 2). El **centro** de la alberca y las **tres posiciones de plataforma** (días 1–10, 11–14 y 15) **no vienen en los archivos**: se estimaron de los datos y quedan escritas en el LEEME. |
| Ensayos `(NaN)` | 2 ensayos traen una sola muestra con posición NaN: `31-1` día 8 ensayo 4 (`PF-B6-311-08-04`) y `26-1` día 10 ensayo 2 (`PF-B6-261-10-02`). **Se guardan** con su ID normal y llevan `(NaN)` junto al ID en el índice. |
| Etiquetas de Excel | En el CSV grande Excel convirtió `21-1` en `21-Jan`, `21-2` en `21-Feb`…: se corrigieron (931 ensayos) y la etiqueta tal como estaba queda en `registro_en_original`. |

**Qué modificar (bloque `CONFIGURACION` del importador):** `cfg.inputDir` (carpeta de los CSV), `cfg.arenaDiameterCm` y `cfg.platformDiameterCm` (geometría), `cfg.arenaCenterCm` (centro estimado), `cfg.probeDays`, `cfg.phaseDays` y `cfg.strainCode`/`cfg.strainGroup`.

**Salida esperada en pantalla:** `Ensayos leidos en total: 1890`, `Animales: 35`, `Verificacion OK: 1890 archivos en cada carpeta`, `convertidos y verificados: 1890 (WT: 1890, OTHER: 0) | excluidos: 0`.

**Verificación realizada:** las 1 890 trayectorias se compararon contra los CSV con una herramienta independiente (t, x e y idénticos; mismos IDs; copias idénticas): 0 diferencias. El código se ejecutó en Octave 8.4; falta correrlo en tu MATLAB.

---

## 13. Funciones de análisis (`CODE/analysis/`, versión v6)

Leen **directamente** los `.mat` estándar de `DATA/ALL_ADAPTED_RAW_DATA` (un archivo por trayectoria); la alberca y la plataforma de cada ensayo vienen dentro del archivo (`arena`), así que no hay nada hardcodeado. Cada función empieza con una **sección editable** entre banners `=====`. Detalle completo en `Guias/Guia_herramienta_analisis_v4.pdf`.

| Función | Para qué | Qué editar |
|---|---|---|
| `analisis_trayectoria_v8` | Grafica y compara 1 o varios ensayos (6 figuras separadas) y devuelve la tabla de métricas | lista `ensayos_a_analizar` (IDs) |
| `graficar_segmentos_tiempo_v6` | Un ensayo coloreado por segmentos de tiempo | `ensayo` y `dt_seg` |
| `graficar_segmentos_distancia_v6` | Un ensayo coloreado por segmentos de distancia nadada | `ensayo` y `d_seg` |
| `metricas_globales_v6` | Tabla de métricas (una fila por ensayo) de un ratón o de todo un dataset; guarda Excel y `.mat` en `DATA/Resultados_Analisis/<Dataset>/Metadatos_Globales_<Dataset>_<ratón>_v6.xlsx` | `dataset_codigo` y `raton` |

Ejemplos: `analisis_trayectoria_v8({'PF-B6-311-01-01','PF-B6-311-09-01'})`, `graficar_segmentos_distancia_v6('PF-B6-311-01-04', 100)`, `metricas_globales_v6('31-1')`.

Los segmentos usan 8 colores muy distintos entre vecinos y alternan tipo de línea (continua, puntos chicos, rayas chicas); en la leyenda se llaman `S_1`, `S_2`…, y la ventana de comandos imprime cada segmento con su distancia y su tiempo. Los NaN se descartan renglón completo antes de calcular. Requiere MATLAB R2021a o posterior (`pdist2` es opcional).

---

## 14. Cambio de nombres de carpetas

Se reorganizaron los nombres para que quede claro qué hay en cada sitio. El formato de los `.mat` y el de los IDs **no cambiaron**.

| Antes | Ahora |
|---|---|
| `DATA/Rtrack/`, `DATA/Pathfinder/` (originales) | `DATA/ORIGINAL_RAW_DATA/Rtrack/`, `DATA/ORIGINAL_RAW_DATA/Pathfinder/` |
| `RAW_DATA_DATASETS` | `DATASET_ADAPTED_RAW_DATA` |
| `ALL_RAW_DATA` | `ALL_ADAPTED_RAW_DATA` |
| `Metadatos_Datasets` | `METADATA_DATASETS` |
| `CODE/métricas_extraídas` | `CODE/extracted_metrics` |

Cambios que arrastran:

- Las columnas de `metadatos_<dataset>.csv` pasaron de `ruta_RAW_DATA_DATASETS` / `ruta_ALL_RAW_DATA` a `ruta_DATASET_ADAPTED_RAW_DATA` / `ruta_ALL_ADAPTED_RAW_DATA`.
- La columna `archivo_raw_original` y el campo `FUENTE` de los índices ahora incluyen `ORIGINAL_RAW_DATA/` (p. ej. `ORIGINAL_RAW_DATA/Rtrack/Raw_Data_Rtrack.json`).
- `INDICE_MASTER.txt` lista también la carpeta `ORIGINAL_RAW_DATA`.
- `Tabulador_Metricas_Trayectorias_v2` y `Agrupador_Trayectorias_v2` buscan la carpeta de métricas por su nombre exacto `extracted_metrics` (antes la reconocían con o sin acentos); si la renombras, hay que cambiar esa línea en ambas.
- Los nombres de subcarpeta por dataset (`DATA_<dataset>`, `Metadatos_<dataset>`) no cambiaron.
- Para actualizar todo, borra las carpetas con los nombres viejos y vuelve a correr cada importador (los índices y metadatos se regeneran).

## 15. Correcciones tras correr los importadores (VC y CD)

- **Perfil de arena:** `PF_estandarizar_arena` mandaba a cualquier dataset que no fuera RT o RD al perfil de Pathfinder (alberca de 100 cm), así que CD (200 cm) y VC (120 cm) se reescalaban a la mitad o casi. Ahora hay un perfil `GEN` (`extracted_metrics/GEN_estandarizar_arena.m`): usa la alberca y la plataforma que trae el propio `.mat` (escala 1). El Tabulador lo elige solo para cualquier dataset que no sea PF, RT ni RD.
- **Alberca en las figuras:** `analisis_trayectoria_v5` y las dos `graficar_segmentos_*_v5` dibujan siempre la geometría del archivo (CD: radio 100 cm = 200 cm de diámetro). Ahora la leyenda dice `alberca (200 cm de diametro)` y la ventana de comandos imprime diámetro, radio y plataforma de cada ensayo.
- **Segmentos por distancia:** `d_seg` vacío = 1 radio de la alberca de cada ensayo (50 cm en Pathfinder, 100 cm en CyclinD2); un valor en cm sigue funcionando.
- **Velocidad suavizada:** la ventana del panel 3 ahora es de 1 s (en Pathfinder son las mismas 5 muestras de antes); antes eran 5 muestras fijas, que en un dataset con muestreo más rápido son mucho menos tiempo.
- **`metricas_globales_v5`:** acepta un ID de cualquier dataset (`'CD-B6-985-01-01'` o `'CD-B6-985'`) o `metricas_globales_v5(985, 'CD')`. También filtra por cepa: antes, en Rtrack, el ratón 9 juntaba B6-09 y D2-09, que son animales distintos.
- **Fases del experimento:** una sola `fase_experimento_v1.m` en `common` (antes había una copia en cada función). Pathfinder igual que antes; Rtrack: días 1-3 `Adquisicion`, días 4-5 `Plataforma movida`, y `Probe` si el ensayo está marcado; VC y CD solo distinguen `Probe`.
- **Nombres de dataset:** `dataset_name_v1.m` reemplaza las tablas que tenían escritas el Tabulador, el Agrupador, la Cascada y `metricas_globales_v5`. Para un dataset nuevo basta una fila ahí.

## 16. Versiones de los archivos (histórico)

Con las correcciones de la sección 15 se subió la versión de los archivos que cambiaron; las versiones anteriores se guardan en el histórico.

| Antes | Ahora |
|---|---|
| `analisis_trayectoria_v4`, `graficar_segmentos_tiempo_v4`, `graficar_segmentos_distancia_v4`, `metricas_globales_v4` | `..._v5` |
| `Tabulador_Metricas_Trayectorias_v1`, `Agrupador_Trayectorias_v1`, `Cascada_Pathfinder_v1` | `..._v2` |
| `Prueba_Sintetica_Tabulador_Agrupador`, `README.md` | `..._v1` |
| `import_RODA_xlsx` (sin versión) | `import_RODA_xlsx_v1` (sección 17) → `import_RODA_xlsx_v2` (sección 19) |
| `import_value_complexity_xlsx`, `import_cyclinD2_mwm_xlsx` (sin versión) | `..._v1` (ver sección 18) |
| `analisis_trayectoria_v5`, `graficar_segmentos_tiempo_v5`, `graficar_segmentos_distancia_v5`, `metricas_globales_v5` | `..._v6` (sección 20) |
| `Tabulador_Metricas_Trayectorias_v2`, `Agrupador_Trayectorias_v2`, `Cascada_Pathfinder_v2` | `..._v3` (sección 20) |
| `Prueba_Sintetica_Tabulador_Agrupador_v1`, `LEEME_instalacion` (sin versión) | `..._v2`, `LEEME_instalacion_v1` |
| `fase_experimento_v1`, `import_RODA_xlsx_v2` | `fase_experimento_v2`, `import_RODA_xlsx_v3` |
| `README_v2.md` | `README_v6.md` |
| (nuevos) `dataset_name`, `fase_experimento` | `dataset_name_v1`, `fase_experimento_v1` (van en `CODE/common`) |

La carpeta `extracted_metrics` conserva su nombre (el Tabulador y el Agrupador la buscan por ese nombre exacto) y también `PF_estandarizar_arena` y `GEN_estandarizar_arena`, porque las llaman todas las funciones `PF_*` y `RODA_*`. El archivo de salida de `metricas_globales` ahora termina en `_v5`.

## 17. Importador de RODA adaptado a la estructura nueva — `import_RODA_xlsx_v1.m` (código `RD`)

`import_RODA_xlsx` (sin versión) escribía con sus propias rutas viejas (`ALL_RAW_DATA`, `RAW_DATA_DATASETS`, `Metadatos_Datasets`). Ahora `import_RODA_xlsx_v1` sigue el mismo patrón que los demás importadores: nombres de carpeta de `standard_schema`, nombre del dataset de `dataset_name_v1` y escritura con `write_standard_dataset` (revisa todo en memoria, escribe, relee y compara, y genera metadatos e índices). La lectura de los CSV de EthoVision, la calibración de cámara y la regla del ratón (`set*1000 + id original`) no cambiaron.

**Qué lee y dónde escribe**

| | Ruta |
|---|---|
| Entrada | `DATA/ORIGINAL_RAW_DATA/RODA/` (debe contener `original_data_1` con `set1`, `set2`, `set3` y `calibration_data.mat`) |
| Trayectorias | `DATA/DATASET_ADAPTED_RAW_DATA/DATA_RODA/OTHER/RD-RA-<raton>/RD-RA-<raton>-<dia>/<id>.mat` y copia en `DATA/ALL_ADAPTED_RAW_DATA/OTHER/` |
| Metadatos | `DATA/METADATA_DATASETS/Metadatos_RODA/`: `metadatos_RODA.csv`, `resumen_RODA.csv`, `LEEME_RODA.txt` (formato estándar) |
| Índices | `INDICE_RODA.txt` e `INDICE_MASTER.txt` los escribe `write_indices`; la fila de RODA ya trae las claves de encabezado |

**Qué cambia respecto a la versión anterior**

- **Tablas de metadatos:** las antiguas `Metadatos_RODA_trayectorias.csv`, `_ratones.csv` y `_errores.csv` ya no existen. Con el formato estándar, la columna de origen de `metricas_globales_v5` también funciona con RODA. Los datos propios de RODA (set, animal original, grupo, condición control/estrés, calibrada, muestras perdidas, duración) pasan a dos tablas extra en la misma carpeta: `extra_RODA_trayectorias.csv` y `extra_RODA_ratones.csv`.
- **Errores:** antes, un archivo con problemas se saltaba y el resto se escribía. Ahora, si algún archivo falla, el importador se detiene **sin escribir nada** y lista los archivos con problema.
- **Opciones:** `'RaizProyecto'` pasa a `'DataDir'` (carpeta `DATA`). Se quitaron `'Codigo'` y `'Nombre'` (el código `RD` está en el importador y el nombre sale de `dataset_name_v1`). Siguen `'Entrada'`, `'Sets'`, `'SoloArticulo'`, `'Calibrar'`, `'Cepa'`, `'RatonModo'`, `'Arena'` y `'Mostrar'`.
- **Búsqueda de la entrada:** solo dentro de `DATA/ORIGINAL_RAW_DATA/RODA/` (antes buscaba `original_data_1` en todo el proyecto).
- **Resultado `R`:** ahora es un struct sencillo (`N`, `n_wt`, `n_other`, `Calibrada`, `Carpetas`); ya no devuelve tablas.
- **Sin toolboxes de tablas:** ya no usa `table`/`readtable`/`writetable` (la tabla de grupos se lee con funciones básicas).
- **Notas del LEEME:** se generan desde los datos (animales y ensayos por set, grupos, muestras sin posición, fuera de la alberca, intervalo entre muestras, si la tabla de grupos se leyó del archivo o de la copia incluida).

**Qué conviene saber**

- Con `'Calibrar', true` (por defecto) x e y cambian más allá de la escala (corrección de cámara, como hace RODA al cargar). Está declarado en el LEEME. Con `false` se guardan tal como vienen.
- La calibración usa `scatteredInterpolant` (MATLAB); GNU Octave no la tiene, así que en Octave solo corre con `'Calibrar', false`.
- Alberca (200 cm) y plataforma (12 cm) coinciden con la tabla del usuario; los valores del centro (100,100) y de la plataforma (50,110) vienen del importador anterior, que los atribuye a `new_properties.mat` del repositorio (no verificados contra ese archivo).
- Cifras esperadas: 924 trayectorias (77 ratas), 684 con `'SoloArticulo', true`; el importador avisa si no coinciden.
- Para regenerar, borra los restos de las carpetas viejas (`ALL_RAW_DATA`, `RAW_DATA_DATASETS`, `Metadatos_Datasets`) y los archivos `RD-*.mat` de la versión anterior si quedaron en `ALL_ADAPTED_RAW_DATA`.
- Estado de verificación: revisión estática; no se ha ejecutado en MATLAB ni en Octave.

## 18. Alberca y plataforma: tabla de datasets reconciliada (27 nov 2026)

La tabla corregida del usuario (acorde a los datos reales) se contrastó con los importadores y los perfiles de arena. **Todo coincide; no cambió ningún valor numérico.**

| Dataset | Alberca / plataforma (tabla) | Importador | Perfil de arena | Trayectorias (tabla) |
|---|---|---|---|---|
| Pathfinder (PF) | 100 cm / 9 cm | 100 / 9 | `PF_` 100 / 9 | 1890 (35 ratones × 54) |
| Rtrack (RT) | 300 cm / 11 cm | 300 / 11 | `RT_` 300 / 11 | 150 por cepa (5 ratones × 30); 300 con B6 y D2 |
| CyclinD2 (CD) | 200 cm / 10 cm | 200 / 10 | `GEN_` (la del `.mat`) | 180 WT (10 ratones × 18) |
| ValueComplexity (VC) | 120 cm / 10 cm | 120 / 10 | `GEN_` (la del `.mat`) | 384 (24 ratones × 16) |
| RODA (RD) | 200 cm / 12 cm | 200 / 12 | `RD_` 200 / 12 | 924 (77 ratas × 12) |
| Overall VisualMWM | 200 cm / 20 cm | no importado todavía | — | 64 (16 ratones × 4) |

Lo único que cambió es **cómo se declara el origen** del diámetro de plataforma de CD y VC: antes las notas del LEEME decían "ESTIMADO"; ahora dicen "según el usuario (tabla de datasets del 27 nov 2026)". La **posición** de la plataforma en CD y en VC y el **centro y las tres posiciones** de PF siguen siendo estimaciones a partir de los datos y se siguen marcando así.

Archivos nuevos: `import_cyclinD2_mwm_xlsx_v1.m` y `import_value_complexity_xlsx_v1.m` (solo cambian comentarios, notas y el nombre; la lógica es la misma).

Pendiente menor: el comentario de `PF_estandarizar_arena` dice que "el artículo usa 110"; la tabla del usuario ya dice 100 cm. Es solo un comentario (no se tocó para no cambiar de versión un archivo que llaman decenas de funciones).

## 19. RODA con el día 4 de set3 — `import_RODA_xlsx_v2.m`

La carpeta nueva **`raw data RODA`** (se pone dentro de `DATA/ORIGINAL_RAW_DATA/RODA/`) trae lo mismo que `original_data_1` (set1 con 240 CSV, set2 con 204, set3 con 480) más, **solo en set3**, tres subcarpetas:

| Subcarpeta | Qué es | Qué hace el importador |
|---|---|---|
| `set3/day4_probe` | 40 archivos, uno por animal; sin línea `trial` | Se importan: día 4, ensayo 1, `probe = true` |
| `set3/day4_reversal` | 120 archivos, 3 por animal (`trial` 1 a 3); la plataforma está en otro lugar | Se importan: día 4, ensayos 2 a 4 |
| `set3/problem` | 12 archivos del animal 83 (días 1 a 3) | **No se importan**: repiten ensayos que ya están en set3. Se comparan y se informa |

Total: **1084 trayectorias** (924 de los días 1 a 3 + 40 probe + 120 reversal). Con `'IncluirDia4', false` salen 924; con `'SoloArticulo', true`, 684 (grupos 1 y 2, días 1 a 3).

**Cambios respecto a `import_RODA_xlsx_v1`**

- **Dónde busca:** dentro de `RODA/` encuentra la carpeta con `set1/set2/set3`. Si hay varias (por ejemplo `original_data_1` y `raw data RODA`), usa `raw data RODA` y avisa de las demás.
- **Calibración:** `calibration_data.mat` se busca en la carpeta de los sets, en `RODA/` y en `RODA/original_data_1/`. La carpeta nueva no lo trae: hay que dejarlo en `RODA/`.
- **Número de ensayo (cambia IDs de set3):** el ensayo es la posición dentro del día (1 a 4). En set3 la cabecera numeraba de corrido (día 2 = 5 a 8, día 3 = 9 a 12), así que antes salían IDs como `RD-RA-3050-02-05`; ahora `RD-RA-3050-02-01`. Afecta 320 trayectorias; el número original queda en `extra_RODA_trayectorias.csv` (`trial_cabecera`). Hay que borrar lo generado antes (ver abajo).
- **Día 4:** probe = ensayo 1; reversal = ensayos 2 a 4 (la cabecera dice 1 a 3). El importador comprueba con la fecha de la cabecera que el probe fue antes que los 3 reversal (40 de 40 animales en los datos).
- **Plataforma del reversal (ESTIMADA):** no viene en los archivos. Se estima con la mediana de las posiciones finales de los ensayos que terminan antes de 90 s, y el importador **se detiene sin escribir nada** si no hay al menos 20 ensayos o si menos del 80 % de las posiciones finales queda a menos de 10 cm de ese punto. Como control hace la misma estimación con los ensayos de adquisición (donde la plataforma configurada sí se conoce) y deja la diferencia en el LEEME. El probe usa la plataforma de adquisición.
- **Tablas extra:** `extra_RODA_trayectorias.csv` suma `tipo_ensayo` (adquisicion | probe | reversal) y `trial_cabecera`.

**Qué conviene saber**

- La cifra de RODA de la tabla de datasets (924) ya no es el total del importador: ahora son 1084 con el día 4.
- Con los datos crudos (sin calibrar) se ve que los ensayos de adquisición de set3 terminan cerca de (57, 101), no de (50, 110), que es la plataforma configurada. La calibración de cámara puede explicarlo; el importador lo comprueba con los datos calibrados y lo informa en el LEEME. Si la diferencia sigue siendo grande, hay que revisar la plataforma configurada.
- Las fases de RODA (adquisición, probe, reversal) quedaron resueltas en la sección 20 (`fase_experimento_v2`).
- Para regenerar: borra `DATA_RODA` en `DATASET_ADAPTED_RAW_DATA`, los `RD-*.mat` de `ALL_ADAPTED_RAW_DATA/OTHER` y `Metadatos_RODA` antes de correr.
- Estado de verificación: revisión estática y una simulación en Python de la lectura de los 1084 archivos (IDs únicos, ensayos 1 a 4 por día, orden por fecha); no se ha ejecutado en MATLAB.

## 20. Fase del experimento en RODA y Tabulador v3

**`common/fase_experimento_v2.m`** agrega el caso `RD` (RODA) y conserva PF, RT y el resto igual que `v1`:

| Dataset | Día | Fase |
|---|---|---|
| RD | 1 a 3 | `Adquisicion` |
| RD | 4 | `Reversal` |
| RD | cualquiera, ensayo con `probe = true` | `Probe` (el probe de RODA es el ensayo 1 del día 4) |

Sale de los nombres de las carpetas originales (`day4_probe`, `day4_reversal`); ningún archivo lo declara de otra forma.

**`Tabulador_Metricas_Trayectorias_v3`** agrega la columna **`Fase`** justo después de `Probe` (también en la tabla de tramos). Nada se excluye: la columna sirve para filtrar al analizar. Además comprueba al inicio que existan `RD_estandarizar_arena`, `GEN_estandarizar_arena` y `fase_experimento_v2` (antes solo `PF_` y `RT_`), y se corrigió la primera línea de documentación que decía `_V1`. Las tablas generadas con `v2` no traen `Fase`; el Agrupador y la Cascada las leen igual, pero conviene regenerarlas.

**`Agrupador_Trayectorias_v3` y `Cascada_Pathfinder_v3`** cambian solo para mencionar al Tabulador `v3` y para incluir `Fase` en sus tablas de salida (en el Agrupador, la composición de cada subgrupo ahora también se reporta por fase). Para agrupar una sola fase: `Agrupador_Trayectorias_v3(Tabla, 'Filtro', @(T) T.Fase == "Adquisicion")`. El comportamiento por defecto no cambió: agrupan todo lo que haya en la tabla.

**Las cuatro funciones `v6`** (`analisis_trayectoria`, `graficar_segmentos_tiempo`, `graficar_segmentos_distancia`, `metricas_globales`) solo cambian de nombre y llaman a `fase_experimento_v2`. El archivo de `metricas_globales` ahora termina en `_v6`.

**Otros:** `Prueba_Sintetica_Tabulador_Agrupador_v2` (llama a los `v3`; se corrigió el nombre viejo de la carpeta de métricas), `LEEME_instalacion_v1.txt` (nombres nuevos) e `import_RODA_xlsx_v3` (idéntico a `v2`; solo cambia el mensaje final, que ahora apunta al Tabulador `v3`).

**Verificación:** el Tabulador `v2` se corrió en tu MATLAB con `CD-B6-985-01-01` (perfil GEN, escala 1, radio 100 cm) y `RD-RA-1087-01-01` (perfil RD, escala 1, radio 100 cm): 1 fila OK cada una y sin problemas. Los archivos `v3`/`v6` y `fase_experimento_v2` se revisaron de forma estática (bloques cerrados, nombre de función = nombre de archivo, llamadas entre archivos); no se han ejecutado.

**Pendiente:** ver cómo se agrupan probe y reversal junto con adquisición cuando haya tablas de RODA completas; con la columna `Fase` se puede decidir sin volver a tocar el código.

## 21. analisis_trayectoria_v8: seis figuras separadas

`analisis_trayectoria_v8` sustituye a `v6`. Los calculos y la tabla de metricas son identicos; lo unico que cambia es que las 6 graficas salen en **6 ventanas independientes** (trayectorias en la alberca, distancia a la plataforma, velocidad, avance distancia vs tiempo, posicion radial, eficiencia), cada una con su propia leyenda a la derecha. Asi se pueden ver, ampliar y exportar por separado, y las trayectorias que se encima se distinguen mejor. En la figura de eficiencia las barras llevan el ID del ensayo en el eje x (ya no el numero de la leyenda). Estado: revision estatica; no ejecutado en MATLAB.

## 22. Comparación con los resultados originales de Pathfinder — `Comparar_Pathfinder_Original_v1.m`

**Qué son los archivos.** El zip "Resultados originales de Pathfinder" trae 15 `.csv` (más un `Icon_` vacío de macOS) con lo que el software original produjo sobre su propio dataset: 1888 ensayos, 35 animales. Van en `DATA/ORIGINAL_RAW_DATA/Pathfinder/ORIGINAL_OUTPUT_DATA/` (**subcarpeta**: `import_pathfinder_csv` lee todos los `.csv` sueltos de `Pathfinder/` como trayectorias, así que estos no deben quedar junto a los 16 originales). El nombre de la subcarpeta y de los archivos está solo en el bloque CONFIGURACIÓN de la función; `standard_schema.m` no se tocó.

| Archivo | Contenido | Uso en la v1 |
|---|---|---|
| `COMPILED OUTPUT METADATA A ANALIZAR.csv` | maestro: métricas, estrategia de Pathfinder, puntaje y 2 clasificaciones manuales | sí |
| `Platform NW raw`, `Platform SE raw`, `Visible platform day raw` | los mismos ensayos con las métricas calculadas contra cada plataforma | no (el maestro ya los combina: días 1–10 NW, 11–14 SE, 15 visible; verificado por IPE día a día) |
| `Classifier 1`, `Classifier 2` (21–30 y 31–37) | clasificaciones manuales; idénticas al 100 % a las columnas Brittany y Matthew del maestro | no |
| `Acq probe 10/20/30s NW`, `rev probe 10/20/30s SE` | probes de los días 9 y 14 truncados a 10, 20 y 30 s, **sin encabezado** (35 filas cada uno) | sí, aparte |
| `truncated acq with heading for indirect` | ensayos de adquisición truncados | no |

**Hechos sobre los datos (verificados al leer el zip con Python; no con MATLAB).**
- La columna `Animal` viene dañada por Excel (`21-Jan`, `Jan-37`, o un número serial de fecha); la fecha y la hora, como seriales. Solo `Trial Code` (`21-1 1 2` = caja 21, animal 1, día 1, ensayo 2) es confiable. El asterisco (149 ensayos) se quita. Ratón = caja × 10 + animal (21-1 → 211), igual que el importador.
- Los ensayos con asterisco aparecen **al final** del día en el maestro, así que el número de ensayo del original no es la posición en el archivo.
- Las estrategias del original son las 8 de Pathfinder más `Not Recognized`; las manuales usan `Direct Swim` y `Spatial Indirect`/`Indirect Search`. La función las normaliza a 9 nombres y se detiene si aparece uno desconocido.
- **Etiquetas manuales (Brittany, Matthew):** vienen en el dataset original. En este proyecto se usan **solo como comparación externa**; no se usan para entrenar, ajustar umbrales ni elegir nada.
- El original exporta solo estas métricas: IPE, velocidad, distancia total, distancia media a la meta, error de rumbo, % recorrido, latencia, corredor angular, puntaje, error de rumbo inicial y entropía. **No** exporta distancia al centroide, % en anillo, cuadrantes, distancia al centro ni zonas de thigmotaxis, que la Cascada necesita; eso no prueba que el software no las use. Por eso la Cascada no puede correrse completa con métricas originales; se hace una prueba de **sensibilidad** que reemplaza las métricas comparables.

**Qué hace la función** (tres niveles, más los probes aparte):
1. **Cobertura:** ensayos de cada lado, los que faltan, ensayos con número distinto, parejas sospechosas y el desfase mediano de distancia.
2. **Métricas** (IPE, error de rumbo, distancia media a la meta, distancia recorrida, corredor angular, cobertura de alberca, duración y velocidad derivada): N, Pearson, Spearman, diferencia mediana (absoluta y relativa), percentil 95, % dentro del 10 %, pendiente e intercepto; también por fase.
3. **Estrategias:** matriz de confusión Pathfinder original vs Cascada (perfiles `codigo` y `articulo`), tabla por estrategia, acuerdo y kappa entre PF original, ambas cascadas y los dos evaluadores manuales, y sensibilidad (reemplazar una métrica por la original, o las seis a la vez).
- **Probes truncados:** se recalculan **nuestras** métricas sobre los primeros 10, 20 y 30 s (`t - t(1) <= ventana`) de cada probe (días 9 y 14), se corre la Cascada y se compara con el original. No se mezclan con los niveles 1 a 3.

**Emparejamiento.** No se confía en el número de ensayo: dentro de cada (ratón, día) se prueban todos los emparejamientos y se elige el que mejor coincide en latencia y distancia (descontando el desfase mediano). Si el emparejamiento por número ya es el mejor, no cambia nada. Con datos simulados (ensayos barajados, 43 cm de desfase y ruido) se recuperaron las 1888 parejas.

**Uso:** `R = Comparar_Pathfinder_Original_v1;` (usa la tabla más reciente de la carpeta Pathfinder). Guarda `.mat`, `.xlsx` y figuras PNG separadas (una por gráfica) en `RESULTADOS/Análisis_Métricas_PF/Pathfinder/Comparacion_Original_<fecha>/`.

**Estado de verificación:** la lectura de los CSV (encabezados, 27 campos, `Trial Code`, columnas de los probes) y la lógica de emparejamiento se comprobaron con Python sobre los archivos reales; el código MATLAB se revisó de forma estática (bloques cerrados); **no se ha ejecutado en MATLAB**.

### Resultados de la primera comparación (28 nov 2026, tabla `Tabla_Metricas_Pathfinder_20261128_002524`)
Lo que se observó (corrida del usuario; las interpretaciones son hipótesis, no están probadas):
- Cobertura: 1888 emparejados; "solo en tu tabla": PF-B6-261-10-04 y PF-B6-311-08-04 (los dos ensayos de 1 muestra NaN; el original tampoco los trae). 28 ensayos tienen número distinto al del original (grupos de 4 con desplazamiento cíclico, p. ej. 25-1 día 3, 26-1/26-2/26-3 día 1); 5 parejas quedan con latencia distinta, 4 de ellas son casi empates (diferencias de 0.02-0.03 s).
- Duración r = 1.000: confirma el emparejamiento.
- Distancia recorrida: el original es 31-123 cm MAYOR (mediana 78) y no es constante (tres grupos: ~20-50, ~50-70 y ~90-120 cm); velocidad original hasta 189 cm/s en 163 ensayos de < 3 s. Según el usuario, es un error del software original (suma el tramo desde (0,0) hasta el primer punto): **se descarta; nuestras métricas NO lo incluyen** (sección 23).
- Cobertura de alberca: el original solo toma múltiplos de 1/144 (12 x 12 celdas; el 100 % de los 1888 valores); nuestro `PF_pct_alberca_recorrida` usa 11 x 11.
- Rangos de las métricas originales por estrategia (el original no coincide con el perfil `articulo`): Direct IPE <= 124.7 y error de rumbo <= 39.9; Directed corredor >= 0.70; Indirect IPE <= 295.9; Scanning cobertura >= 20.1 SIN tope superior (hasta 84); Focal distancia entre 102 y 289 (con el desfase incluido). Es lo que describe `'ScanningV116', true` con los umbrales del perfil `codigo`.
- Acuerdo de estrategias con Pathfinder original: Cascada `codigo` 59.5 % (kappa 0.52), `articulo` 63.0 % (0.56); Brittany 49.0 %, Matthew 55.9 %; Brittany-Matthew 64.6 %. (En la v1 de este README se citó 36 % y 44 %: salían de las columnas de acuerdo del propio archivo, que comparan nombres sin normalizar, p. ej. "Direct Path" contra "Direct Swim".)

## 23. `import_pathfinder_csv_v2` — qué cambia y por qué

**Cambio único:** el número de ensayo dentro del día se asigna por la **hora del encabezado** de cada ensayo (orden cronológico), no por su posición en el CSV. El día (cambio de fecha), el ratón, la plataforma estimada y la escritura son idénticos a la versión anterior (`import_pathfinder_csv.m`, que cuenta como v1; sigue en la carpeta como respaldo, no se usa).

**Por qué:** al comparar con los resultados originales de Pathfinder (sección 22) salieron 28 ensayos (1.5 %) con número distinto al original: la posición en el CSV no siempre es la cronológica (p. ej. 25-1 día 3, 26-1/26-2/26-3 día 1). En el dataset original, en los 525 grupos (animal, día), el número de ensayo coincide siempre con el orden de la hora, sin empates; con ese criterio el 100 % de los grupos de 4 ensayos reproduce la numeración original (comprobado con Python sobre el archivo maestro del original, no con MATLAB).

**Qué cambia en la salida**
- Los IDs de esos ~28 ensayos cambian de número (`PF-B6-251-03-01` ↔ `-04`, etc.): hay que **regenerar todo lo derivado de Pathfinder** (`import_pathfinder_csv_v2` → Tabulador → Cascada/Agrupador/Comparar).
- La consola imprime cuántos ensayos cambiaron de número y cuántos empates de hora hubo; ambos datos quedan en las notas del LEEME y el INDICE de Pathfinder.
- `registro_en_original` agrega la posición del ensayo en el CSV (`posicion N del dia en el CSV`).
- Si la hora de algún encabezado no se reconoce (acepta `1:01 AM`, `13:05` o fracción de día), el importador se detiene con el archivo y el animal; no adivina.

**Decisión sobre la distancia:** el original suma el tramo (0,0) → primer punto (según el usuario, un error de Pathfinder). No se reproduce ni se agrega ningún desfase; la opción `SesgoDistanciaCm` de la Cascada se queda en 0 por defecto.

**Estado:** revisión estática y comprobación de la lógica de horas con Python; no se ha ejecutado en MATLAB. Los otros importadores no cambian.

## 24. `Comparar_Pathfinder_Original_v2` — figuras a color y figura de pares

**Qué cambia (solo figuras y salida; los cálculos son idénticos a la v1):**
- Matrices de confusión y mapa de acuerdo **a color** (antes blanco y negro). El color es el **% de cada fila** y el número escrito es la cantidad de ensayos; la diagonal va enmarcada.
- Figura nueva `*_confusion_pares.png` (200 dpi): **7 matrices en una sola figura** (más un recuadro con la guía de lectura): PF original vs nuestro PF; PF original vs artículo; nuestro PF vs artículo; PF original vs Matthew; PF original vs Brittany; nuestro PF vs Matthew; nuestro PF vs Brittany. Cada una indica N, acuerdo (%) y kappa.
- `R.Pares` y, en el Excel, las hojas `Pares_resumen` y `Par1`…`Par7`.
- Los pares, sus nombres y los colores se editan solo en el bloque CONFIGURACIÓN (`cfg.pares`, `cfg.etiquetas`, `cfg.colores`).

**Interpretación usada (declarada):** "nuestro PF" = Cascada con perfil `codigo`; "resultados del artículo" = Cascada con perfil `articulo` (umbrales del artículo sobre nuestras métricas), **no** las estrategias publicadas ensayo por ensayo. Experto 1 = Matthew, Experto 2 = Brittany (etiquetas manuales del dataset original, solo comparación externa).

**Uso:** `R = Comparar_Pathfinder_Original_v2;` (mismas opciones que la v1). Si se usa la opción `Perfiles` con otros nombres, los pares que dependan de un perfil ausente se omiten con aviso.

**Estado:** revisión estática (paréntesis y bloques); **no se ha ejecutado en MATLAB**. Requiere MATLAB R2021a o posterior (`tiledlayout`, `exportgraphics`).

## 25. `Prueba_metricas_PF_v1` — ver cada métrica de PF sobre la trayectoria

**Para qué:** comprobar *a ojo* que cada métrica se calcula como debe, sin dar por buenos ni nuestro código ni el original. Con un ID (o uno al azar) genera **una figura por métrica** (12) que reproduce el cálculo sobre la trayectoria, con el valor en el título.

**Uso:** `Prueba_metricas_PF_v1` (ensayo aleatorio de Pathfinder; imprime el ID) · `Prueba_metricas_PF_v1('PF-B6-311-01-01')` (el ID va entre comillas) · opciones: `'Metricas'` (subconjunto), `'Guardar'` (PNG), `'Tabla'` (tabla del Tabulador para mostrar su valor al lado), `'Perfil'`, `'RaizProyecto'`.

| Métrica | Qué se dibuja |
|---|---|
| Distancia recorrida | camino coloreado por distancia acumulada, hitos cada N cm; el tramo (0,0)→inicio se marca en rojo y **no se suma** |
| IPE | nado ideal recto + distancias reales a la plataforma; a la derecha, distancia a la plataforma vs tiempo (IPE = área naranja − área azul) |
| Error de rumbo | flechas (último paso vs dirección a la plataforma) en muestras de ejemplo, color por ángulo, serie de ángulos y promedio; marca las muestras que "arrastran" el valor anterior |
| Dist. media a la plataforma / al centro / al centroide | distancia de cada muestra al punto, anillo punteado con radio = promedio, serie en el tiempo |
| Corredor angular | región sombreada = la regla exacta de PF (atand desde el inicio, incluidas sus rarezas), muestras dentro/fuera/sin evaluar |
| Anillo, zona de pared chica y completa | la corona correspondiente y las muestras dentro/fuera |
| Cuadrantes visitados | los 4 cuadrantes (verde = visitado, rojo = no) y muestras por cuadrante |
| Cobertura | rejilla 11 × 11 con las celdas únicas visitadas |

**Cómo se comprueba:** cada figura recalcula la métrica por su cuenta (copiando el procedimiento de la función `PF_*`, con sus detalles heredados) y después se compara con el valor que devuelve `PF_*` (y con el de la tabla del Tabulador, si se encuentra). Si difieren, avisa por consola (`Prueba_metricas_PF_v1:difiere`). Esto verifica **nuestro** código; no puede ver el interior del PF original.

**Estado:** revisión estática (paréntesis, bloques y llamadas a funciones locales); **no se ha ejecutado en MATLAB**. Requiere MATLAB R2021a o posterior.

## 26. Archivo concatenado por dataset — `write_concat_dataset_v1` y los 5 importadores nuevos

**Qué hace:** además de lo que ya hacían, cada importador crea `DATA/All_RAW_BY_DATASET/<dataset>/<CÓDIGO>_ALL_TRAJECTORIES.mat` (p. ej. `Pathfinder/PF_ALL_TRAJECTORIES.mat`) y un `LEEME_<CÓDIGO>_ALL_TRAJECTORIES.txt` con la descripción. Los `.mat` por trayectoria no cambian y siguen siendo la fuente de verdad.

**Importadores (versión nueva de cada uno; las anteriores quedan de respaldo):** `import_pathfinder_csv_v2 → v3`, `import_RODA_xlsx_v3 → v4`, `import_cyclinD2_mwm_xlsx_v1 → v2`, `import_value_complexity_xlsx_v1 → v2`, `import_rtrack_json → import_rtrack_json_v1`. El único cambio de código es una llamada a `common/write_concat_dataset_v1` justo después de `write_standard_dataset` (más una línea en el resumen; RODA además añade `concatenado` a su salida `R.Carpetas`). La lógica vive en un solo lugar (`common`), no repetida en cada importador.

**Contenido del `.mat`** (la trayectoria k ocupa las columnas 3k−2, 3k−1, 3k):
- `data`: matriz numérica; columnas = x, y, t de cada trayectoria; las filas posteriores al final de cada una son NaN (relleno; el largo real está en `n_muestras`).
- `header`: celdas de 2 × 3N. Fila 1: id (p. ej. `PF-B6-311-01-01`) | probe | arena `[cx cy r goal_x goal_y goal_r]`. Fila 2: n.º de muestras | `[ratón día ensayo]` | registro en el original.
- La misma información en vectores (`ids`, `group`, `strain`, `probe`, `mouse`, `day`, `trial`, `n_muestras`, `arena`, `origin_record`) e `info` (dataset, importador, fecha, formato).
- Orden: grupo (WT primero), cepa, ratón, día, ensayo (igual que `write_standard_dataset`).
- Ejemplo: `S = load('PF_ALL_TRAJECTORIES.mat'); k = 5; c = 3*(k-1)+(1:3); XYT = S.data(1:S.n_muestras(k), c);`

**Decisiones (declaradas):**
- La matriz "completa" `[header; data]` no se guarda como una sola celda porque ~1900 trayectorias × ~1500 muestras × 3 columnas en celdas ocuparían gigas de memoria; se guardan separadas con el mismo esquema de columnas. Dos filas de encabezado (6 casillas por trayectoria) no alcanzan para id, probe y los 6 valores de arena, por eso la arena va como vector en una sola casilla.
- "Nombre del archivo original" se interpretó como el ID estándar (primera casilla) y, aparte, el registro en el dato original (`origin_record`). Si querías otra cosa en el encabezado, se cambia en un solo lugar (`write_concat_dataset_v1`).
- El nombre de la carpeta `All_RAW_BY_DATASET` y el del archivo están en el bloque CONFIGURACIÓN de `write_concat_dataset_v1`, **no** en `standard_schema.m` (para no tocar ni versionar el esquema que usan todas las funciones). Si prefieres que viva en `standard_schema`, hay que subirlo de versión y actualizar a todos sus llamadores.

**Verificación:** el archivo se escribe con nombre temporal, se vuelve a leer y se compara con las trayectorias en memoria (cada x, y, t, el relleno NaN, el id, el probe y la arena). Solo si coincide se renombra al nombre final; si falla, se borra el temporal, se avisa (`write_concat_dataset_v1:verify`) y no se toca el archivo de la corrida anterior. Si el archivo ya existía, se reemplaza.

**Corrección en `import_pathfinder_csv_v3` (solo texto):** la v2 decía que el motivo del orden por hora eran 28 ensayos con orden distinto en el CSV. La corrida real reordenó 0 de 1890, así que ese motivo era erróneo; el orden por hora se conserva por robustez y los 28 desajustes con el dataset original siguen sin explicar. Se corrigieron el comentario de cabecera y la nota que se escribe en los metadatos. (La sección 23 de este README conserva el texto anterior como histórico.)

**Estado:** revisión estática (paréntesis y bloques; los importadores quedan con el mismo balance que antes del cambio); **no se ha ejecutado en MATLAB**. Hay que volver a correr cada importador para generar los archivos nuevos.
