(import-macros {: module : def : defn : defn-} :eca.nfnl.macros.aniseed)
(import-macros {: cond} :fennel-extras.macros)

(module fennel-extras.config)

(local core (require :eca.nfnl.core))
(local reader (require :fennel-extras.reader))
(local parse (require :fennel-extras.config.parse))
(local lint-config (require :fennel-extras.config.lint))
(local format-config (require :fennel-extras.config.format))
(local find-config (require :fennel-extras.config.find))

(defn parse-string
  [text]
  (parse.parse-string text))

(defn- array-of-strings-step
  [value index]
  (case (. value index)
    nil true
    _   (case (type (. value index))
          :string (array-of-strings-step value (+ index 1))
          _       false)))

(defn- array-of-strings?
  [value]
  (case (type value)
    :table (array-of-strings-step value 1)
    _      false))

(defn- integer?
  [value]
  (case (type value)
    :number (= value (math.floor value))
    _       false))

(defn- valid-index?
  [index]
  (case index
    nil true
    _   (case (integer? index)
          true (>= index 0)
          _    false)))

(defn- valid-rule-values?
  [rule]
  (let [kind  (. rule 1)
        value (. rule 2)
        index (. rule 3)]
    (case kind
      :block (and (integer? value) (>= value 0) (= index nil))
      :inner (and (= value 0) (valid-index? index))
      _      false)))

(defn- valid-rule?
  [rule]
  (and (= (type rule) :table) (= (type (. rule 1)) :string)
       (valid-rule-values? rule)))

(defn- valid-rule-list-step
  [value index]
  (case (> index (length value))
    true true
    _    (case (valid-rule? (. value index))
           true (valid-rule-list-step value (+ index 1))
           _    false)))

(defn- valid-rule-list?
  [value]
  (case (type value)
    :table (valid-rule-list-step value 1)
    _      false))

(defn- rule-map-error-step
  [value prefix name]
  (let [(next-name rule) (next value name)]
    (when next-name
      (case (valid-rule-list? rule)
        true (rule-map-error-step value prefix next-name)
        _    {:message (.. prefix next-name ": invalid indentation rule")}))))

(defn- rule-map-error
  [value prefix]
  (if (= (type value) :table)
    (rule-map-error-step value prefix nil)
    {:message (.. prefix ": invalid indentation rule")}))

(defn- extensions-step
  [value index]
  (case (> index (length value))
    true true
    _    (case (and (= (type (. value index)) :string)
                    (= (string.sub (. value index) 1 1) "."))
           true (extensions-step value (+ index 1))
           _    false)))

(defn- extensions?
  [value]
  (and (= (type value) :table)
       (> (length value) 0)
       (extensions-step value 1)))

(defn- lint-error-if-present
  [lint]
  (and lint (lint-config.lint-error lint)))

(defn- configuration-error-with-lint
  [failure lint]
  (or failure (lint-error-if-present lint) nil))

(defn- configuration-error
  [tbl]
  (let [format-error (and (. tbl :format)
                          (format-config.validate (. tbl :format) false false false))
        lint-error   (configuration-error-with-lint format-error (. tbl :lint))]
    (case lint-error
      nil (case (. tbl :design)
            nil nil
            _   (lint-config.design-error (. tbl :design)))
      _   lint-error)))

(defn- workspace-key-candidate-fallback?
  [candidate name]
  (case candidate
    nil true
    _   (< (tostring name) (tostring candidate))))

(defn- workspace-key-candidate?
  [allowed candidate name]
  (case (. allowed name)
    true false
    _    (workspace-key-candidate-fallback? candidate name)))

(defn- workspace-key
  [workspace]
  (let [allowed {:paths true :exclude true :extensions true :dotfiles true :symlinks true :config true}]
    (accumulate [candidate nil name _ (pairs workspace)]
      (if (workspace-key-candidate? allowed candidate name) name candidate))))

(defn- workspace-key-error
  [workspace]
  (let [key (and (= (type workspace) :table) (workspace-key workspace))]
    (when key
      {:message (.. "unknown workspace key: " key)})))

(defn- workspace-error-message
  [message]
  {:message message})

(defn- boolean?
  [value]
  (case value
    true  true
    false true
    _     false))

(defn- invalid-optional-boolean?
  [workspace key]
  (and workspace (not= (. workspace key) nil) (not (boolean? (. workspace key)))))

(defn- workspace-type-error
  [workspace required table?]
  (case required true (and (not table?) (workspace-error-message "workspace must be a table")) _ (and (not= workspace nil) (not table?) (workspace-error-message "workspace must be a table"))))

(defn- workspace-paths-error
  [workspace table? required?]
  (and table? required? (= workspace.paths nil) (workspace-error-message "missing workspace.paths")))

(defn- workspace-array-error
  [workspace key message]
  (and workspace (not= (. workspace key) nil) (not (array-of-strings? (. workspace key))) (workspace-error-message message)))

(defn- workspace-extensions-error
  [workspace]
  (and workspace (not= workspace.extensions nil) (not (extensions? workspace.extensions)) (workspace-error-message "workspace.extensions must be a non-empty list of strings starting with \".\"")))

(defn- workspace-boolean-error
  [workspace key]
  (and (invalid-optional-boolean? workspace key) (workspace-error-message (.. "workspace." (tostring key) " must be a boolean"))))

(defn- validate-workspace-value
  [workspace require-workspace? require-paths?]
  (let [table? (= (type workspace) :table)]
    (or (workspace-type-error workspace require-workspace? table?)
        (or (workspace-key-error workspace)
            (or (workspace-paths-error workspace table? require-paths?)
                (or (workspace-array-error workspace :paths "workspace.paths must be an array of strings")
                    (or (workspace-array-error workspace :exclude "workspace.exclude must be an array of strings")
                        (or (workspace-extensions-error workspace)
                            (or (workspace-boolean-error workspace :dotfiles)
                                (or (workspace-boolean-error workspace :symlinks)
                                    (workspace-boolean-error workspace :config)))))))))))

(defn- workspace-error
  [tbl]
  (validate-workspace-value (. tbl :workspace) false false))

(defn validate-workspace
  [workspace require-paths?]
  (or (validate-workspace-value workspace true require-paths?) nil))

(defn- validation-result
  [tbl failure]
  (if failure
    (values nil failure)
    tbl))

(defn- validation-failure
  [tbl]
  (or (configuration-error tbl)
      (workspace-error tbl)))

(defn- valid-table
  [tbl]
  (validation-result tbl (validation-failure tbl)))

(defn- unknown-config-key
  [tbl]
  (let [allowed {:workspace true :format true :lint true :design true}]
    (accumulate [candidate nil key _ (pairs tbl)]
      (if (workspace-key-candidate? allowed candidate key) key candidate))))

(defn- unknown-config-error
  [tbl]
  (let [key (unknown-config-key tbl)]
    (when key
      {:message (.. "unknown configuration key: " key)})))

(defn- validate-table-result
  [tbl failure]
  (if failure
    (values nil failure)
    (valid-table tbl)))

(defn- validate-canonical-table
  [tbl]
  (validate-table-result tbl (unknown-config-error tbl)))

(defn- validate-format-fragment
  [tbl]
  (let [failure (format-config.validate-fragment tbl)]
    (validation-result tbl failure)))

(defn- canonical-config?
  [tbl]
  (or (not= (rawget tbl :workspace) nil)
      (or (not= (rawget tbl :format) nil)
          (or (not= (rawget tbl :lint) nil)
              (not= (rawget tbl :design) nil)))))

(defn validate
  [tbl]
  (case (type tbl)
    :table (case (canonical-config? tbl)
             true (validate-canonical-table tbl)
             _    (validate-format-fragment tbl))
    _      (values nil {:message "configuration must be a table"})))

(defn- append-canonical-exclusion
  [result rule index exclusion]
  (core.assoc result (+ (length result) 1) (core.merge exclusion {:rule rule :instance index})))

(defn- append-canonical-instance-exclusions-step
  [result rule index exclusions exclusion-index]
  (let [exclusion (. exclusions exclusion-index)]
    (if (= exclusion nil)
      result
      (append-canonical-instance-exclusions-step
        (append-canonical-exclusion result rule index exclusion)
        rule index exclusions (+ exclusion-index 1)))))

(defn- append-canonical-instance-exclusions
  [result rule index instance]
  (append-canonical-instance-exclusions-step result rule index (or instance.exclusions []) 1))

(defn- append-canonical-rule-exclusions-step
  [result rule instances instance-index]
  (let [instance (. instances instance-index)]
    (if (= instance nil)
      result
      (append-canonical-rule-exclusions-step
        (append-canonical-instance-exclusions result rule instance-index instance)
        rule instances (+ instance-index 1)))))

(defn- append-canonical-rule-exclusions
  [result rule instances]
  (append-canonical-rule-exclusions-step result rule (or instances []) 1))

(defn- append-canonical-rule-exclusions-pair
  [result pair]
  (append-canonical-rule-exclusions result (. pair 1) (. pair 2)))

(defn- canonical-exclusions
  [rules]
  (core.reduce append-canonical-rule-exclusions-pair [] (core.kv-pairs rules)))

(defn- normalize-lint-rules
  [rules]
  (let [normalized (if (and (. rules "form-child-count")
                            (. rules "child-count"))
                     (core.assoc rules "form-child-count" nil)
                     rules)]
    normalized))

(defn- valid-lint-policy-result
  [cfg rules design]
  (let [normalized (normalize-lint-rules rules)]
    {:rules      normalized
     :design     (and cfg.design {:rules design})
     :exclusions (canonical-exclusions normalized)}))

(defn- merge-design-rules
  [rules design]
  (accumulate [result (core.merge rules) rule instances (pairs (or design {}))]
    (if (= (. result rule) nil) (core.assoc result rule instances) result)))

(defn- valid-lint-policy
  [cfg]
  (let [rules  (core.merge (or (and cfg.lint cfg.lint.rules) {}))
        design (and cfg.design cfg.design.rules)]
    (valid-lint-policy-result cfg (merge-design-rules rules design) design)))

(defn- lint-policy-valid
  [valid]
  (if (and (= valid.lint nil) (= valid.design nil))
    (values nil {:message "missing lint or design"})
    (valid-lint-policy valid)))

(defn lint-policy
  [cfg]
  (let [(valid error) (validate cfg)]
    (if error
      (values nil error)
      (lint-policy-valid valid))))

(defn find
  [start-dir]
  (find-config.find start-dir))

(defn- parse-loaded-text
  [text]
  (let [(ok parsed-or-error) (pcall (fn [] (parse-string text)))]
    (if (not ok)
      (values nil parsed-or-error)
      (validate parsed-or-error))))

(defn- read-file-text
  [file]
  (let [text (file:read "*a")]
    (file:close)
    text))

(defn load
  [path]
  (let [file (io.open path :r)]
    (if (not file)
      (values nil {:message (.. "could not read config file: " path)})
      (parse-loaded-text (read-file-text file)))))
