
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |app
  :entries $ {} $ :default
    {} (:description |) (:init-fn 'app.main/main!) (:mode :js) (:reload-fn 'app.main/reload!) (:target :browser)
      :feature-policy $ {}
      :modules $ [] |respo.calcit/ |respo-ui.calcit/ |phlox/ |calc-dsl/ |pointed-prompt/ |js-ffi/
      :type-slots $ {} $ :dispatch-op 'app.schema/Op
  :files $ {}
    'app.config $ %{} 'FileEntry
      :defs $ {}
        'dev? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def dev?
            = |dev $ .unwrap-or (get-env |mode) |release
          :examples $ []
          :schema $ quote Bool
        'site $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def site
            {} (:dev-ui |http://localhost:8100/main-fonts.css) (:release-ui |http://cdn.tiye.me/favored-fonts/main-fonts.css) (:cdn-url |http://cdn.tiye.me/axis/) (:title |Axis) (:icon |http://cdn.tiye.me/logo/quamolit.png) (:storage-key |axis)
          :examples $ []
          :schema $ quote $ Map Tag String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.config
    'app.container $ %{} 'FileEntry
      :defs $ {}
        'comp-axis $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-axis (options)
            let
                position $ options :position
              let[] (w h) (options :size)
                let[] (x0 x1) (options :x-range)
                  let[] (y0 y1) (options :y-range)
                    let
                        n $ options :n
                      container
                        {} $ :position position
                        path-graphics ([] 0 0)
                          []
                            PathOp :move-to $ [] 0 h
                            PathOp :line-style (hslx 0 0 50) 1 1
                            PathOp :line-to $ [] 0 0
                            PathOp :move-to $ [] 0 h
                            PathOp :line-to $ [] w h
                        create-list :container ({})
                          -> (options :funcs)
                            map-indexed $ fn (idx func)
                              phlox.core/child-pair idx $ let
                                  expr $ first func
                                  path $ -> (range n)
                                    map $ fn (idx)
                                      let
                                          x $ + x0 $ /
                                            * idx $ - x1 x0
                                            , n
                                          y $ match expr
                                            (:some expression)
                                              calc-expr expression $ {} $ |x x
                                            (:none) (raise "|Expected a function expression")
                                          mx $ * idx $ / w n
                                          my $ - h $ * h
                                            / (- y y0) (- y1 y0)
                                        [] mx my
                                path-graphics ([] 0 0)
                                  match (first path)
                                    (:none) ([])
                                    (:some start)
                                      concat
                                        [] (PathOp :move-to start)
                                          PathOp :line-style (hslx 0 0 100) 1 1
                                        -> path rest $ map $ fn (point) (PathOp :line-to point)
          :examples $ []
          :schema $ quote $ Fn app.schema/AxisOptions (-> phlox.schema/PhloxElement) (:features :io :js-ffi)
        'comp-container $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-container (store)
            let
                empty-map $ assert-type ({}) (Map phlox.schema/PhloxChildKey phlox.schema/PhloxPropValue)
                states $ match (get store :states)
                  (:some val)
                    match val
                      (Map m) m
                      _ empty-map
                  (:none) empty-map
                cursor $ assert-type ([]) (List phlox.schema/PhloxChildKey)
                default-state $ -> empty-map
                  assoc :position $ [] 100 100
                  assoc :edge $ [] 880 600
                  assoc :x0 -1
                  assoc :x1 4
                  assoc :y0 0
                  assoc :y1 1
                  assoc :n 100
                  assoc :funcs $ []
                state $ match (get states :data)
                  (:some stored)
                    match stored
                      (Map m) m
                      _ default-state
                  (:none) default-state
                viewport $ app.schema/decode-viewport state
              container
                {} $ :position $ [] -400 -300
                comp-axis $ app.schema/AxisOptions :position (:position viewport) :size
                  subtract-path (:edge viewport) (:position viewport)
                  , :x-range
                    [] (:x0 viewport) (:x1 viewport)
                    , :y-range
                      [] (:y0 viewport) (:y1 viewport)
                      , :n (:n viewport) :funcs $ map (typed-funcs state) typed-function-tree
                comp-controls cursor states state viewport
                comp-funcs cursor state
          :examples $ []
          :schema $ quote $ Fn (Map phlox.schema/PhloxChildKey phlox.schema/PhloxPropValue) (-> phlox.schema/PhloxElement) (:features :io :js-ffi :state)
        'comp-controls $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-controls (cursor states state viewport)
            let
                position-list $ :position viewport
                edge-list $ :edge viewport
              container ({})
                comp-drag-point (>> states :position)
                  {} (:position position-list) (:unit 1) (:title |[0,0])
                    :on-change $ fn (p d!)
                      hint-fn $ Fn phlox.schema/PhloxPropValue phlox.schema/PhloxDispatch (-> Unit) (:features :io :js-ffi :state)
                      d! cursor $ assoc state :position p
                      , &unit
                comp-drag-point (>> states :edge)
                  {} (:position edge-list) (:unit 1) (:title |edge)
                    :on-change $ fn (p d!)
                      hint-fn $ Fn phlox.schema/PhloxPropValue phlox.schema/PhloxDispatch (-> Unit) (:features :io :js-ffi :state)
                      d! cursor $ assoc state :edge p
                      , &unit
                comp-slider-point (>> states :x0)
                  {}
                    :value $ :x0 viewport
                    :unit 0.1
                    :position $ ->
                      []
                        .unwrap $ first position-list
                        .unwrap $ last edge-list
                      add-path $ [] 10 20
                    :on-change $ fn (v d!)
                      hint-fn $ Fn phlox.schema/PhloxPropValue phlox.schema/PhloxDispatch (-> Unit) (:features :io :js-ffi :state)
                      d! cursor $ assoc state :x0 v
                      , &unit
                comp-slider-point (>> states :x1)
                  {}
                    :value $ :x1 viewport
                    :unit 0.1
                    :position $ -> edge-list $ add-path ([] -20 20)
                    :on-change $ fn (v d!)
                      hint-fn $ Fn phlox.schema/PhloxPropValue phlox.schema/PhloxDispatch (-> Unit) (:features :io :js-ffi :state)
                      d! cursor $ assoc state :x1 v
                      , &unit
                comp-slider-point (>> states :y0)
                  {}
                    :value $ :y0 viewport
                    :unit 0.1
                    :position $ ->
                      []
                        .unwrap $ first position-list
                        .unwrap $ last edge-list
                      add-path $ [] -70 -10
                    :on-change $ fn (v d!)
                      hint-fn $ Fn phlox.schema/PhloxPropValue phlox.schema/PhloxDispatch (-> Unit) (:features :io :js-ffi :state)
                      d! cursor $ assoc state :y0 v
                      , &unit
                comp-slider-point (>> states :y1)
                  {}
                    :value $ :y1 viewport
                    :unit 0.1
                    :position $ add-path position-list $ [] -60 0
                    :on-change $ fn (v d!)
                      hint-fn $ Fn phlox.schema/PhloxPropValue phlox.schema/PhloxDispatch (-> Unit) (:features :io :js-ffi :state)
                      d! cursor $ assoc state :y1 v
                      , &unit
                comp-slider (>> states :n)
                  {}
                    :value $ :n viewport
                    :unit 0.5
                    :round? true
                    :position $ [] 80 40
                    :min 2
                    :title |n
                    :on-change $ fn (v d!)
                      hint-fn $ Fn phlox.schema/PhloxPropValue phlox.schema/PhloxDispatch (-> Unit) (:features :io :js-ffi :state)
                      d! cursor $ assoc state :n v
                      , &unit
          :examples $ []
          :schema $ quote $ Fn (List phlox.schema/PhloxChildKey) (Map phlox.schema/PhloxChildKey phlox.schema/PhloxPropValue) (Map phlox.schema/PhloxChildKey phlox.schema/PhloxPropValue) app.schema/AxisViewport (-> phlox.schema/PhloxElement) (:features :io :js-ffi :state)
        'comp-funcs $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-funcs (cursor state)
            let
                funcs $ typed-funcs state
              container
                {} $ :position $ [] 220 20
                create-list :container ({})
                  -> funcs $ map-indexed $ fn (idx func)
                    phlox.core/child-pair idx $ container ({})
                      rect
                        {}
                          :position $ [] 0 $ + 0 (* idx 24)
                          :size $ [] 200 20
                          :fill $ hslx 0 0 40
                          :alpha 0.8
                          :on $ {} $ :click
                            fn (e d!)
                              hint-fn $ Fn phlox.schema/PhloxPropValue phlox.schema/PhloxDispatch (-> Unit) (:features :io :js-ffi :state)
                              request-text! e
                                {}
                                  :initial $ decode-map-as
                                    .unwrap-or (get func :code) |
                                    , String
                                  :style $ {} $ :font-family ui/font-code
                                fn (code)
                                  hint-fn $ Fn String $ -> Unit
                                  if (blank? code)
                                    d! cursor $ assoc state :funcs $ map
                                      concat
                                        slice funcs 0 $ Some idx
                                        slice funcs $ inc idx
                                      , func->prop
                                    d! cursor $ assoc state :funcs $ assoc (map funcs func->prop) idx (make-func-prop code)
                                  , &unit
                        text $ {}
                          :position $ [] 10 2
                          :text $ decode-map-as
                            .unwrap-or (get func :code) |
                            , String
                          :style $ {}
                            :fill $ hslx 0 0 80
                            :font-family ui/font-code
                            :font-size 12
                comp-button $ {} (:text |Add)
                  :position $ [] 0 $ * 24 (.len funcs)
                  :on-pointertap $ fn (e d!)
                    hint-fn $ Fn phlox.schema/PhloxPropValue phlox.schema/PhloxDispatch (-> Unit) (:features :io :js-ffi :state)
                    js/console.log |event e
                    request-text! e
                      {} (:placeholder "|An expression")
                        :style $ {} $ :font-family ui/font-code
                      fn (code)
                        hint-fn $ Fn String $ -> Unit
                        when-not (blank? code)
                          d! cursor $ assoc state :funcs $ conj (map funcs func->prop) (make-func-prop code)
                        , &unit
          :examples $ []
          :schema $ quote $ Fn (List phlox.schema/PhloxChildKey) (Map phlox.schema/PhloxChildKey phlox.schema/PhloxPropValue) (-> phlox.schema/PhloxElement) (:features :js-ffi :state)
        'expr->prop $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn expr->prop (expr)
            match expr
              (String s) s
              (List xs) (map xs expr->prop)
          :examples $ []
          :schema $ quote $ Fn calc-dsl.core/Expr (-> phlox.schema/PhloxPropValue)
        'func->prop $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn func->prop (func)
            let
                code $ decode-map-as
                  .unwrap-or (get func :code) |
                  , String
                tree $ map (typed-function-tree func) expr->prop
                empty-map $ assert-type ({}) (Map phlox.schema/PhloxChildKey phlox.schema/PhloxPropValue)
              -> empty-map (assoc :code code) (assoc :tree tree)
          :examples $ []
          :schema $ quote $ Fn (Map Tag app.schema/SavedFunctionField)
            -> $ Map phlox.schema/PhloxChildKey phlox.schema/PhloxPropValue
        'make-func-prop $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn make-func-prop (code)
            let
                tree $ map (parse-function-code code) expr->prop
                empty-map $ assert-type ({}) (Map phlox.schema/PhloxChildKey phlox.schema/PhloxPropValue)
              -> empty-map (assoc :code code) (assoc :tree tree)
          :examples $ []
          :schema $ quote $ Fn String
            -> $ Map phlox.schema/PhloxChildKey phlox.schema/PhloxPropValue
        'parse-function-code $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn parse-function-code (code)
            match (.parse-cirru-list code)
              (:ok tree)
                decode-map-as tree $ List calc-dsl.core/Expr
              (:err message) (raise message)
          :examples $ []
          :schema $ quote $ Fn String
            -> $ List calc-dsl.core/Expr
        'square $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn square (x) (* x x)
          :examples $ []
          :schema $ quote $ Fn Number (-> Number)
        'typed-funcs $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn typed-funcs (state)
            match (get state :funcs)
              (:some raw-funcs)
                decode-map-as raw-funcs $ List $ Map Tag app.schema/SavedFunctionField
              (:none) ([])
          :examples $ []
          :schema $ quote $ Fn (Map phlox.schema/PhloxChildKey V)
            -> $ List $ Map Tag app.schema/SavedFunctionField
            :generics V
            :features :js-ffi
          :tests $ [] $ %{} 'TestEntry (:name |preserves-legacy-and-current-formula-rows)
            :code $ quote $ let
                rows $ []
                  {} (:code "|+ x 1")
                    :tree $ cirru-quote $
                      + x 1
                  {} (:code "|* x 2")
                    :tree $ parse-function-code "|* x 2"
                decoded $ typed-funcs $ {} (:funcs rows)
              assert= rows decoded
              assert= (parse-function-code "|+ x 1")
                typed-function-tree $ .unwrap $ first decoded
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.container
          :require
            phlox.core :refer $ defcomp hslx >> rect circle text container path-graphics create-list
            phlox.schema :refer $ PathOp
            phlox.comp.drag-point :refer $ comp-drag-point
            phlox.comp.button :refer $ comp-button
            phlox.comp.slider :refer $ comp-slider comp-slider-point
            app.math :refer $ subtract-path add-path
            respo-ui.core :as ui
            phlox.input :refer $ request-text!
            calc-dsl.core :refer $ calc-expr
            app.schema :refer $ typed-function-tree
    'app.main $ %{} 'FileEntry
      :defs $ {}
        '*store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *store schema/store
          :examples $ []
          :schema $ quote $ Ref (Map phlox.schema/PhloxChildKey phlox.schema/PhloxPropValue)
        'apply-op! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn apply-op! (operation)
            when
              and dev? $ match operation
                (:states _ _) false
                _ true
              println |dispatch! operation
            let
                op-id $ decode-map-as (shortid/generate) 'String
                op-time $ decode-map-as (js/Date.now) 'Number
              reset! *store $ updater @*store operation op-id op-time
              render-app!
            , &unit
          :examples $ []
          :schema $ quote $ Fn schema/Op (-> Unit) (:features :io :js-ffi :state)
        'dispatch! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dispatch! (op)
            match op
              (:states cursor data-opt)
                match data-opt
                  (:some data)
                    apply-op! $ app.schema/Op :states cursor data
                  (:none) &unit
              (:op op-tag data-opt)
                match op-tag
                  :hydrate-storage $ match data-opt
                    (:some data)
                      match data
                        (Map m)
                          apply-op! $ app.schema/Op :hydrate-storage m
                        _ $ do (eprintln "|invalid hydrate-storage" data) &unit
                    (:none) &unit
                  _ $ do (eprintln "|unknown op" op) &unit
          :examples $ []
          :schema $ quote $ Fn phlox.schema/PhloxOp (-> Unit) (:features :io :js-ffi :state)
        'edn->prop $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn edn->prop (v)
            match v
              (:nil) None
              (:bool b) b
              (:number n) n
              (:string s) s
              (:tag t) (to-tag t)
              (:symbol s) s
              (:list xs) (map xs edn->prop)
              (:set xs)
                map (.to-list xs) edn->prop
              (:map m) (edn->prop-map m)
          :examples $ []
          :schema $ quote $ Fn EdnValue (-> phlox.schema/PhloxPropValue)
        'edn->prop-map $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn edn->prop-map (m)
            let
                init $ assert-type ({}) (Map phlox.schema/PhloxChildKey phlox.schema/PhloxPropValue)
              foldl (.to-list m) init $ fn (acc pair)
                let[] (k v) pair $ let
                    prop-v $ edn->prop v
                  match k
                    (:bool b) (assoc acc b prop-v)
                    (:number n) (assoc acc n prop-v)
                    (:string s) (assoc acc s prop-v)
                    (:tag t)
                      assoc acc (to-tag t) prop-v
                    (:symbol s) (assoc acc s prop-v)
                    _ acc
          :examples $ []
          :schema $ quote $ Fn (Map EdnValue EdnValue)
            -> $ Map phlox.schema/PhloxChildKey phlox.schema/PhloxPropValue
        'global-fonts $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn global-fonts ()
            js-cast
              js/Promise.all $ calcit.js/js-array
                phlox.core/ffi-load-font $ calcit.js/new FontFaceObserver "|Josefin Sans"
                phlox.core/ffi-load-font $ calcit.js/new FontFaceObserver |Hind
              , 'phlox.core/PromiseHost
          :examples $ []
          :schema $ quote $ Fn (-> phlox.core/PromiseHost) (:features :js-ffi)
        'main! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main! () (; js/console.log PIXI)
            let
                storage $ browser/window-local-storage
                raw $ storage .get-item |axis
              when (js-present? raw)
                match
                  edn:parse $ ffi/expect-string |axis.storage raw
                  (:ok parsed)
                    match parsed
                      (:map m)
                        apply-op! $ app.schema/Op :hydrate-storage $ edn->prop-map m
                      _ &unit
                  (:err _) &unit
            -> (global-fonts)
              phlox.core/ffi-then $ fn (e) (render-app!)
            browser/add-event-listener! |beforeunload $ fn (e) (persist-store! e)
            println "|App Started"
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'persist-store! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn persist-store! (e)
            let
                storage $ browser/window-local-storage
              storage .set-item! |axis $ format-cirru-edn @*store
          :examples $ []
          :schema $ quote $ Fn browser/EventHost (-> Unit) (:features :js-ffi :state)
        'reload! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reload! ()
            if (js-nullish? build-errors)
              do (println "|Code updated.") (clear-phlox-caches!)
                render! (comp-container @*store) dispatch! $ {} $ :swap? true
                let
                    hud-ok! $ js-cast hud! $ Fn String String (-> Unit)
                  hud-ok! |ok~ |Ok
              let
                  hud-err! $ js-cast hud! $ Fn String (JsNullish JsObject) (-> Unit)
                hud-err! |error build-errors
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'render-app! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-app! ()
            render! (comp-container @*store) dispatch! $ {}
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.main
          :require (|pixi.js :as PIXI) (|shortid :as shortid)
            phlox.core :refer $ render! clear-phlox-caches!
            app.container :refer $ comp-container
            app.schema :as schema
            app.config :refer $ dev?
            app.updater :refer $ updater
            |fontfaceobserver-es :default FontFaceObserver
            app.config :as config
            |./calcit.build-errors :default build-errors
            |bottom-tip :default hud!
            js-ffi.browser :as browser
            js-ffi.contract :as ffi
    'app.math $ %{} 'FileEntry
      :defs $ {}
        'add-path $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn add-path (p0 p1)
            let[] (a b) p0 $ let[] (x y) p1 $ [] (+ a x) (+ b y)
          :examples $ []
          :schema $ quote $ Fn (List Number) (List Number)
            -> $ List Number
        'subtract-path $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn subtract-path (p0 p1)
            let[] (a b) p0 $ let[] (x y) p1 $ [] (- a x) (- b y)
          :examples $ []
          :schema $ quote $ Fn (List Number) (List Number)
            -> $ List Number
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.math
    'app.schema $ %{} 'FileEntry
      :defs $ {}
        'AxisOptions $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct AxisOptions
            :position $ List Number
            :size $ List Number
            :x-range $ List Number
            :y-range $ List Number
            :n Number
            :funcs $ List $ List calc-dsl.core/Expr
          :examples $ []
          :schema $ quote StructDef
        'AxisViewport $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct AxisViewport
            :position $ List Number
            :edge $ List Number
            :x0 Number
            :x1 Number
            :y0 Number
            :y1 Number
            :n Number
          :examples $ []
          :schema $ quote StructDef
        'Op $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum Op
            :states (List phlox.schema/PhloxChildKey) phlox.schema/PhloxPropValue
            :hydrate-storage $ Map phlox.schema/PhloxChildKey phlox.schema/PhloxPropValue
          :examples $ []
          :schema $ quote EnumDef
        'SavedFunctionField $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion SavedFunctionField String SavedFunctionTree
          :examples $ []
          :schema $ quote UnionDef
        'SavedFunctionTree $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion SavedFunctionTree CirruQuote (List calc-dsl.core/Expr)
          :examples $ []
          :schema $ quote UnionDef
        'decode-viewport $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-viewport (state)
            decode-map-as
              select-keys state $ [] :position :edge :x0 :x1 :y0 :y1 :n
              , AxisViewport
          :examples $ []
          :schema $ quote $ Fn (Map phlox.schema/PhloxChildKey V) (-> AxisViewport) (:generics V)
        'store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def store
            {} (:tab :drafts) (:x 0)
              :states $ {}
          :examples $ []
          :schema $ quote $ Map phlox.schema/PhloxChildKey phlox.schema/PhloxPropValue
        'typed-function-tree $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn typed-function-tree (func)
            match (get func :tree)
              (:some raw-tree)
                match (decode-map-as raw-tree SavedFunctionTree)
                  (CirruQuote saved)
                    match (.to-list saved)
                      (:some tree)
                        decode-map-as tree $ List calc-dsl.core/Expr
                      (:none)
                        raise "|Expected a list-root CirruQuote for function tree"
                  (List tree) tree
              (:none) ([])
          :examples $ []
          :schema $ quote $ Fn (Map Tag V)
            -> $ List calc-dsl.core/Expr
            :generics V
          :tests $ []
            %{} 'TestEntry (:name |preserves-list-and-empty-values)
              :code $ quote $ let
                  rows $ [] $ [] |:key ||pipe "|中文"
                assert= rows $ typed-function-tree $ {} (:tree rows)
                assert= ([])
                  typed-function-tree $ {} $ :tree ([])
                assert= ([])
                  typed-function-tree $ {}
                assert= ([])
                  typed-function-tree $ {} $ :tree
                    cirru-quote $
              :tags $ #{} :saved-tree :unit
            %{} 'TestEntry (:name |rejects-leaf-roots)
              :code $ quote $ assert= "|Expected a list-root CirruQuote for function tree"
                try
                  do
                    typed-function-tree $ {} $ :tree (cirru-quote token)
                    , |unexpected-success
                  fn (message)
                    hint-fn $ Fn String $ -> String
                    , message
              :tags $ #{} :saved-tree :unit
            %{} 'TestEntry (:name |rejects-non-text-leaf)
              :code $ quote $ assert= true
                try
                  do
                    typed-function-tree $ {} $ :tree
                      [] $ [] |+ 1
                    , false
                  fn (message)
                    hint-fn $ Fn String $ -> Bool
                    .includes? message |decode-map-as
              :tags $ #{} :saved-tree :unit
            %{} 'TestEntry (:name |preserves-stored-tree-and-roundtrip)
              :code $ quote $ match (.parse-cirru "|+ x (* x x)")
                (:ok tree)
                  let
                      stored $ {} (:code "|+ x 999") (:tree tree)
                      restored $ parse-cirru-edn-as (format-cirru-edn stored) (Map Tag SavedFunctionField)
                      expected $ [] $ [] |+ |x ([] |* |x |x)
                    assert= expected $ typed-function-tree stored
                    assert= expected $ typed-function-tree restored
                    assert-type (typed-function-tree restored) (List calc-dsl.core/Expr)
                (:err message) (raise message)
              :tags $ #{} :saved-tree :unit
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.schema
    'app.updater $ %{} 'FileEntry
      :defs $ {} $ 'updater
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defn updater (store op op-id op-time)
            match op
              (:states cursor data) (update-states store cursor data)
              (:hydrate-storage data) data
          :examples $ []
          :schema $ quote $ Fn (Map phlox.schema/PhloxChildKey phlox.schema/PhloxPropValue) app.schema/Op String Number
            -> $ Map phlox.schema/PhloxChildKey phlox.schema/PhloxPropValue
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater
          :require $ phlox.cursor :refer $ update-states
