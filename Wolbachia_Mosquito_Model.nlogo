globals [
  wind-speed
  wind-angle
  initial-wild-pop
  initial-wolbachia-pop
  eighty-percent-reached?
]

breed [mosquitoes mosquito]
breed [humans human]
breed [breeding-sites breeding-site]

breeding-sites-own [
  site-type
  carrying-capacity
  wild-larvae
  wolbachia-larvae
]

mosquitoes-own [
  gender
  genotype
  energy
  age
  lifespan
  state
  search-radius
  has-mated?
  mate-genotype
]

humans-own [
  accessibility
]

patches-own [
  obstacle?
  water-level
]

to setup
  clear-all
  setup-globals
  setup-patches
  update-wind
  setup-humans
  setup-breeding-sites
  setup-initial-mosquitoes
  reset-ticks
end

to setup-globals
  set wind-speed 0
  set wind-angle 0
  set initial-wild-pop 800
  set initial-wolbachia-pop 0
  set eighty-percent-reached? false
end

to setup-patches
  ask patches [
    set obstacle? false
    set water-level 0
    set pcolor 35 + random 3
    if (pxcor mod 10 > 2) and (pycor mod 10 > 2) [
      if random-float 100 < 70 [
        set obstacle? true
        set pcolor 9
      ]
    ]
  ]
  ask patches with [abs pxcor < 3] [
    set obstacle? false
    set pcolor black
  ]
end

to update-wind
  ifelse monsoon-mode? [
    set wind-speed 0.5 + random-float 0.5
    set wind-angle 45 + random 20
    if random 100 < 2 [
      create-temporary-puddle
    ]
    ask breeding-sites with [site-type = "bucket" or site-type = "canal"] [
      if random 100 < 5 [
        set wild-larvae 0
        set wolbachia-larvae 0
      ]
    ]
  ] [
    set wind-speed 0.1
    set wind-angle random 360
  ]
  ask breeding-sites with [site-type = "puddle"] [
    if random 100 < 1 [
      die
    ]
  ]
end

to create-temporary-puddle
  create-breeding-sites 1 [
    setxy random-xcor random-ycor
    while [obstacle?] [ setxy random-xcor random-ycor ]
    set shape "circle"
    set color cyan + 2
    set size 0.5
    set site-type "puddle"
    set carrying-capacity 25
    set wild-larvae 0
    set wolbachia-larvae 0
  ]
end

to setup-humans
  create-humans 200 [
    set shape "person"
    set color yellow
    let housing-patch one-of patches with [
      (pxcor mod 10 > 2) and (pycor mod 10 > 2) and not obstacle?
    ]
    ifelse housing-patch != nobody [
      move-to housing-patch
    ] [
      setxy random-xcor random-ycor
      while [obstacle?] [ setxy random-xcor random-ycor ]
    ]
    let nearby-obstacles count neighbors with [obstacle?]
    ifelse nearby-obstacles = 0 [
      set accessibility 0.9
    ] [
      set accessibility 0.3
    ]
  ]
end

to setup-breeding-sites
  create-breeding-sites 80 [
    setxy random-xcor random-ycor
    while [obstacle?] [ setxy random-xcor random-ycor ]
    set shape "circle"
    set color blue
    set site-type one-of ["bucket" "construction" "canal"]
    if site-type = "bucket" [
      set carrying-capacity 50
      set size 1
      set color cyan
    ]
    if site-type = "construction" [
      set carrying-capacity 1000
      set size 3
      set color blue
    ]
    if site-type = "canal" [
      set carrying-capacity 200
      set size 2
      set color sky
    ]
    set wild-larvae 20 + random 30
    set wolbachia-larvae 0
  ]
end

to setup-initial-mosquitoes
  create-mosquitoes initial-wild-pop [
    setxy random-xcor random-ycor
    while [obstacle?] [ setxy random-xcor random-ycor ]
    set gender one-of ["male" "female"]
    set genotype "wild"
    set energy 70 + random 30
    set age random 7
    ifelse gender = "male" [
      set lifespan (3 + random 4) * 4 ;; 12-24 ticks (3-6 days)
    ] [
      set lifespan (8 + random 14) * 4 ;; 32-88 ticks (8-22 days)
    ]
    set state "seeking-mate"
    set search-radius 2
    set has-mated? false
    ifelse gender = "female" [
      set shape "bug"
      set size 1.5
    ] [
      set shape "circle"
      set size 0.8
    ]
    set color red
  ]
end

to go
  ask mosquitoes [
    move-mosquitoes
    mosquito-behavior
  ]
  update-larvae
  update-wind
  tick
  if count mosquitoes with [genotype = "wild"] = 0 [
    user-message "Wild population eliminated! Success."
    stop
  ]
  if not eighty-percent-reached? [
    let total-pop count mosquitoes
    if total-pop > 0 [
      let wolbachia-pop count mosquitoes with [genotype = "wolbachia"]
      if (wolbachia-pop / total-pop) >= 0.8 [
        set eighty-percent-reached? true
        print (word "80% Replacement Reached at Tick: " ticks)
      ]
    ]
  ]
end

to release-wolbachia
  let num-to-release 10000
  ifelse release-strategy = "centralized" [
    create-mosquitoes num-to-release [
      setxy 0 0
      set gender one-of ["male" "female"]
      set genotype "wolbachia"
      set color green
      set size 1.5
      set shape "bug"
      set energy 100
      set age 0
      ifelse gender = "male" [
        set lifespan (3 + random 4) * 4 ;; 12-24 ticks (3-6 days)
      ] [
        set lifespan (8 + random 14) * 4 ;; 32-88 ticks (8-22 days)
      ]
      set state "seeking-mate"
      set search-radius 2
      set has-mated? false
    ]
  ] [
    let batch-size 100
    let num-batches 100
    repeat num-batches [
      let rx random-xcor
      let ry random-ycor
      create-mosquitoes batch-size [
        setxy rx ry
        set gender one-of ["male" "female"]
        set genotype "wolbachia"
        set color green
        set size 1.5
        set shape "bug"
        set energy 100
        set age 0
        ifelse gender = "male" [
          set lifespan (3 + random 4) * 4 ;; 12-24 ticks (3-6 days)
        ] [
          set lifespan (8 + random 14) * 4 ;; 32-88 ticks (8-22 days)
        ]
        set state "seeking-mate"
        set search-radius 2
        set has-mated? false
      ]
    ]
  ]
end

to add-construction-site
  create-breeding-sites 1 [
    setxy random-xcor random-ycor
    while [obstacle?] [ setxy random-xcor random-ycor ]
    set shape "circle"
    set color blue + 2
    set size 4
    set site-type "construction"
    set carrying-capacity 2000
    set wild-larvae 0
    set wolbachia-larvae 0
    set label "SUPER SITE"
  ]
end

to move-mosquitoes
  ;; Base movement: slightly bumped to prevent getting totally stuck
  ;; 0.5 patch = 2.5 meters per 6 hours (still biologically realistic)
  let step-length 0.4 + random-float 0.4
  
  ;; ---------------------------------------------------------
  ;; NEW: OLFACTORY SENSING (The "Smell" Logic)
  ;; ---------------------------------------------------------
  let target nobody
  
  ;; If hungry, smell for humans within 3 patches (15 meters)
  if state = "seeking-blood" [
    set target min-one-of (humans in-radius 3) [distance myself]
  ]
  
  ;; If ready to lay eggs, smell for water within 3 patches
  if state = "seeking-water" [
    set target min-one-of (breeding-sites in-radius 3) [distance myself]
  ]
  
  ;; If a target is found, fly TOWARDS it
  ifelse target != nobody [
    face target
    ;; Mosquitoes fly faster/more direct when chasing a scent
    set step-length 1.0 
  ] [
    ;; If no target, wander randomly (Standard random walk)
    rt random 45 - random 45
  ]
  ;; ---------------------------------------------------------

  ;; Wind Effect (Keep this small so it doesn't overpower the sensing)
  let step-dx (sin heading * step-length)
  let step-dy (cos heading * step-length)
  
  let w-dx (sin wind-angle * (wind-speed * 0.05)) ;; Reduced wind influence
  let w-dy (cos wind-angle * (wind-speed * 0.05))
  
  let final-step-dx step-dx + w-dx
  let final-step-dy step-dy + w-dy
  
  let new-heading atan final-step-dx final-step-dy
  let new-dist sqrt (final-step-dx ^ 2 + final-step-dy ^ 2)
  
  set heading new-heading
  let target-patch patch-ahead new-dist
  
  if target-patch != nobody [
    ifelse [obstacle?] of target-patch [
      rt 180
    ] [
      fd new-dist
    ]
  ]
end

to mosquito-behavior
  set age age + 1
  ;; Burns energy so it hits 0 after roughly 3-4 days without food (1 tick = 6 hours)
  set energy energy - 8
  if energy <= 0 or age > lifespan [
    die
    stop
  ]
  if gender = "male" [
    ifelse energy < 50 [
      if random 100 < 20 [
        set energy energy + 20
        if energy > 100 [ set energy 100 ]
      ]
    ] [
      attempt-mate
    ]
  ]
  if gender = "female" [
    ;; If energy drops below threshold (~after 2 days), seek blood
    if energy < 40 and state != "seeking-water" and state != "seeking-mate" [
      set state "seeking-blood"
    ]
    if state = "seeking-mate" [
      attempt-mate
      if has-mated? [ set state "seeking-blood" ]
    ]
    if state = "seeking-blood" [
      ;; Allow biting/laying if within 0.5 patches (2.5 meters)
      let target-human one-of humans in-radius 0.5
      if target-human != nobody [
        if random-float 1.0 < [accessibility] of target-human [
          set energy energy + 50
          set state "seeking-water"
        ]
      ]
    ]
    if state = "seeking-water" [
      let site one-of breeding-sites in-radius 0.5
      if site != nobody [
        lay-eggs site
        set state "seeking-blood"
      ]
    ]
  ]
end

to attempt-mate
  let potential-partner one-of other mosquitoes-here with [gender != [gender] of myself]
  if potential-partner != nobody [
    if gender = "female" and not has-mated? [
      set has-mated? true
      set mate-genotype [genotype] of potential-partner
    ]
  ]
end

to lay-eggs [site]
  ;; Biology: A female lays 100-150 eggs per batch
  let eggs-to-lay 100 + random 51
  ifelse genotype = "wild" [
    ifelse mate-genotype = "wolbachia" [
      ;; CI: Dead eggs
    ] [
      ask site [ set wild-larvae wild-larvae + eggs-to-lay ]
    ]
  ] [
    ask site [ set wolbachia-larvae wolbachia-larvae + eggs-to-lay ]
  ]
  set energy energy - 10
end

to update-larvae
  let emergence-list []
  ask breeding-sites [
    let total-larvae wild-larvae + wolbachia-larvae
    if total-larvae > carrying-capacity [
      let survival-rate (carrying-capacity / total-larvae)
      set wild-larvae wild-larvae * survival-rate
      set wolbachia-larvae wolbachia-larvae * survival-rate
    ]
    ;; Temperature-dependent hatch rate (divided by 4 for 6h ticks)
    let hatch-rate 0.025
    if temperature > 28 [ set hatch-rate 0.050 ] ;; Warmer → faster development
    if temperature < 22 [ set hatch-rate 0.0125 ] ;; Cooler → slower development

    let new-wild floor (wild-larvae * hatch-rate)
    let new-wolbachia floor (wolbachia-larvae * hatch-rate)
    if new-wild > 0 [
      set emergence-list lput (list xcor ycor new-wild "wild") emergence-list
      set wild-larvae wild-larvae - new-wild
    ]
    if new-wolbachia > 0 [
      set emergence-list lput (list xcor ycor new-wolbachia "wolbachia") emergence-list
      set wolbachia-larvae wolbachia-larvae - new-wolbachia
    ]
  ]
  foreach emergence-list [ emergence-data ->
    let x-pos item 0 emergence-data
    let y-pos item 1 emergence-data
    let num item 2 emergence-data
    let g-type item 3 emergence-data
    create-mosquitoes num [
      setxy x-pos y-pos
      set gender one-of ["male" "female"]
      set genotype g-type
      set energy 70
      set age 0
      ifelse gender = "male" [
        set lifespan (3 + random 4) * 4 ;; 12-24 ticks (3-6 days)
      ] [
        set lifespan (8 + random 14) * 4 ;; 32-88 ticks (8-22 days)
      ]
      set state "seeking-mate"
      set search-radius 2
      set has-mated? false
      ifelse gender = "female" [
        set shape "bug"
        set size 1.5
      ] [
        set shape "circle"
        set size 0.8
      ]
      ifelse genotype = "wolbachia" [ set color green ] [ set color red ]
    ]
  ]
end

to-report count-wild-adults
  report count mosquitoes with [genotype = "wild"]
end

to-report count-wolbachia-adults
  report count mosquitoes with [genotype = "wolbachia"]
end

to-report count-wild-larvae
  report sum [wild-larvae] of breeding-sites
end

to-report count-wolbachia-larvae
  report sum [wolbachia-larvae] of breeding-sites
end
@#$#@#$#@
GRAPHICS-WINDOW
210
10
1030
830
-1
-1
4.0
1
10
1
1
1
0
1
1
1
-50
50
-50
50
0
0
1
ticks
30.0

BUTTON
10
10
85
43
NIL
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
90
10
165
43
NIL
go
T
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

BUTTON
10
50
165
83
Release Wolbachia
release-wolbachia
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
10
90
165
123
Add Construction Site
add-construction-site
NIL
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

SWITCH
10
130
165
163
monsoon-mode?
monsoon-mode?
1
1
-1000

CHOOSER
10
170
165
215
release-strategy
release-strategy
"centralized" "distributed"
0

SLIDER
10
220
165
253
temperature
temperature
20
35
27.0
1
1
°C
HORIZONTAL

PLOT
10
260
200
410
Population Dynamics
Time
Count
0.0
100.0
0.0
100.0
true
true
"" ""
PENS
"Wild" 1.0 0 -2674135 true "" "plot count-wild-adults"
"Wolbachia" 1.0 0 -10899396 true "" "plot count-wolbachia-adults"

MONITOR
10
415
100
460
Wild Adults
count-wild-adults
0
1
11

MONITOR
105
415
200
460
Wolbachia Adults
count-wolbachia-adults
0
1
11

@#$#@#$#@
## WHAT IS IT?

This model simulates Wolbachia-infected mosquito releases for Dengue control in urban Colombo, Sri Lanka.

## HOW IT WORKS

- **Wild mosquitoes** (red) can spread Dengue
- **Wolbachia mosquitoes** (green) cannot spread Dengue
- **Cytoplasmic Incompatibility**: When Wolbachia males mate with wild females, eggs are non-viable
- **Maternal Transmission**: Wolbachia females pass bacteria to all offspring

## HOW TO USE IT

1. Click **setup** to initialize
2. Click **go** to run simulation
3. Click **Release Wolbachia** to introduce Wolbachia mosquitoes
4. Toggle **monsoon-mode?** for rain effects
5. Use **release-strategy** to choose centralized or distributed release

## EXPERIMENTS

- **Experiment A**: Compare centralized vs distributed release
- **Experiment B**: Add construction site (super breeding site)
- **Experiment C**: Enable monsoon mode for wind/rain effects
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

circle
false
0
Circle -7500403 true true 0 0 300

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
