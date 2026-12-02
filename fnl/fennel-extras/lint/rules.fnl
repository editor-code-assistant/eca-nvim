(import-macros {: module : def : defn : defn-} :eca.nfnl.macros.aniseed)

(module fennel-extras.lint.rules)

(local core (require :eca.nfnl.core))
(local ast (require :fennel-extras.lint.rules.ast))
(local registry (require :fennel-extras.lint.rules.registry))
(local module-rule (require :fennel-extras.lint.rules.module))
(local spec-rule (require :fennel-extras.lint.rules.spec))
(local size-rule (require :fennel-extras.lint.rules.size))
(local form-chain-rule (require :fennel-extras.lint.rules.form-chain))
(local binding-rule (require :fennel-extras.lint.rules.binding))
(local executable (require :fennel-extras.lint.rules.executable))
(local enabled? registry.enabled?)

(defn defaults
  []
  (registry.defaults))

(defn- update-check-state
  [state import-info head policy]
  {:module-import state.module-import})

(defn- check-state-step
  [nodes index state policy recurse]
  (let [node (. nodes index)]
    (recurse nodes (+ index 1) (update-check-state state (ast.import-macros? node) (ast.list-head node) policy) policy)))

(defn- check-state
  [nodes index state policy]
  (if (> index (length nodes))
    state
    (check-state-step nodes index state policy check-state)))

(defn- append-all
  [target items]
  (each [_ value (ipairs (or items []))]
    (table.insert target value))
  target)

(defn- contains?
  [items target index]
  (and (<= index (length items))
       (or (= (. items index) target)
           (contains? items target (+ index 1)))))

(defn- evaluate-form
  [path form forms policy]
  (let [node     form.node
        head     (ast.list-head node)
        findings []]
    (when (enabled? policy "form-child-count")
      (spec-rule.form-child-count-finding findings path form policy node))
    (when (enabled? policy "child-count")
      (spec-rule.child-count-finding findings path form policy node))
    (when (and node (enabled? policy "module-import"))
      (module-rule.module-import-finding findings path form head node policy))
    findings))

(defn- append-form-findings
  [all path forms policy source]
  (each [_ form (ipairs forms)]
    (append-all all (evaluate-form path form forms policy)))
  all)

(defn- append-file-size-findings
  [findings path policy source]
  (if (enabled? policy "file-size")
    (size-rule.finding path policy source)
    findings))

(defn- fallback-form
  [path forms node]
  (let [head    (ast.list-head node)
        nearest (ast.nearest-form forms node)
        prefix  (if nearest nearest.form path)]
    {:form     (.. prefix " > " head "@" node.open.line ":" node.open.col)
     :line     node.open.line
     :col      node.open.col
     :end-line node.close.line
     :end-col  (+ node.close.col 1)
     :node     node}))

(defn- append-generalized-node-result
  [result path policy node form]
  (spec-rule.child-count-finding result path form policy node)
  result)

(defn- append-generalized-node
  [result path forms policy node]
  (if (ast.form-for-node forms node nil)
    result
    (append-generalized-node-result result path policy node (fallback-form path forms node))))

(defn- append-generalized-nodes
  [findings path forms policy nodes]
  (if (enabled? policy "child-count")
    (accumulate [result findings _ node (ipairs nodes)]
      (append-generalized-node result path forms policy node))
    findings))

(defn- append-generalized-child-count-findings
  [findings path forms policy source]
  (let [(nodes error) (executable.executable-nodes source)]
    (case error
      nil (append-generalized-nodes findings path forms policy nodes)
      _   findings)))

(defn- check-result
  [path forms policy source state]
  (let [findings (append-file-size-findings [] path policy source)
        findings (append-all findings (module-rule.required-form-finding path source policy))
        findings (append-form-findings findings path forms policy source)
        findings (append-generalized-child-count-findings findings path forms policy source)
        findings (append-all findings (binding-rule.findings path forms policy source "binding"))]
    (if (enabled? policy "form-chain")
      (append-all findings (form-chain-rule.findings path forms policy source "form-chain"))
      findings)))

(defn- instance-finding
  [finding instance]
  (let [with-instance (core.assoc finding :instance instance.index)]
    (if instance.value.description
      (core.assoc with-instance :description instance.value.description)
      with-instance)))

(defn- check-instance
  [path forms policy source instance]
  (let [instance-policy (registry.evaluator-policy policy instance.rule instance.value)
        state           (check-state (ast.root-forms source) 1 {:module-import false} instance-policy)
        result          (check-result path forms instance-policy source state)]
    (icollect [_ finding (ipairs result)]
      (when (registry.instance-applies-to? instance.rule instance.value finding policy.matcher)
        (instance-finding finding instance)))))

(defn- append-instance-findings
  [result path forms policy source instance]
  (each [_ finding (ipairs (check-instance path forms policy source instance))]
    (table.insert result finding))
  result)

(defn check
  [path forms policy source]
  (accumulate [result [] _ instance (ipairs (registry.instances policy))]
    (append-instance-findings result path forms policy source instance)))
