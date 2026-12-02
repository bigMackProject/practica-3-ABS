"""
EJERCICIO 2 - Nagel-Schreckenberg: Diagrama Fundamental del Tráfico
Uso:  python analisis_trafico.py  [ruta_csv]
      (por defecto lee trafico_diagrama_fundamental.csv en la misma carpeta)
Requiere: pandas, matplotlib

Métricas usadas: velocidad_estable y flujo_estable = promedio de los ticks
101 a 300 (se descartan los primeros 100 ticks de calentamiento).
"""
import csv
import sys
from pathlib import Path

import matplotlib.pyplot as plt
import pandas as pd

CARPETA = Path(__file__).resolve().parent
CSV = Path(sys.argv[1]) if len(sys.argv) > 1 else CARPETA / "trafico_diagrama_fundamental.csv"


# --- 1. Lectura (acepta formato Table o Spreadsheet de BehaviorSpace) -------
def leer_behaviorspace(ruta):
    with open(ruta, encoding="utf-8-sig") as f:
        filas = list(csv.reader(f))

    # Formato Table: una fila de encabezado con "[run number]" y "[step]"
    for i, fila in enumerate(filas):
        if fila and fila[0] == "[run number]" and "[step]" in fila:
            return pd.read_csv(ruta, skiprows=i)

    # Formato Spreadsheet: una columna por corrida -> se transpone
    try:
        i_run = next(i for i, f in enumerate(filas) if f and f[0] == "[run number]")
        i_tot = next(i for i, f in enumerate(filas) if f and f[0] == "[total steps]")
        i_fin = next(i for i, f in enumerate(filas) if f and f[0] == "[final value]")
    except StopIteration:
        sys.exit("No se reconoce el formato del CSV. Exporta en BehaviorSpace como *Table*.")
    nombres = filas[i_fin]
    valores = next(f for f in filas[i_fin + 1:] if any(f))
    parametros = filas[i_run:i_tot]           # [run number] + una fila por variable
    registros = []
    for c in range(1, len(nombres)):
        if nombres[c] != "[step]":
            continue
        fin = next((k for k in range(c + 1, len(nombres)) if nombres[k] == "[step]"), len(nombres))
        reg = {p[0]: p[c] for p in parametros}
        reg.update(dict(zip(nombres[c:fin], valores[c:fin])))
        registros.append(reg)
    datos = pd.DataFrame(registros)
    for col in datos.columns:
        convertida = pd.to_numeric(datos[col], errors="coerce")
        if convertida.notna().all():
            datos[col] = convertida
    return datos


df = leer_behaviorspace(CSV)
df.columns = [c.strip() for c in df.columns]
print("Columnas leídas:", list(df.columns))
final = df.sort_values("[step]").groupby("[run number]").tail(1).copy()
final["densidad"] = final["num_coches"] / 100

# --- 2. Procesamiento: media y DE por p_frenado y densidad -------------------
resumen = final.groupby(["p_frenado", "densidad"]).agg(
    velocidad_media=("velocidad_estable", "mean"),
    velocidad_std=("velocidad_estable", "std"),
    flujo_media=("flujo_estable", "mean"),
    flujo_std=("flujo_estable", "std"),
    replicas=("flujo_estable", "size"),
).reset_index()

print("\nResumen por p_frenado y densidad (30 réplicas c/u):\n")
print(resumen.round(3).to_string(index=False))
resumen.to_csv(CARPETA / "resumen_trafico.csv", index=False)

print("\nFlujo máximo por escenario:")
for p, g in resumen.groupby("p_frenado"):
    fila = g.loc[g["flujo_media"].idxmax()]
    print(f"  p_frenado = {p}: flujo máx = {fila['flujo_media']:.3f} "
          f"en densidad = {fila['densidad']:.1f}  (DE máx del flujo en el escenario = "
          f"{g['flujo_std'].max():.3f})")

ESTILO = {0.0: ("o-", "tab:blue", "p_frenado = 0.0 (ideales)"),
          0.3: ("s-", "tab:red", "p_frenado = 0.3 (reales)")}

# --- 3. Gráfica 1: densidad vs velocidad promedio (con barras de error) ------
fig, ax = plt.subplots(figsize=(7, 5))
for p, g in resumen.groupby("p_frenado"):
    fmt, color, etiqueta = ESTILO.get(round(p, 2), ("^-", None, f"p_frenado = {p}"))
    ax.errorbar(g["densidad"], g["velocidad_media"], yerr=g["velocidad_std"],
                fmt=fmt, color=color, capsize=4, label=etiqueta)
ax.set_xlabel("densidad (coches / celda)")
ax.set_ylabel("velocidad promedio (celdas / tick)")
ax.set_title("Diagrama fundamental: densidad vs. velocidad")
ax.set_xlim(0, 1)
ax.set_ylim(0, 5.3)
ax.grid(alpha=0.3)
ax.legend()
fig.tight_layout()
fig.savefig(CARPETA / "grafica1_densidad_vs_velocidad.png", dpi=150)

# --- 4. Gráfica 2: densidad vs flujo vehicular -------------------------------
fig, ax = plt.subplots(figsize=(7, 5))
for p, g in resumen.groupby("p_frenado"):
    fmt, color, etiqueta = ESTILO.get(round(p, 2), ("^-", None, f"p_frenado = {p}"))
    ax.errorbar(g["densidad"], g["flujo_media"], yerr=g["flujo_std"],
                fmt=fmt, color=color, capsize=4, label=etiqueta)
ax.set_xlabel("densidad (coches / celda)")
ax.set_ylabel("flujo vehicular promedio (coches / tick)")
ax.set_title("Diagrama fundamental: densidad vs. flujo")
ax.set_xlim(0, 1)
ax.set_ylim(0, None)
ax.grid(alpha=0.3)
ax.legend()
fig.tight_layout()
fig.savefig(CARPETA / "grafica2_densidad_vs_flujo.png", dpi=150)

plt.show()

# ===========================================================================
# RESPUESTAS
# (Valores esperados; ajústalos con lo que imprime "Resumen" y "Flujo máximo"
#  con TUS datos)
# ===========================================================================
#
# 1) Capacidad crítica: ¿en qué densidad se alcanza el flujo máximo antes
#    del colapso?
#    -> Con conductores ideales (p_frenado = 0.0) el flujo máximo medido es
#       0.80 coches/tick en densidad = 0.2 (20 coches). En teoría el pico exacto
#       está en densidad crítica = 1 / (velocidad_maxima + 1) = 1/6 ≈ 0.167: por
#       debajo todos viajan a velocidad 5 (flujo = 5·densidad, rama libre) y por
#       encima ya no hay espacio para mantener esa velocidad, así que el flujo
#       cae linealmente (flujo = 1 − densidad, rama congestionada).
#       Con conductores reales (p_frenado = 0.3) el máximo se adelanta a
#       densidad = 0.1 (≈ 0.46 coches/tick). Desde densidad 0.2 aparecen atascos
#       fantasma: grupos de coches detenidos que se propagan hacia atrás sin
#       ningún obstáculo, causados solo por frenazos aleatorios que se amplifican.
#
# 2) Impacto humano: ¿cómo altera p_frenado = 0.3 la capacidad máxima y la
#    variabilidad entre réplicas?
#    -> La capacidad máxima baja de ≈ 0.80 a ≈ 0.46 coches/tick (≈ 42 % menos)
#       y el pico se desplaza a una densidad menor (0.2 → 0.1): un solo frenazo
#       innecesario obliga a frenar a los de atrás y la perturbación crece.
#       Con p_frenado = 0.0 el sistema es determinista y, tras el calentamiento,
#       todas las réplicas dan prácticamente el mismo valor (DE ≈ 0). Con
#       p_frenado = 0.3 aparece variabilidad entre réplicas (DE > 0), mayor
#       cerca de la densidad crítica (≈ 0.2), que es donde cada corrida
#       puede o no formar un atasco: es la zona más inestable de la vía.
