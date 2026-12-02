;; =====================================================================
;;  EJERCICIO 5 - DIFUSION DE UNA INNOVACION TECNOLOGICA (Protocolo ODD)
;;  200 personas en un espacio 2D continuo. 5% innovadores iniciales.
;;  Adopcion por influencia social (vecinos en radio 3) o por publicidad.
;; =====================================================================

globals [
  nuevos-adoptantes     ;; cuantos adoptaron en el ultimo tick
]

turtles-own [
  adoptado?             ;; true / false
]

;; ---------------------------------------------------------------------
;; 5. INICIALIZACION
;; ---------------------------------------------------------------------
to setup
  clear-all
  ask patches [ set pcolor white ]
  create-turtles 200 [
    setxy random-xcor random-ycor           ;; posiciones aleatorias continuas
    set shape "person"
    set size 1
    set adoptado? false
  ]
  ask n-of (0.05 * count turtles) turtles [ set adoptado? true ]   ;; 5% innovadores
  ask turtles [ actualizar-color ]
  set nuevos-adoptantes 0
  reset-ticks
end

;; ---------------------------------------------------------------------
;; 3. PROCESOS Y PROGRAMACION (orden por tick)
;; ---------------------------------------------------------------------
to go
  if all? turtles [ adoptado? ] [ stop ]    ;; saturacion: todos adoptaron
  set nuevos-adoptantes 0
  ask turtles [
    if not adoptado? [
      ;; 1. vecinos en radio 3 que ya adoptaron
      let vecinos other turtles in-radius 3
      let total count vecinos
      let adoptantes count vecinos with [ adoptado? ]
      ;; 2. fraccion de vecinos adoptantes (evitando division por cero)
      let fraccion-vecinos-adoptantes ifelse-value (total = 0) [ 0 ] [ adoptantes / total ]
      ;; 3. influencia social O publicidad
      if fraccion-vecinos-adoptantes >= umbral-influencia
         or random-float 1 < probabilidad-publicidad [
        set adoptado? true
        set nuevos-adoptantes nuevos-adoptantes + 1
      ]
    ]
    ;; 4. color: verde = adoptado, azul = no adoptado
    actualizar-color
  ]
  tick
end

to actualizar-color
  set color ifelse-value adoptado? [ green ] [ blue ]
end

;; ---------------------------------------------------------------------
;; INDICADORES
;; ---------------------------------------------------------------------
to-report porcentaje-adoptados
  report 100 * count turtles with [ adoptado? ] / count turtles
end
@#$#@#$#@
GRAPHICS-WINDOW
270
10
698
439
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

BUTTON
15
55
250
88
go (1 tick)
go
NIL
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
95
250
128
umbral-influencia
umbral-influencia
0
1
0.3
0.01
1
NIL
HORIZONTAL

SLIDER
15
135
250
168
probabilidad-publicidad
probabilidad-publicidad
0
0.1
0.01
0.001
1
NIL
HORIZONTAL

MONITOR
15
175
130
220
% adoptados
porcentaje-adoptados
1
1
11

MONITOR
135
175
250
220
adoptantes
count turtles with [ adoptado? ]
0
1
11

PLOT
710
10
1060
220
Curva de adopcion (S)
ticks
% adoptados
0.0
10.0
0.0
100.0
true
false
"" ""
PENS
"% adoptados" 1.0 0 -10899396 true "" "plot porcentaje-adoptados"

PLOT
710
230
1060
439
Nuevos adoptantes por tick
ticks
personas
0.0
10.0
0.0
10.0
true
false
"" ""
PENS
"nuevos" 1.0 1 -13345367 true "" "plot nuevos-adoptantes"

@#$#@#$#@
## QUE ES?

Implementacion del protocolo ODD "Difusion de una Innovacion Tecnologica".
200 personas en posiciones aleatorias; 5% son innovadores (adoptado? = true).
Cada tick, cada persona no adoptante cuenta a sus vecinos en radio 3; si la fraccion
de vecinos adoptantes es >= umbral-influencia, o si random-float 1 <
probabilidad-publicidad, adopta. Verde = adoptado, azul = no adoptado.

## COMO USARLO

Ajustar umbral-influencia y probabilidad-publicidad, presionar setup y go.
La grafica "Curva de adopcion" muestra la curva en S; "Nuevos adoptantes por tick"
muestra la campana correspondiente (la derivada de la S).

Valores sugeridos para ver la S: umbral-influencia = 0.3, probabilidad-publicidad = 0.01.
@#$#@#$#@
default
true
0
Polygon -7500403 true true 150 5 40 250 150 205 260 250

person
false
0
Circle -7500403 true true 110 5 80
Polygon -7500403 true true 105 90 120 195 90 285 105 300 135 300 150 225 165 300 195 300 210 285 180 195 195 90
Rectangle -7500403 true true 127 79 172 94
Polygon -7500403 true true 195 90 240 150 225 180 165 105
Polygon -7500403 true true 105 90 60 150 75 180 135 105

@#$#@#$#@
NetLogo 6.4.0
@#$#@#$#@
setup
repeat 10 [ go ]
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
