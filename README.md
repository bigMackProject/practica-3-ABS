# Trabajo Práctico – Simulación Basada en Agentes (II-2026)

**Estudiante:** _Tu Nombre_ · Universidad Católica Boliviana "San Pablo"

Implementación de 7 modelos basados en agentes en **NetLogo 7.0.4**. Los experimentos se corrieron con **BehaviorSpace** y se procesaron en **Python** (pandas y matplotlib).

---

## Contenido

| # | Ejercicio | Carpeta | Archivos principales |
|---|---|---|---|
| 1 | Segregación espacial (Schelling) | [Ejercicio1](Ejercicio1) | `schelling.nlogo`, `schelling_barrido_umbral.csv`, `analisis_schelling.py` |
| 2 | Flujo de tráfico y atascos fantasma (Nagel-Schreckenberg) | [Ejercicio2](Ejercicio2) | `trafico_nasch.nlogo`, `trafico_diagrama_fundamental.csv`, `analisis_trafico.py` |
| 3 | Propagación de incendio forestal (percolación) | [Ejercicio3](Ejercicio3) | `incendio_forestal.nlogo` |
| 4 | Forrajeo de hormigas (estigmergia) | [Ejercicio4](Ejercicio4) | `hormigas_estigmergia.nlogo`, `hormigas_barrido_evaporacion.csv`, `analisis_hormigas.py` |
| 5 | Difusión de una innovación tecnológica (ODD) | [Ejercicio5](Ejercicio5) | `difusion_innovacion.nlogo` |
| 6 | La tragedia de los comunes (ODD) | [Ejercicio6](Ejercicio6) | `tragedia_comunes.nlogo` |
| 7 | Comportamiento colectivo y flocking (Boids) | [Ejercicio7](Ejercicio7) | `boids_flocking.nlogo`, `boids_transicion_alineacion.csv`, `analisis_boids.py` |

Las respuestas a las preguntas de cada ejercicio están comentadas al final de su script `.py`. En los ejercicios 3, 5 y 6 están en el informe.

---

## Resumen de resultados

### 1. Segregación espacial (Schelling)
Cuadrícula de 50×50 con 80% de ocupación y dos grupos 50/50. Barrido de `umbral_similitud` de 10% a 80%, con 30 réplicas por nivel.
- Con un umbral del **30%**, la similitud real llega a **74.09%**: una preferencia individual leve produce mucha segregación a nivel colectivo.
- El sistema **colapsa en 80%**: ninguna réplica converge en 500 ticks.

### 2. Tráfico (Nagel-Schreckenberg)
Autopista circular de 100 celdas con `velocidad_maxima = 5`. Se compararon conductores ideales (`p_frenado = 0.0`) y reales (`p_frenado = 0.3`).
- **Conductores ideales:** el flujo máximo es **0.800 en densidad 0.2**. El valor teórico de la densidad crítica es 1/6.
- **Conductores reales:** el flujo máximo es **0.464 en densidad 0.1**. La capacidad de la vía cae un **42%** y aparecen atascos fantasma.

### 3. Incendio forestal (percolación)
Cuadrícula de 101×101 en la que el fuego se propaga a los 4 vecinos ortogonales.
- El umbral crítico está cerca del **50%** de probabilidad de propagación.
- Desde **~55–60%**, el fuego atraviesa casi todo el bosque.
- Los cortafuegos confinan el incendio a un sector.

### 4. Forrajeo de hormigas (estigmergia)
100 hormigas, una fuente cercana (A) y una lejana (B). Barrido de `tasa_evaporacion` con 30 réplicas por tasa.
- La recolección es máxima con evaporación **0.05 (729.9 unidades)**.
- Con 0.50, la recolección cae un 61%.
- La fuente cercana recibe **64–76%** de los viajes: el camino corto emerge sin que ninguna hormiga lo conozca.

### 5. Difusión de una innovación (ODD)
200 personas, con 5% de innovadores al inicio. La adopción ocurre por influencia social (vecinos en radio 3) o por publicidad.
- Emerge la **curva de adopción en forma de S**: inicio lento, despegue y saturación.

### 6. Tragedia de los comunes (ODD)
50 pescadores codiciosos y regeneración logística del recurso.
- Con una extracción baja, el sistema es sostenible.
- Con una extracción alta, el sistema aparenta estabilidad y luego **colapsa por completo**.

### 7. Flocking (Boids)
100 agentes en un mundo de 51×51 con wrapping. Barrido de `peso_alineacion` con 30 réplicas por nivel.
- La transición orden-desorden ocurre en **peso_alineacion = 1.0**, con polarización de **0.918 ± 0.018**.
- Al mismo tiempo, los vecinos promedio suben de 5.1 a ~27–30.

---

## Cómo reproducir

1. Instalar [NetLogo](https://ccl.northwestern.edu/netlogo/) (6.4 o superior) y Python 3.
2. Instalar las librerías:
   ```bash
   pip install pandas matplotlib numpy
   ```
3. Abrir el `.nlogo` de cada ejercicio. Los experimentos ya están configurados en **Tools → BehaviorSpace** y se exportan en formato *Table*.
4. Ejecutar el script de análisis desde la carpeta del ejercicio, por ejemplo:
   ```bash
   python analisis_schelling.py
   ```
   Cada script genera las gráficas (`.png`) y un archivo de resumen (`resumen_*.csv`), e imprime la tabla de medias y desviaciones estándar.

---

## Notas de implementación

- **Ejercicio 2:** la actualización es paralela. Las métricas son el promedio de los ticks 101–300, porque se descartan 100 ticks de calentamiento.
- **Ejercicios 5 y 6:** el protocolo ODD no fija el tamaño del mundo. Se usó uno de 21×21 para que la densidad de agentes permita observar el patrón esperado.
- **Ejercicio 6:** el sensado usa los 9 patches de la vecindad (`patch-here` + `neighbors`), como indica el ODD.
- **Ejercicio 7:** el centro de masa de la cohesión se calcula con distancias "envueltas", que es lo correcto en un mundo con wrapping. El switch `cohesion_con_wrap?` permite comparar con la fórmula literal del enunciado.
