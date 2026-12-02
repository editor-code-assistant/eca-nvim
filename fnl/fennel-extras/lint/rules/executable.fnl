(import-macros {: module : def : defn : defn-} :eca.nfnl.macros.aniseed)

(module fennel-extras.lint.rules.executable)

(local reader (require :fennel-extras.reader))
(local ast (require :fennel-extras.lint.rules.ast))

(defn- previous-node
  [node index]
  (when index
    (. node.children index)))

(defn- mutation-mode-for-prefix
  [prefix mode]
  (case prefix
    "'" :quoted
    "`" (+ mode 1)
    "," (math.max 0 (- mode 1))
    _   (if (= mode :quoted) :quoted mode)))

(defn- quote-mode-for-child
  [node index mode]
  (case (ast.list-head node)
    "quote" (case (= (. (ast.meaningful-children node) 2) (. node.children index))
              true :quoted
              _    mode)
    _       mode))

(defn- mutation-mode-for-child
  [node index mode]
  (let [previous-index (ast.previous-meaningful-index node.children index)
        previous       (previous-node node previous-index)]
    (case previous
      nil (quote-mode-for-child node index mode)
      _   (case previous.kind
            :prefix (mutation-mode-for-prefix previous.text (mutation-mode-for-child node previous-index mode))
            _       (quote-mode-for-child node index mode)))))

(defn- traversable-container?
  [node mode]
  (case node
    nil false
    _   (case mode
          :quoted false
          _       (case node.kind
                    :list     true
                    :sequence true
                    :table    true
                    _         false))))

(defn- collect-executable-nodes
  [node result mode]
  (when (and (= mode 0) (= node.kind :list) (ast.list-head node))
    (table.insert result node))
  (each [index child (ipairs (or node.children []))]
    (when (traversable-container? child (mutation-mode-for-child node index mode))
      (collect-executable-nodes child result (mutation-mode-for-child node index mode))))
  result)

(defn- collect-root-executable-child
  [root result index child]
  (when (traversable-container? child (mutation-mode-for-child root index 0))
    (collect-executable-nodes child result (mutation-mode-for-child root index 0))))

(defn- executable-nodes-from-root
  [root]
  (let [result []]
    (each [index child (ipairs root.children)]
      (collect-root-executable-child root result index child))
    result))

(defn executable-nodes
  [source]
  (let [(root error) (reader.parse source)]
    (if root
      (executable-nodes-from-root root)
      (values nil error))))
