;; =====================================================================
;;  EJERCICIO 7 - COMPORTAMIENTO COLECTIVO Y FLOCKING (MODELO BOIDS)
;;  Mundo 51 x 51 (-25 a 25) con world wrapping. 100 agentes,
;;  velocidad constante 1, giro maximo 20 grados por tick.
;; =====================================================================

;; ---------------------------------------------------------------------
to setup
  clear-all
  ask patches [ set pcolor black ]
  create-turtles 100 [
    setxy random-xcor random-ycor
    set heading random-float 360
    set shape "triangle"
    set size 1.5
    set color yellow
  ]
  reset-ticks
end

;; ---------------------------------------------------------------------
to go
  ask turtles [ moverse ]
  tick
end

to moverse
  let vecinos other turtles in-radius radio_vision

  ifelse not any? vecinos [
    ;; sin vecinos: mantiene el rumbo con una pequena perturbacion
    rt random 10 - random 10
  ] [
    ;; Cada regla da un ANGULO; se descompone en (sin, cos) y se pondera
    let vx 0
    let vy 0

    ;; 1. SEPARACION: angulo promedio opuesto (towards + 180) a los muy cercanos.
    ;;    "towards myself" (desde el vecino hacia mi) = towards vecino + 180
    let cercanos vecinos with [ distance myself < radio_separacion and distance myself > 0 ]
    if any? cercanos [
      let sx mean [ sin (towards myself) ] of cercanos
      let sy mean [ cos (towards myself) ] of cercanos
      if sx != 0 or sy != 0 [
        let ang-sep atan sx sy
        set vx vx + peso_separacion * (sin ang-sep)
        set vy vy + peso_separacion * (cos ang-sep)
      ]
    ]

    ;; 2. ALINEACION: orientacion promedio de los vecinos (promedio vectorial,
    ;;    asi 350 y 10 grados promedian 0 y no 180)
    let ax mean [ sin heading ] of vecinos
    let ay mean [ cos heading ] of vecinos
    if ax != 0 or ay != 0 [
      let ang-ali atan ax ay
      set vx vx + peso_alineacion * (sin ang-ali)
      set vy vy + peso_alineacion * (cos ang-ali)
    ]

    ;; 3. COHESION: angulo hacia el centro de masa de los vecinos visibles
    ifelse cohesion_con_wrap? [
      ;; centro de masa calculado con distancias "envueltas" (correcto con wrapping)
      let lejanos vecinos with [ distance myself > 0 ]
      if any? lejanos [
        let ox mean [ 0 - (distance myself) * sin (towards myself) ] of lejanos
        let oy mean [ 0 - (distance myself) * cos (towards myself) ] of lejanos
        if ox != 0 or oy != 0 [
          let ang-coh atan ox oy
          set vx vx + peso_cohesion * (sin ang-coh)
          set vy vy + peso_cohesion * (cos ang-coh)
        ]
      ]
    ] [
      ;; formula literal del enunciado (falla cuando la bandada cruza el borde)
      let cx mean [ xcor ] of vecinos
      let cy mean [ ycor ] of vecinos
      if distancexy cx cy > 0 [
        let ang-coh towardsxy cx cy
        set vx vx + peso_cohesion * (sin ang-coh)
        set vy vy + peso_cohesion * (cos ang-coh)
      ]
    ]

    ;; ACTUALIZACION: girar hacia el angulo resultante, maximo 20 grados
    if vx != 0 or vy != 0 [
      let objetivo atan vx vy
      let giro subtract-headings objetivo heading
      rt max (list -20 (min (list 20 giro)))
    ]
  ]
  fd 1   ;; velocidad constante
end

;; ---------------------------------------------------------------------
;; INDICADORES
;; ---------------------------------------------------------------------
;; Magnitud del vector promedio de (dx, dy): 0 = caos, 1 = todos alineados
to-report polarizacion
  let mx mean [ dx ] of turtles
  let my-dy mean [ dy ] of turtles
  report sqrt (mx * mx + my-dy * my-dy)
end

;; Vecinos promedio dentro de radio_vision (mide agrupamiento)
to-report vecinos_promedio
  report mean [ count other turtles in-radius radio_vision ] of turtles
end
@#$#@#$#@
GRAPHICS-WINDOW
270
10
783
524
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
-25
25
-25
25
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
peso_separacion
peso_separacion
0
3
1.5
0.1
1
NIL
HORIZONTAL

SLIDER
15
100
250
133
peso_alineacion
peso_alineacion
0
3
1.0
0.1
1
NIL
HORIZONTAL

SLIDER
15
140
250
173
peso_cohesion
peso_cohesion
0
3
1.0
0.1
1
NIL
HORIZONTAL

SLIDER
15
180
250
213
radio_vision
radio_vision
1
10
5.0
0.5
1
NIL
HORIZONTAL

SLIDER
15
220
250
253
radio_separacion
radio_separacion
0.5
5
2.0
0.5
1
NIL
HORIZONTAL

SWITCH
15
260
250
293
cohesion_con_wrap?
cohesion_con_wrap?
0
1
-1000

MONITOR
15
300
130
345
polarizacion
polarizacion
3
1
11

MONITOR
135
300
250
345
vecinos_promedio
vecinos_promedio
2
1
11

PLOT
795
10
1145
260
Polarizacion
ticks
polarizacion
0.0
500.0
0.0
1.0
true
false
"" ""
PENS
"polarizacion" 1.0 0 -2674135 true "" "plot polarizacion"

PLOT
795
270
1145
524
Vecinos promedio
ticks
vecinos
0.0
500.0
0.0
10.0
true
false
"" ""
PENS
"vecinos" 1.0 0 -13345367 true "" "plot vecinos_promedio"

@#$#@#$#@
## QUE ES?

Modelo Boids: 100 agentes en un mundo 51x51 con wrapping. Cada tick, si un agente tiene
vecinos en radio_vision calcula tres angulos (separacion, alineacion, cohesion), los
descompone con sin/cos, los pondera con sus pesos, gira hacia el angulo resultante
(maximo 20 grados) y avanza 1. Sin vecinos, mantiene el rumbo con una perturbacion
aleatoria.

## NOTA SOBRE LA COHESION

Con cohesion_con_wrap? = On, el centro de masa se calcula con distancias "envueltas",
que es lo correcto en un mundo con wrapping. Con Off se usa la formula literal
towardsxy (mean [xcor]) (mean [ycor]): cuando una bandada cruza el borde, algunos
vecinos tienen x = +24 y otros x = -24, el promedio da ~0 y los agentes giran hacia
el centro del mundo, rompiendo la bandada.

## INDICADORES

polarizacion = magnitud del vector promedio de (dx, dy): 0 = caos, 1 = todos alineados.
vecinos_promedio = vecinos promedio en radio_vision (agrupamiento).
@#$#@#$#@
default
true
0
Polygon -7500403 true true 150 5 40 250 150 205 260 250

triangle
true
0
Polygon -7500403 true true 150 30 15 255 285 255

@#$#@#$#@
NetLogo 6.4.0
@#$#@#$#@
setup
repeat 100 [ go ]
@#$#@#$#@
@#$#@#$#@
<experiments>
  <experiment name="transicion_alineacion" repetitions="30" sequentialRunOrder="true" runMetricsEveryStep="false">
    <setup>setup</setup>
    <go>go</go>
    <timeLimit steps="500"/>
    <metric>polarizacion</metric>
    <metric>vecinos_promedio</metric>
    <enumeratedValueSet variable="peso_separacion">
      <value value="1.5"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="peso_cohesion">
      <value value="1"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="radio_vision">
      <value value="5"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="radio_separacion">
      <value value="2"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="cohesion_con_wrap?">
      <value value="true"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="peso_alineacion">
      <value value="0"/>
      <value value="0.3"/>
      <value value="0.6"/>
      <value value="1"/>
      <value value="1.5"/>
      <value value="2.5"/>
    </enumeratedValueSet>
  </experiment>
  <experiment name="pregunta2_sin_alineacion" repetitions="30" sequentialRunOrder="true" runMetricsEveryStep="false">
    <setup>setup</setup>
    <go>go</go>
    <timeLimit steps="500"/>
    <metric>polarizacion</metric>
    <metric>vecinos_promedio</metric>
    <enumeratedValueSet variable="peso_separacion">
      <value value="2.5"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="peso_cohesion">
      <value value="3"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="radio_vision">
      <value value="5"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="radio_separacion">
      <value value="2"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="cohesion_con_wrap?">
      <value value="true"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="peso_alineacion">
      <value value="0"/>
    </enumeratedValueSet>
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
