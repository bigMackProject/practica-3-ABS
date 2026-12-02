"""
EJERCICIO 3 (OPCIONAL) - Incendio forestal: búsqueda del umbral crítico
Uso:  python analisis_incendio.py  [ruta_csv]
      (por defecto lee incendio_umbral_critico.csv en la misma carpeta)
Requiere: pandas, matplotlib
"""
import csv
import sys
from pathlib import Path

import matplotlib.pyplot as plt
import pandas as pd

CARPETA = Path(__file__).resolve().parent
CSV = Path(sys.argv[1]) if len(sys.argv) > 1 else CARPETA / "incendio_umbral_critico.csv"


# --- Lectura (acepta formato Table o Spreadsheet de BehaviorSpace) ----------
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
final = df.sort_values("[step]").groupby("[run number]").tail(1)

resumen = final.groupby("probabilidad_propagacion").agg(
    quemado_media=("porcentaje-quemado", "mean"),
    quemado_std=("porcentaje-quemado", "std"),
    ticks_media=("ticks", "mean"),
    replicas=("ticks", "size"),
).reset_index()
print(resumen.round(2).to_string(index=False))
resumen.to_csv(CARPETA / "resumen_incendio.csv", index=False)

umbral_90 = resumen.loc[resumen["quemado_media"] >= 90, "probabilidad_propagacion"].min()
print(f"\nProbabilidad mínima con >= 90% del bosque quemado (promedio): {umbral_90}%")

fig, ax = plt.subplots(figsize=(7, 5))
ax.errorbar(resumen["probabilidad_propagacion"], resumen["quemado_media"],
            yerr=resumen["quemado_std"], fmt="o-", color="tab:red", capsize=3,
            label="% del bosque quemado (media ± DE)")
ax.axvline(50, ls="--", color="gray", label="umbral teórico de percolación (50%)")
ax.axhline(90, ls=":", color="black", label="90% quemado")
ax.set_xlabel("probabilidad_propagacion (%)")
ax.set_ylabel("% del bosque quemado")
ax.set_title("Incendio forestal: transición de percolación")
ax.grid(alpha=0.3)
ax.legend()
fig.tight_layout()
fig.savefig(CARPETA / "grafica_umbral_critico.png", dpi=150)
plt.show()
