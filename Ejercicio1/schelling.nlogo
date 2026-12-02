;; =====================================================================
;;  EJERCICIO 1 - SEGREGACION ESPACIAL (MODELO DE SCHELLING)
;;  Mundo 50 x 50 = 2500 celdas, densidad 80% -> 2000 agentes
;;  1000 grupo A (rojo) y 1000 grupo B (azul), vecindario de Moore (8)
;; =====================================================================

globals [
  densidad              ;; % de celdas ocupadas (fijo en 80)
]

turtles-own [
  feliz?                ;; true si la proporcion de vecinos iguales >= umbral
  total-vecinos         ;; cantidad de vecinos en las 8 celdas de Moore
  similitud             ;; fraccion (0 a 1) de vecinos de su mismo grupo
]

;; ---------------------------------------------------------------------
to setup
  clear-all
  set densidad 80
  let n-agentes round (count patches * densidad / 100)   ;; 2000
  ask n-of n-agentes patches [
    sprout 1 [
      set shape "square"
      set color blue                                      ;; grupo B
    ]
  ]
  ;; exactamente la mitad pasa al grupo A
  ask n-of (n-agentes / 2) turtles [ set color red ]      ;; grupo A
  actualizar-agentes
  reset-ticks
end

;; ---------------------------------------------------------------------
to go
  if all? turtles [ feliz? ] [ stop ]     ;; 100% felices -> se detiene
  ask turtles with [ not feliz? ] [ mudarse ]
  actualizar-agentes
  tick
end

;; Se muda a una celda vacia elegida al azar (uniforme entre las vacias)
to mudarse
  let destino one-of patches
  while [ any? turtles-on destino ] [ set destino one-of patches ]
  move-to destino
end

;; Evalua los 8 vecinos de Moore de cada agente
to actualizar-agentes
  ask turtles [
    let vecinos turtles-on neighbors
    set total-vecinos count vecinos
    ifelse total-vecinos = 0 [
      set similitud 0
      set feliz? true                       ;; sin vecinos = satisfecho
    ] [
      let iguales count vecinos with [ color = [color] of myself ]
      set similitud iguales / total-vecinos
      set feliz? (similitud * 100 >= umbral_similitud)
    ]
  ]
end

;; ---------------------------------------------------------------------
;; INDICADORES (usados por los monitores y por BehaviorSpace)
;; ---------------------------------------------------------------------
to-report porcentaje-felices
  report 100 * count turtles with [ feliz? ] / count turtles
end

;; Promedio de similitud de todos los agentes (que tienen al menos 1 vecino)
to-report porcentaje-similitud-real
  let con-vecinos turtles with [ total-vecinos > 0 ]
  if not any? con-vecinos [ report 0 ]
  report 100 * mean [ similitud ] of con-vecinos
end
@#$#@#$#@
GRAPHICS-WINDOW
260
10
668
419
-1
-1
8.0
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
49
0
49
1
1
1
ticks
30.0

BUTTON
15
15
120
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
130
15
240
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
65
240
98
umbral_similitud
umbral_similitud
0
100
30.0
1
1
%
HORIZONTAL

MONITOR
15
110
125
155
%_felices
porcentaje-felices
1
1
11

MONITOR
130
110
240
155
%_similitud_real
porcentaje-similitud-real
1
1
11

PLOT
15
170
240
380
Evolucion
ticks
%
0.0
10.0
0.0
100.0
true
true
"" ""
PENS
"% felices" 1.0 0 -10899396 true "" "plot porcentaje-felices"
"% similitud" 1.0 0 -2674135 true "" "plot porcentaje-similitud-real"

@#$#@#$#@
## QUE ES?

Modelo de segregacion de Schelling. 2000 agentes (50% rojos, 50% azules) en una
cuadricula de 50x50 con 20% de celdas vacias. Cada tick, los agentes cuya proporcion
de vecinos iguales (vecindario de Moore) es menor a umbral_similitud se mudan a una
celda vacia aleatoria. Un agente sin vecinos se considera satisfecho.

## COMO USARLO

1. Ajustar umbral_similitud.
2. Presionar setup y luego go.
3. Observar %_felices y %_similitud_real.

El experimento BehaviorSpace "barrido_umbral" ya esta configurado
(Tools > BehaviorSpace).
@#$#@#$#@
default
true
0
Polygon -7500403 true true 150 5 40 250 150 205 260 250

square
false
0
Rectangle -7500403 true true 30 30 270 270

@#$#@#$#@
NetLogo 6.4.0
@#$#@#$#@
setup
repeat 20 [ go ]
@#$#@#$#@
@#$#@#$#@
<experiments>
  <experiment name="barrido_umbral" repetitions="30" sequentialRunOrder="true" runMetricsEveryStep="false">
    <setup>setup</setup>
    <go>go</go>
    <timeLimit steps="500"/>
    <exitCondition>porcentaje-felices = 100</exitCondition>
    <metric>porcentaje-felices</metric>
    <metric>porcentaje-similitud-real</metric>
    <metric>ticks</metric>
    <steppedValueSet variable="umbral_similitud" first="10" step="10" last="80"/>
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
