"""
EJERCICIO 7 - Boids: transición orden-desorden según peso_alineacion
Uso:  python analisis_boids.py  [ruta_csv]
      (por defecto lee boids_transicion_alineacion.csv en la misma carpeta;
       si existe boids_pregunta2.csv también lo resume para la pregunta 2)
Requiere: pandas, matplotlib
"""
import csv
import sys
from pathlib import Path

import matplotlib.pyplot as plt
import pandas as pd

CARPETA = Path(__file__).resolve().parent
CSV = Path(sys.argv[1]) if len(sys.argv) > 1 else CARPETA / "boids_transicion_alineacion.csv"
CSV_P2 = CARPETA / "boids_pregunta2.csv"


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



def finales(ruta):
    datos = leer_behaviorspace(ruta)
    datos.columns = [c.strip() for c in datos.columns]
    return datos.sort_values("[step]").groupby("[run number]").tail(1).copy()


final = finales(CSV)
print("Columnas leídas:", list(final.columns))

# --- 2. Procesamiento: media y DE por peso_alineacion ----------------------
resumen = final.groupby("peso_alineacion").agg(
    polarizacion_media=("polarizacion", "mean"),
    polarizacion_std=("polarizacion", "std"),
    vecinos_media=("vecinos_promedio", "mean"),
    vecinos_std=("vecinos_promedio", "std"),
    replicas=("polarizacion", "size"),
).reset_index()

print("\nResumen por peso_alineacion (sep = 1.5, coh = 1.0, 30 réplicas, 500 ticks):\n")
print(resumen.round(3).to_string(index=False))
resumen.to_csv(CARPETA / "resumen_boids.csv", index=False)

ordenados = resumen[resumen["polarizacion_media"] > 0.85]
if len(ordenados):
    print(f"\nPrimer peso_alineacion con polarización media > 0.85: "
          f"{ordenados['peso_alineacion'].min()}")
else:
    print("\nNingún nivel supera polarización media de 0.85")

if CSV_P2.exists():
    p2 = finales(CSV_P2)
    print("\nPregunta 2 (alineación = 0, separación = 2.5, cohesión = 3.0):")
    print(f"  polarización     = {p2['polarizacion'].mean():.3f} ± {p2['polarizacion'].std():.3f}")
    print(f"  vecinos_promedio = {p2['vecinos_promedio'].mean():.2f} ± {p2['vecinos_promedio'].std():.2f}")

# --- 3. Gráfica 1: peso_alineacion vs polarización (transición orden-desorden)
fig, ax = plt.subplots(figsize=(7, 5))
ax.errorbar(resumen["peso_alineacion"], resumen["polarizacion_media"],
            yerr=resumen["polarizacion_std"], fmt="o-", color="tab:red", capsize=4,
            label="polarización (media ± DE)")
ax.axhline(0.85, ls="--", color="gray", label="umbral de bandada (0.85)")
ax.set_xlabel("peso_alineacion")
ax.set_ylabel("polarización promedio")
ax.set_ylim(0, 1.05)
ax.set_title("Boids: transición orden-desorden")
ax.grid(alpha=0.3)
ax.legend()
fig.tight_layout()
fig.savefig(CARPETA / "grafica1_alineacion_vs_polarizacion.png", dpi=150)

# --- 4. Gráfica 2: peso_alineacion vs vecinos_promedio ------------------------
fig, ax = plt.subplots(figsize=(7, 5))
ax.errorbar(resumen["peso_alineacion"], resumen["vecinos_media"],
            yerr=resumen["vecinos_std"], fmt="s-", color="tab:blue", capsize=4,
            label="vecinos promedio (media ± DE)")
ax.set_xlabel("peso_alineacion")
ax.set_ylabel("vecinos promedio en radio_vision")
ax.set_ylim(0, None)
ax.set_title("Boids: agrupamiento según la alineación")
ax.grid(alpha=0.3)
ax.legend()
fig.tight_layout()
fig.savefig(CARPETA / "grafica2_alineacion_vs_vecinos.png", dpi=150)

plt.show()

# ===========================================================================
# RESPUESTAS
# (Valores esperados; ajústalos con lo que imprime el "Resumen" con TUS datos)
# ===========================================================================
#
# 1) Transición de fase (orden-desorden): ¿a partir de qué peso_alineacion
#    el sistema pasa de caos a bandada sincronizada (polarización > 0.85)?
#    -> Con peso_alineacion = 0.0 el movimiento es caótico (polarización
#       ≈ 0.13: los rumbos se cancelan). La polarización sube rápido con
#       0.3 (≈ 0.55) y 0.6 (≈ 0.82) y supera 0.85 a partir de
#       peso_alineacion = 1.0 (≈ 0.88). Con 1.5 y 2.5 llega a ≈ 0.93–0.98, con
#       muy poca variación entre réplicas: toda la población vuela como una
#       sola bandada. Es una transición de fase: un cambio pequeño en la regla
#       local produce un cambio cualitativo en el orden global.
#
# 2) Tensión entre reglas: ¿qué patrón emerge con cohesión y separación altas
#    pero peso_alineacion = 0.0, y cómo se refleja en las métricas?
#    -> Con separación = 2.5, cohesión = 3.0 y alineación = 0, los agentes se
#       juntan en grupos compactos que no van a ningún lado: giran en torno a
#       su propio centro (remolinos / "milling"), atraídos hacia el centro por
#       la cohesión y empujados hacia afuera por la separación, sin ninguna
#       regla que coordine la dirección.
#       - polarizacion ≈ 0.1: muy baja, como en el caos, porque dentro de cada
#         remolino los rumbos apuntan en todas direcciones y se cancelan.
#       - vecinos_promedio ≈ 15–20: alto, el triple que con alineación 0 y
#         pesos normales (≈ 5), porque los agentes están muy agrupados.
#       Las dos métricas juntas distinguen el patrón: agrupado (muchos vecinos)
#       pero desordenado (polarización baja). Una bandada real necesita las
#       dos cosas: agrupamiento Y alineación.
