;; =====================================================================
;;  EJERCICIO 6 - LA TRAGEDIA DE LOS COMUNES (PESCA SOSTENIBLE)
;;  50 pescadores (turtles) compiten por la biomasa de las zonas de mar
;;  (patches). Mundo 21 x 21 (-10 a 10) con world wrapping.
;; =====================================================================

turtles-own [
  riqueza               ;; entero, inicia en 100
]

patches-own [
  biomasa               ;; entero, 0 a capacidad-carga
]

globals [
  captura-tick          ;; peces extraidos en el ultimo tick (todos los pescadores)
]

;; ---------------------------------------------------------------------
;; 5. INICIALIZACION
;; ---------------------------------------------------------------------
to setup
  clear-all
  ask patches [
    set biomasa capacidad-carga
    colorear-patch
  ]
  create-turtles 50 [
    setxy 0 0                               ;; todos en el centro del mundo
    set shape "circle"
    set size 0.7
    set color orange
    set riqueza 100
  ]
  set captura-tick 0
  reset-ticks
end

;; ---------------------------------------------------------------------
;; 3. PROCESOS Y PROGRAMACION (orden por tick)
;; ---------------------------------------------------------------------
to go
  if biomasa-total = 0 [ stop ]             ;; colapso total del recurso
  set captura-tick 0

  ;; Fase 1 (Pescadores): moverse al patch de la vecindad (9 patches) con mas biomasa
  ask turtles [
    move-to max-one-of (patch-set patch-here neighbors) [ biomasa ]
  ]

  ;; Fase 2 (Extraccion): sacar cantidad-pesca o lo que quede
  ask turtles [
    if biomasa > 0 [
      let extraido min (list cantidad-pesca biomasa)
      set riqueza riqueza + extraido
      set biomasa biomasa - extraido
      set captura-tick captura-tick + extraido
    ]
  ]

  ;; Fase 3 (Regeneracion): crecimiento logistico, redondeado y acotado
  ask patches [
    let crecimiento round (tasa-regeneracion * biomasa * (1 - biomasa / capacidad-carga))
    set biomasa min (list capacidad-carga (biomasa + max (list 0 crecimiento)))
    colorear-patch
  ]
  tick
end

to colorear-patch      ;; azul claro = mucha biomasa, negro = mar agotado
  set pcolor scale-color blue biomasa 0 (capacidad-carga * 1.3)
end

;; ---------------------------------------------------------------------
;; INDICADORES
;; ---------------------------------------------------------------------
to-report biomasa-total
  report sum [ biomasa ] of patches
end

to-report porcentaje-biomasa
  report 100 * biomasa-total / (count patches * capacidad-carga)
end

to-report riqueza-promedio
  report mean [ riqueza ] of turtles
end

to-report zonas-agotadas            ;; patches con biomasa 0 (ya no se regeneran)
  report count patches with [ biomasa = 0 ]
end
@#$#@#$#@
GRAPHICS-WINDOW
270
10
703
444
-1
-1
20.0
1
10
1
1
1
0
1
1
1
-10
10
-10
10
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
tasa-regeneracion
tasa-regeneracion
0.01
0.5
0.1
0.01
1
NIL
HORIZONTAL

SLIDER
15
100
250
133
capacidad-carga
capacidad-carga
50
200
100.0
10
1
NIL
HORIZONTAL

SLIDER
15
140
250
173
cantidad-pesca
cantidad-pesca
1
20
10.0
1
1
NIL
HORIZONTAL

MONITOR
15
185
130
230
% biomasa
porcentaje-biomasa
1
1
11

MONITOR
135
185
250
230
zonas agotadas
zonas-agotadas
0
1
11

MONITOR
15
235
130
280
riqueza promedio
riqueza-promedio
1
1
11

MONITOR
135
235
250
280
captura (tick)
captura-tick
0
1
11

PLOT
715
10
1065
225
Biomasa total del mar
ticks
% de la capacidad
0.0
100.0
0.0
100.0
true
false
"" ""
PENS
"biomasa" 1.0 0 -13345367 true "" "plot porcentaje-biomasa"

PLOT
715
235
1065
444
Captura por tick
ticks
peces
0.0
100.0
0.0
10.0
true
false
"" ""
PENS
"captura" 1.0 0 -955883 true "" "plot captura-tick"

PLOT
15
290
250
444
Riqueza promedio
ticks
riqueza
0.0
100.0
0.0
200.0
true
false
"" ""
PENS
"riqueza" 1.0 0 -10899396 true "" "plot riqueza-promedio"

@#$#@#$#@
## QUE ES?

Tragedia de los comunes: 50 pescadores codiciosos se mueven al patch con mas biomasa
de su vecindad (9 patches), extraen cantidad-pesca y el mar se regenera con un
crecimiento logistico redondeado al entero. Si la extraccion supera la regeneracion,
la biomasa colapsa.

Azul claro = mucha biomasa, negro = zona agotada. Circulos naranjas = pescadores.

## COMO USARLO

Ajustar tasa-regeneracion, capacidad-carga y cantidad-pesca; presionar setup y go.
Con cantidad-pesca <= 8 el sistema se mantiene; con cantidad-pesca = 10 parece estable
cientos de ticks y luego colapsa; con valores mayores colapsa rapido.
@#$#@#$#@
default
true
0
Polygon -7500403 true true 150 5 40 250 150 205 260 250

circle
false
0
Circle -7500403 true true 0 0 300

@#$#@#$#@
NetLogo 6.4.0
@#$#@#$#@
setup
repeat 100 [ go ]
@#$#@#$#@
@#$#@#$#@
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
