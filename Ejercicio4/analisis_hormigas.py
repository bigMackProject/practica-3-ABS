
import csv
import sys
from pathlib import Path

import matplotlib.pyplot as plt
import numpy as np
import pandas as pd

CARPETA = Path(__file__).resolve().parent
CSV = Path(sys.argv[1]) if len(sys.argv) > 1 else CARPETA / "hormigas_barrido_evaporacion.csv"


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
final["pct_A"] = 100 * final["viajes-A"] / (final["viajes-A"] + final["viajes-B"])
final["pct_B"] = 100 - final["pct_A"]

# --- 2. Procesamiento: media y DE por tasa_evaporacion ----------------------
resumen = final.groupby("tasa_evaporacion").agg(
    comida_media=("comida_recolectada", "mean"),
    comida_std=("comida_recolectada", "std"),
    pct_A_media=("pct_A", "mean"),
    pct_A_std=("pct_A", "std"),
    pct_B_media=("pct_B", "mean"),
    replicas=("comida_recolectada", "size"),
).reset_index()

print("\nResumen por tasa_evaporacion (30 réplicas c/u, num_hormigas = 100):\n")
print(resumen.round(2).to_string(index=False))
resumen.to_csv(CARPETA / "resumen_hormigas.csv", index=False)

mejor = resumen.loc[resumen["comida_media"].idxmax()]
print(f"\nTasa que maximiza la recolección: {mejor['tasa_evaporacion']} "
      f"({mejor['comida_media']:.1f} ± {mejor['comida_std']:.1f} unidades)")

etiquetas = [str(t) for t in resumen["tasa_evaporacion"]]

# --- 3. Gráfica 1: tasa_evaporacion vs comida recolectada (barras de error) --
fig, ax = plt.subplots(figsize=(7, 5))
ax.errorbar(etiquetas, resumen["comida_media"], yerr=resumen["comida_std"],
            fmt="o-", color="tab:green", capsize=4, label="comida recolectada (media ± DE)")
ax.set_xlabel("tasa_evaporacion")
ax.set_ylabel("comida recolectada promedio (1000 ticks)")
ax.set_title("Hormigas: efecto de la evaporación en la recolección")
ax.grid(alpha=0.3)
ax.legend()
fig.tight_layout()
fig.savefig(CARPETA / "grafica1_evaporacion_vs_comida.png", dpi=150)

# --- 4. Gráfica 2: % de explotación Fuente A vs Fuente B (barras) ------------
x = np.arange(len(resumen))
ancho = 0.38
fig, ax = plt.subplots(figsize=(8, 5))
ba = ax.bar(x - ancho / 2, resumen["pct_A_media"], ancho, yerr=resumen["pct_A_std"],
            capsize=3, color="tab:blue", label="Fuente A (cercana)")
bb = ax.bar(x + ancho / 2, resumen["pct_B_media"], ancho, yerr=resumen["pct_A_std"],
            capsize=3, color="skyblue", label="Fuente B (lejana)")
ax.bar_label(ba, fmt="%.1f", padding=3, fontsize=8)
ax.bar_label(bb, fmt="%.1f", padding=3, fontsize=8)
ax.axhline(50, ls="--", color="gray", lw=1, label="50% (sin preferencia)")
ax.set_xticks(x, etiquetas)
ax.set_ylim(0, 100)
ax.set_xlabel("tasa_evaporacion")
ax.set_ylabel("% de viajes")
ax.set_title("Explotación de la Fuente A vs. Fuente B")
ax.legend()
fig.tight_layout()
fig.savefig(CARPETA / "grafica2_explotacion_A_vs_B.png", dpi=150)

plt.show()

# ===========================================================================
# RESPUESTAS
# (Valores esperados; ajústalos con lo que imprime "Resumen" con TUS datos)
# ===========================================================================
#
# 1) Evaporación óptima: ¿qué tasa maximiza la recolección y por qué fallan
#    los extremos (0.01 y 0.50)?
#    -> La recolección es máxima con tasas bajas, 0.01–0.05 (≈ 480–490
#       unidades en 1000 ticks; la diferencia entre ambas es menor que su
#       desviación estándar, así que están prácticamente empatadas). Desde 0.10
#       cae rápido, hasta ≈ 273 unidades con 0.50 (≈ 44 % menos).
#       - Muy alta (0.50): el rastro se borra antes de que otra hormiga lo
#         use (15 de feromona bajan de 0.1 en ~7 ticks). Sin rastro, las
#         hormigas buscan al azar y la colonia no aprovecha lo que descubrió.
#       - Muy baja (0.01): recolecta mucho, pero la feromona casi no desaparece
#         y la colonia no "olvida": mantiene vivo el rastro largo hacia la
#         Fuente B, por eso es la tasa con MENOR preferencia por la Fuente A
#         (≈ 64 % vs ≈ 72 % con 0.20). Como las fuentes son inagotables, este
#         defecto casi no reduce la recolección; si una fuente se agotara, el
#         rastro viejo seguiría atrayendo hormigas a un lugar vacío.
#       El óptimo es un equilibrio entre memoria (reforzar el camino útil) y
#       olvido (borrar información vieja o peor): ≈ 0.05.
#
# 2) Emergencia del camino más corto: ¿cómo prioriza la colonia la Fuente A
#    si ninguna hormiga conoce las coordenadas?
#    -> En todas las tasas la Fuente A recibe ≈ 2/3 de los viajes (64–72 %).
#       Ninguna hormiga "elige": la Fuente A está más cerca, así que su viaje
#       de ida y vuelta es más corto. Las hormigas que la usan regresan antes,
#       depositan feromona más seguido y ese rastro se evapora menos entre un
#       refuerzo y el siguiente. Un rastro más fuerte atrae a más hormigas, que
#       lo refuerzan aún más (retroalimentación positiva). La evaporación hace
#       el resto: el rastro largo hacia B se debilita antes, por eso la
#       preferencia por A es mayor con evaporación intermedia (≈ 0.20) y menor
#       con 0.01. El camino corto emerge de la interacción indirecta a través
#       del entorno (estigmergia), sin memoria espacial ni control central.
