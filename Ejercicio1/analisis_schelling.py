"""
EJERCICIO 1 - Modelo de Schelling: análisis del barrido de BehaviorSpace
Uso:  python analisis_schelling.py  [ruta_csv]
      (por defecto lee schelling_barrido_umbral.csv en la misma carpeta)
Requiere: pandas, matplotlib
"""
import sys
from pathlib import Path

import matplotlib.pyplot as plt
import pandas as pd

CARPETA = Path(__file__).resolve().parent
CSV = Path(sys.argv[1]) if len(sys.argv) > 1 else CARPETA / "schelling_barrido_umbral.csv"

# --- 1. Lectura ------------------------------------------------------------
# El formato "Table" de BehaviorSpace trae líneas de metadatos antes del
# encabezado (la cantidad cambia según la versión de NetLogo), así que se busca
# la línea que empieza con "[run number]".
with open(CSV, encoding="utf-8-sig") as f:
    lineas = f.readlines()
fila_encabezado = next(
    (i for i, l in enumerate(lineas) if l.strip().strip('"').startswith("[run number]")),
    None,
)
if fila_encabezado is None:
    print("No se encontró la columna [run number]. Primeras líneas del archivo:")
    print("".join(lineas[:10]))
    sys.exit("Revisa que exportaste en formato *Table* (no Spreadsheet).")

df = pd.read_csv(CSV, skiprows=fila_encabezado)
df.columns = [c.strip() for c in df.columns]
df = df.rename(columns={
    "porcentaje-felices": "pct_felices",
    "porcentaje-similitud-real": "pct_similitud_real",
})
print("Columnas leídas:", list(df.columns))

# Con runMetricsEveryStep="false" ya hay una sola fila por corrida; por si acaso,
# nos quedamos con la última fila (estado final) de cada corrida.
orden = "[step]" if "[step]" in df.columns else "ticks"
final = df.sort_values(orden).groupby("[run number]").tail(1).copy()
final["convergio"] = final["pct_felices"] == 100

# --- 2. Procesamiento: media y desviación estándar por umbral --------------
resumen = final.groupby("umbral_similitud").agg(
    similitud_media=("pct_similitud_real", "mean"),
    similitud_std=("pct_similitud_real", "std"),
    ticks_media=("ticks", "mean"),
    ticks_std=("ticks", "std"),
    replicas=("ticks", "size"),
    pct_convergencia=("convergio", lambda s: 100 * s.mean()),
).reset_index()

print("\nResumen por umbral_similitud (30 réplicas c/u):\n")
print(resumen.round(2).to_string(index=False))
resumen.to_csv(CARPETA / "resumen_schelling.csv", index=False)

# --- 3. Gráfica 1: umbral vs % similitud real (con barras de error y y = x) --
fig, ax = plt.subplots(figsize=(7, 5))
ax.errorbar(resumen["umbral_similitud"], resumen["similitud_media"],
            yerr=resumen["similitud_std"], fmt="o-", capsize=4,
            label="% similitud real (media ± DE)")
ax.plot([0, 100], [0, 100], "--", color="gray", label="y = x (tolerancia individual)")
ax.set_xlim(0, 90)
ax.set_ylim(0, 105)
ax.set_xlabel("umbral_similitud (%)")
ax.set_ylabel("% similitud real promedio")
ax.set_title("Schelling: preferencia individual vs. segregación emergente")
ax.grid(alpha=0.3)
ax.legend()
fig.tight_layout()
fig.savefig(CARPETA / "grafica1_umbral_vs_similitud.png", dpi=150)

# --- 4. Gráfica 2: umbral vs ticks de convergencia --------------------------
fig, ax = plt.subplots(figsize=(7, 5))
ax.errorbar(resumen["umbral_similitud"], resumen["ticks_media"],
            yerr=resumen["ticks_std"], fmt="s-", color="tab:red", capsize=4,
            label="ticks de convergencia (media ± DE)")
ax.axhline(500, ls=":", color="black", label="límite de 500 ticks")
ax.set_xlabel("umbral_similitud (%)")
ax.set_ylabel("ticks promedio")
ax.set_title("Schelling: tiempo de convergencia según el umbral")
ax.grid(alpha=0.3)
ax.legend()
fig.tight_layout()
fig.savefig(CARPETA / "grafica2_umbral_vs_ticks.png", dpi=150)

plt.show()

# ===========================================================================
# RESPUESTAS (datos reales: 8 umbrales x 30 réplicas, NetLogo 7.0.4)
# ===========================================================================
#
# 1) Con un umbral del 30%, ¿qué % de similitud real se alcanza y por qué
#    difiere tanto de la tolerancia individual?
#    -> Con umbral = 30% la similitud real promedio es 74.09% (DE = 1.24),
#       casi 2.5 veces lo que cada agente exige. Cada agente insatisfecho que
#       se muda sale de una zona mixta y llega a otra donde refuerza a su grupo;
#       eso deja en minoría a los del otro grupo en su barrio anterior, que a su
#       vez se mudan. Este efecto en cadena (retroalimentación positiva) hace
#       crecer grupos homogéneos hasta formar barrios segregados: la segregación
#       es un fenómeno emergente que ningún agente busca individualmente.
#
# 2) Según la segunda gráfica, ¿en qué umbral colapsa el sistema?
#    -> Hasta 50% converge en menos de ~16 ticks. Desde 60% el tiempo crece
#       rápido (34.2 ticks) y en 70% llega a 58.6 ticks (DE = 10.6). En 80% el
#       sistema colapsa: 0 de 30 réplicas converge en 500 ticks, solo ~12% de
#       agentes quedan felices y la similitud cae a 52.02%, porque los agentes
#       se mudan sin parar y nunca se forman barrios estables.
#       El colapso ocurre entre 70% y 80% (en el barrido, en umbral = 80%).