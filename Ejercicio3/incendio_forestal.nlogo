;; =====================================================================
;;  EJERCICIO 3 - PROPAGACION DE INCENDIO FORESTAL (PERCOLACION)
;;  Solo patches (sin turtles). Estados por color:
;;    verde = arbol sano, rojo = en llamas, negro = ceniza, marron = cortafuegos
;; =====================================================================

globals [
  arboles-iniciales     ;; patches que pueden arder (todo menos los cortafuegos)
]

;; ---------------------------------------------------------------------
to setup
  clear-all
  ask patches [ set pcolor green ]

  ;; Cortafuegos opcionales: columnas verticales que nunca pueden arder
  if cortafuegos? [
    ask patches with [ pxcor != 0 and pxcor != min-pxcor
                       and pxcor mod espaciado_cortafuegos = 0 ] [
      set pcolor brown
    ]
  ]

  ;; Foco inicial
  ifelse foco_inicial = "patch central"
    [ ask patch 0 0 [ set pcolor red ] ]
    [ ask patches with [ pxcor = min-pxcor ] [ set pcolor red ] ]

  set arboles-iniciales count patches with [ pcolor != brown ]
  reset-ticks
end

;; ---------------------------------------------------------------------
to go
  let ardiendo patches with [ pcolor = red ]
  if not any? ardiendo [ stop ]               ;; el fuego se apago

  ;; 1) cada patch en llamas intenta incendiar a sus 4 vecinos ortogonales sanos
  ask ardiendo [
    ask neighbors4 with [ pcolor = green ] [
      if random-float 100 < probabilidad_propagacion [ set pcolor red ]
    ]
  ]
  ;; 2) despues de intentar propagar, el patch en llamas se vuelve ceniza
  ask ardiendo [ set pcolor black ]
  tick
end

;; ---------------------------------------------------------------------
;; INDICADORES
;; ---------------------------------------------------------------------
to-report quemados
  report count patches with [ pcolor = black ]
end

to-report porcentaje-quemado
  report 100 * quemados / arboles-iniciales
end
@#$#@#$#@
GRAPHICS-WINDOW
270
10
783
524
-1
-1
5.0
1
10
1
1
1
0
0
0
1
-50
50
-50
50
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
probabilidad_propagacion
probabilidad_propagacion
0
100
55.0
1
1
%
HORIZONTAL

CHOOSER
15
100
250
145
foco_inicial
foco_inicial
"patch central" "columna izquierda"
0

SWITCH
15
155
250
188
cortafuegos?
cortafuegos?
1
1
-1000

SLIDER
15
195
250
228
espaciado_cortafuegos
espaciado_cortafuegos
5
50
20.0
1
1
patches
HORIZONTAL

MONITOR
15
240
130
285
quemados
quemados
0
1
11

MONITOR
135
240
250
285
% quemado
porcentaje-quemado
1
1
11

PLOT
15
295
250
500
Patches quemados
ticks
patches
0.0
10.0
0.0
100.0
true
false
"" ""
PENS
"quemados" 1.0 0 -16777216 true "" "plot quemados"

@#$#@#$#@
## QUE ES?

Modelo de propagacion de un incendio forestal basado solo en patches (percolacion).
Verde = arbol sano, rojo = en llamas, negro = ceniza, marron = cortafuegos.

Cada tick, cada patch rojo intenta incendiar a sus 4 vecinos ortogonales verdes con
probabilidad probabilidad_propagacion y luego se convierte en ceniza.

## COMO USARLO

Elegir foco_inicial (patch central o columna izquierda), ajustar
probabilidad_propagacion, presionar setup y go. El modelo se detiene cuando no quedan
patches en llamas. El switch cortafuegos? agrega columnas que nunca arden.

El experimento BehaviorSpace "umbral_critico" barre la probabilidad de 30% a 80%.
@#$#@#$#@
default
true
0
Polygon -7500403 true true 150 5 40 250 150 205 260 250

@#$#@#$#@
NetLogo 6.4.0
@#$#@#$#@
setup
repeat 50 [ go ]
@#$#@#$#@
@#$#@#$#@
<experiments>
  <experiment name="umbral_critico" repetitions="20" sequentialRunOrder="true" runMetricsEveryStep="false">
    <setup>setup</setup>
    <go>go</go>
    <timeLimit steps="2000"/>
    <metric>quemados</metric>
    <metric>porcentaje-quemado</metric>
    <metric>ticks</metric>
    <enumeratedValueSet variable="foco_inicial">
      <value value="&quot;patch central&quot;"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="cortafuegos?">
      <value value="false"/>
    </enumeratedValueSet>
    <steppedValueSet variable="probabilidad_propagacion" first="30" step="2" last="80"/>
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
