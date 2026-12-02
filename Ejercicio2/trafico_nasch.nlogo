;; =====================================================================
;;  EJERCICIO 2 - FLUJO DE TRAFICO Y ATASCOS FANTASMA
;;  Modelo de Nagel-Schreckenberg en una autopista circular de 100 celdas
;;  (world wrapping horizontal = anillo). Densidad = num_coches / 100.
;; =====================================================================

globals [
  suma-velocidad        ;; acumulado de velocidad_promedio despues del calentamiento
  n-mediciones          ;; cantidad de ticks medidos (ticks 101 a 300)
]

turtles-own [
  velocidad             ;; celdas por tick (0 .. velocidad_maxima)
]

;; ---------------------------------------------------------------------
to setup
  clear-all
  ask patches [ set pcolor gray - 3 ]
  ;; max. 1 coche por celda: se eligen num_coches celdas distintas al azar
  ask n-of num_coches patches [
    sprout 1 [
      set shape "car"
      set heading 90            ;; avanzan hacia la derecha
      set velocidad 0
      colorear
    ]
  ]
  set suma-velocidad 0
  set n-mediciones 0
  reset-ticks
end

;; ---------------------------------------------------------------------
;; Actualizacion paralela (clasica de Nagel-Schreckenberg):
;; 1) todos los coches calculan su nueva velocidad con las reglas 1-3
;; 2) despues todos se mueven (regla 4)
to go
  ask turtles [ actualizar-velocidad ]
  ask turtles [ fd velocidad  colorear ]   ;; regla 4: movimiento
  tick
  if ticks > 100 [                         ;; se descartan 100 ticks de calentamiento
    set suma-velocidad suma-velocidad + velocidad_promedio
    set n-mediciones n-mediciones + 1
  ]
end

to actualizar-velocidad
  ;; Regla 1: aceleracion
  if velocidad < velocidad_maxima [ set velocidad velocidad + 1 ]
  ;; Regla 2: frenado por distancia (d = celdas hasta el coche de adelante)
  let d distancia-adelante
  if d <= velocidad [ set velocidad d - 1 ]
  ;; Regla 3: aleatoriedad (frenado humano)
  if velocidad > 0 and random-float 1 < p_frenado [ set velocidad velocidad - 1 ]
end

;; Distancia al coche de adelante. Si el siguiente esta en la celda contigua d = 1.
;; Solo se busca hasta velocidad_maxima (+1 si no hay nadie: no hace falta frenar).
to-report distancia-adelante
  let d 1
  while [ d <= velocidad_maxima and not any? turtles-on patch-ahead d ] [
    set d d + 1
  ]
  report d
end

to colorear   ;; rojo = detenido ... verde = velocidad maxima
  set color ifelse-value (velocidad = 0) [ red ]
            [ ifelse-value (velocidad < velocidad_maxima) [ yellow ] [ green ] ]
end

;; ---------------------------------------------------------------------
;; INDICADORES
;; ---------------------------------------------------------------------
to-report densidad
  report num_coches / count patches          ;; coches por celda (0.05 a 0.95)
end

to-report velocidad_promedio
  report mean [ velocidad ] of turtles
end

to-report flujo_vehicular
  report densidad * velocidad_promedio
end

;; Promedios de los ticks 101 a 300 (regimen estacionario, sin calentamiento)
to-report velocidad_estable
  if n-mediciones = 0 [ report velocidad_promedio ]
  report suma-velocidad / n-mediciones
end

to-report flujo_estable
  report densidad * velocidad_estable
end
@#$#@#$#@
GRAPHICS-WINDOW
270
10
1278
39
-1
-1
10.0
1
10
1
1
1
0
1
1
1
0
99
0
0
1
1
1
ticks
30.0

BUTTON
15
15
125
50
setup
setup
NIL
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

BUTTON
135
15
250
50
go
go
T
1
T
OBSERVER
NIL
NIL
NIL
NIL
0

SLIDER
15
60
250
93
num_coches
num_coches
5
95
30.0
1
1
NIL
HORIZONTAL

SLIDER
15
100
250
133
velocidad_maxima
velocidad_maxima
1
10
5.0
1
1
NIL
HORIZONTAL

SLIDER
15
140
250
173
p_frenado
p_frenado
0
0.5
0.3
0.01
1
NIL
HORIZONTAL

MONITOR
15
185
130
230
velocidad_promedio
velocidad_promedio
2
1
11

MONITOR
135
185
250
230
flujo_vehicular
flujo_vehicular
3
1
11

MONITOR
15
235
130
280
densidad
densidad
2
1
11

MONITOR
135
235
250
280
flujo (ticks 101+)
flujo_estable
3
1
11

PLOT
270
60
680
290
Velocidad promedio
ticks
celdas/tick
0.0
300.0
0.0
5.0
true
false
"" ""
PENS
"velocidad" 1.0 0 -13345367 true "" "plot velocidad_promedio"

PLOT
690
60
1100
290
Flujo vehicular
ticks
coches/tick
0.0
300.0
0.0
1.0
true
false
"" ""
PENS
"flujo" 1.0 0 -2674135 true "" "plot flujo_vehicular"

@#$#@#$#@
## QUE ES?

Modelo de Nagel-Schreckenberg: autopista circular de 100 celdas (world wrapping
horizontal). Cada tick, cada coche: (1) acelera en 1 si no esta a la velocidad maxima,
(2) frena a d - 1 si la distancia d al coche de adelante es <= a su velocidad,
(3) con probabilidad p_frenado reduce su velocidad en 1, (4) avanza "velocidad" celdas.
Las reglas 1-3 se calculan para todos los coches y luego todos se mueven (actualizacion
paralela).

Colores: rojo = detenido, amarillo = velocidad intermedia, verde = velocidad maxima.

## COMO USARLO

Ajustar num_coches, velocidad_maxima y p_frenado; presionar setup y go.
Con p_frenado > 0 y suficientes coches aparecen atascos que se mueven hacia atras
(atascos fantasma) sin que haya ningun obstaculo.

El experimento BehaviorSpace "diagrama_fundamental" ya esta configurado.
@#$#@#$#@
default
true
0
Polygon -7500403 true true 150 5 40 250 150 205 260 250

car
false
0
Polygon -7500403 true true 300 180 279 164 261 144 240 135 226 132 213 106 203 84 185 63 159 50 135 50 75 60 0 150 0 165 0 225 300 225 300 180
Circle -16777216 true false 180 180 90
Circle -16777216 true false 30 180 90
Polygon -16777216 true false 162 80 132 78 134 135 209 135 194 105 189 96 180 89
Circle -7500403 true true 47 195 58
Circle -7500403 true true 195 195 58

@#$#@#$#@
NetLogo 6.4.0
@#$#@#$#@
setup
repeat 50 [ go ]
@#$#@#$#@
@#$#@#$#@
<experiments>
  <experiment name="diagrama_fundamental" repetitions="30" sequentialRunOrder="true" runMetricsEveryStep="false">
    <setup>setup</setup>
    <go>go</go>
    <timeLimit steps="300"/>
    <metric>densidad</metric>
    <metric>velocidad_promedio</metric>
    <metric>flujo_vehicular</metric>
    <metric>velocidad_estable</metric>
    <metric>flujo_estable</metric>
    <enumeratedValueSet variable="velocidad_maxima">
      <value value="5"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="p_frenado">
      <value value="0"/>
      <value value="0.3"/>
    </enumeratedValueSet>
    <steppedValueSet variable="num_coches" first="10" step="10" last="90"/>
  </experiment>
</experiments>
@#$#@#$#@
@#$#@#$#@
default
0.0
-0.2 0 0.0 1.0
0.0 1 1.0 0.0
0.2 0 0.0 1.0
link direction
true
0
Line -7500403 true 150 150 90 180
Line -7500403 true 150 150 210 180
@#$#@#$#@
0
@#$#@#$#@
