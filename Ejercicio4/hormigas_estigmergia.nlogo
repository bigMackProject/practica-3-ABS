;; =====================================================================
;;  EJERCICIO 4 - INTELIGENCIA DE ENJAMBRE Y FORRAJEO DE HORMIGAS
;;  Mundo 51 x 51 (-25 a 25), sin world wrapping.
;;  Nido radio 2 en (0,0); Fuente A (cercana) en (12,12); Fuente B (lejana)
;;  en (-20,-20), ambas de radio 2 e inagotables.
;; =====================================================================

globals [
  comida_recolectada    ;; total de unidades descargadas en el nido
  viajes-A              ;; viajes completados con comida de la Fuente A
  viajes-B              ;; viajes completados con comida de la Fuente B
]

patches-own [
  feromona              ;; 0 a 100
  nido?                 ;; true si el patch es parte del nido
  fuente                ;; 0 = nada, 1 = Fuente A, 2 = Fuente B
]

turtles-own [
  tiene_comida?
  fuente-actual         ;; de que fuente viene la comida que lleva (1 = A, 2 = B)
]

;; ---------------------------------------------------------------------
to setup
  clear-all
  ask patches [
    set feromona 0
    set nido? (distancexy 0 0 <= 2)
    set fuente 0
    if distancexy 12 12 <= 2   [ set fuente 1 ]
    if distancexy -20 -20 <= 2 [ set fuente 2 ]
    colorear-patch
  ]
  create-turtles num_hormigas [
    setxy 0 0
    set heading random 360
    set shape "bug"
    set size 1.5
    set color red
    set tiene_comida? false
    set fuente-actual 0
  ]
  set comida_recolectada 0
  set viajes-A 0
  set viajes-B 0
  reset-ticks
end

;; ---------------------------------------------------------------------
to go
  ask turtles [ ifelse tiene_comida? [ retornar ] [ explorar ] ]
  ;; Regla 3 (entorno): evaporacion en todos los patches
  ask patches [
    set feromona feromona * (1 - tasa_evaporacion)
    colorear-patch
  ]
  tick
end

;; Regla 1: exploracion (tiene_comida? = false)
to explorar
  ;; los 3 patches de enfrente: izquierda, centro, derecha
  let candidatos (patch-set patch-left-and-ahead 45 1
                            patch-ahead 1
                            patch-right-and-ahead 45 1)
  let mejor max-one-of candidatos [ feromona ]
  ifelse mejor != nobody and [ feromona ] of mejor > 0.1
    [ face mejor ]                          ;; sigue el rastro mas fuerte
    [ rt random-float 90 - 45 ]             ;; giro aleatorio entre -45 y 45
  if not can-move? 1 [ rt 180 ]             ;; borde del mundo (sin wrapping)
  fd 1
  if fuente > 0 [                           ;; piso comida
    set tiene_comida? true
    set fuente-actual fuente
    set color orange
  ]
end

;; Regla 2: retorno (tiene_comida? = true)
to retornar
  facexy 0 0
  fd 1
  set feromona min (list 100 (feromona + 15))
  if nido? [
    set comida_recolectada comida_recolectada + 1
    if fuente-actual = 1 [ set viajes-A viajes-A + 1 ]
    if fuente-actual = 2 [ set viajes-B viajes-B + 1 ]
    set tiene_comida? false
    set fuente-actual 0
    set color red
    rt 180                                  ;; sale de nuevo por donde vino
  ]
end

to colorear-patch
  ifelse nido? [ set pcolor violet ] [
    ifelse fuente = 1 [ set pcolor blue ] [
      ifelse fuente = 2 [ set pcolor sky ]
        [ set pcolor scale-color green feromona 0 60 ]   ;; gradiente de feromona
    ]
  ]
end

;; ---------------------------------------------------------------------
;; INDICADORES
;; ---------------------------------------------------------------------
to-report porcentaje-viajes-A
  if viajes-A + viajes-B = 0 [ report 0 ]
  report 100 * viajes-A / (viajes-A + viajes-B)
end

to-report porcentaje-viajes-B
  if viajes-A + viajes-B = 0 [ report 0 ]
  report 100 * viajes-B / (viajes-A + viajes-B)
end
@#$#@#$#@
GRAPHICS-WINDOW
270
10
788
529
-1
-1
10.0
1
10
1
1
1
0
0
0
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
num_hormigas
num_hormigas
10
200
100.0
1
1
NIL
HORIZONTAL

SLIDER
15
100
250
133
tasa_evaporacion
tasa_evaporacion
0.01
0.5
0.05
0.01
1
NIL
HORIZONTAL

MONITOR
15
145
250
190
comida_recolectada
comida_recolectada
0
1
11

MONITOR
15
195
130
240
viajes Fuente A
viajes-A
0
1
11

MONITOR
135
195
250
240
viajes Fuente B
viajes-B
0
1
11

MONITOR
15
245
130
290
% viajes A
porcentaje-viajes-A
1
1
11

MONITOR
135
245
250
290
% viajes B
porcentaje-viajes-B
1
1
11

PLOT
15
300
250
520
Recoleccion
ticks
unidades
0.0
100.0
0.0
50.0
true
true
"" ""
PENS
"total" 1.0 0 -16777216 true "" "plot comida_recolectada"
"Fuente A" 1.0 0 -13345367 true "" "plot viajes-A"
"Fuente B" 1.0 0 -13791810 true "" "plot viajes-B"

@#$#@#$#@
## QUE ES?

Forrajeo de hormigas por estigmergia. Las hormigas exploran al azar o siguiendo la
feromona de los 3 patches de enfrente; al encontrar comida regresan en linea recta
al nido dejando +15 de feromona por patch (tope 100). La feromona se evapora cada tick
multiplicandose por (1 - tasa_evaporacion).

Colores: violeta = nido, azul = Fuente A (cercana, (12,12)), celeste = Fuente B
(lejana, (-20,-20)), verde = feromona (mas claro = mas concentracion).
Hormigas rojas = buscando, naranjas = llevando comida.

## COMO USARLO

Ajustar num_hormigas y tasa_evaporacion, presionar setup y go.
El experimento BehaviorSpace "barrido_evaporacion" ya esta configurado.
@#$#@#$#@
default
true
0
Polygon -7500403 true true 150 5 40 250 150 205 260 250

bug
true
0
Circle -7500403 true true 96 182 108
Circle -7500403 true true 110 127 80
Circle -7500403 true true 110 75 80
Line -7500403 true 150 100 80 30
Line -7500403 true 150 100 220 30

@#$#@#$#@
NetLogo 6.4.0
@#$#@#$#@
setup
repeat 200 [ go ]
@#$#@#$#@
@#$#@#$#@
<experiments>
  <experiment name="barrido_evaporacion" repetitions="30" sequentialRunOrder="true" runMetricsEveryStep="false">
    <setup>setup</setup>
    <go>go</go>
    <timeLimit steps="1000"/>
    <metric>comida_recolectada</metric>
    <metric>viajes-A</metric>
    <metric>viajes-B</metric>
    <metric>porcentaje-viajes-A</metric>
    <enumeratedValueSet variable="num_hormigas">
      <value value="100"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="tasa_evaporacion">
      <value value="0.01"/>
      <value value="0.05"/>
      <value value="0.1"/>
      <value value="0.2"/>
      <value value="0.35"/>
      <value value="0.5"/>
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
