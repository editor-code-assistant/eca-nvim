-- [nfnl] fnl/spec/fennel-extras/canonical_lint_contract_spec.fnl
local config = require("fennel-extras.config")
local registry = require("fennel-extras.lint.rules.registry")
local function validation(value)
  local ok, result, error = pcall(config.validate, value)
  return {ok = (ok and result), value = result, error = error}
end
local function error_message(result)
  local error = result.error
  if ("table" == type(error)) then
    return error.message
  else
    return error
  end
end
local canonical_rule = {lint = {rules = {["module-import"] = {{severity = "error", ["applies-to"] = {files = {"^spec/"}, forms = {"require"}, modules = {"plenary.busted"}}, options = {mode = "forbid"}, exclusions = {{path = "^fennel-extras/macros/test[.]fnlm$"}}}}}}}
local function _2_()
  local function _3_()
    local result = validation(canonical_rule)
    local assert_28_auto = require("luassert")
    local value_29_auto = (result.ok and (nil ~= result.value))
    assert_28_auto.is_truthy(value_29_auto, "(and (. result \"ok\") (not= nil (. result \"value\")))")
    return true
  end
  require("plenary.busted").it("rule instances with files, forms, and modules validate", _3_)
  local function _4_()
    local result = validation({lint = {rules = {["module-import"] = {{severity = "error", ["applies-to"] = {contexts = {"spec"}}, options = {mode = "forbid", modules = {"plenary.busted"}}, exclusions = {{path = "^fennel-extras/macros/test[.]fnlm$"}}}}}}})
    local assert_28_auto = require("luassert")
    local value_29_auto = (not result.ok and (nil == result.value) and ("unknown applies-to key: contexts" == error_message(result)))
    assert_28_auto.is_truthy(value_29_auto, "(and (not (. result \"ok\")) (= nil (. result \"value\")) (= \"unknown applies-to key: contexts\" (error-message result)))")
    return true
  end
  return require("plenary.busted").it("contexts is rejected as an unknown applies-to key", _4_)
end
require("plenary.busted").describe("canonical-applies-to-contract", _2_)
local function _5_()
  local function _6_()
    local result = validation({lint = {["spec-files"] = {"^spec/"}, rules = {}}})
    local assert_28_auto = require("luassert")
    local value_29_auto = (not result.ok and (nil == result.value) and ("unknown lint key: spec-files" == error_message(result)))
    assert_28_auto.is_truthy(value_29_auto, "(and (not (. result \"ok\")) (= nil (. result \"value\")) (= \"unknown lint key: spec-files\" (error-message result)))")
    return true
  end
  require("plenary.busted").it("top-level lint spec-files is absent from the canonical contract", _6_)
  local function _7_()
    local result = validation(canonical_rule)
    local value = result.value
    local assert_28_auto = require("luassert")
    local value_29_auto = (result.ok and value and (nil == value.lint["spec-files"]) and vim.deep_equal({"^spec/"}, value.lint.rules["module-import"][1]["applies-to"].files))
    assert_28_auto.is_truthy(value_29_auto, "(and (. result \"ok\") value (= nil (. value \"lint\" \"spec-files\")) (vim.deep_equal [\"^spec/\"] (. value \"lint\" \"rules\" \"module-import\" 1 \"applies-to\" \"files\")))")
    return true
  end
  return require("plenary.busted").it("spec-only behavior uses explicit file regexes", _7_)
end
require("plenary.busted").describe("canonical-spec-file-contract", _5_)
local function _8_()
  local function _9_()
    local result = validation({lint = {rules = {["module-import"] = {{severity = "error", ["applies-to"] = {files = {"^spec/"}, modules = {"plenary.busted", "luassert"}}, options = {mode = "forbid"}, exclusions = {}}, {severity = "error", ["applies-to"] = {modules = "eca.nfnl.core"}, options = {mode = "require", binding = "core"}, exclusions = {}}}, ["required-form"] = {{severity = "error", ["applies-to"] = {files = {"^spec/"}, forms = {"module"}}, options = {}, exclusions = {}}}, ["form-child-count"] = {{severity = "error", ["applies-to"] = {forms = {"testing"}}, options = {children = {"is"}, ["max-count"] = 1}, exclusions = {}}}}}})
    local assert_28_auto = require("luassert")
    local value_29_auto = (result.ok and result.value)
    assert_28_auto.is_truthy(value_29_auto, "(and (. result \"ok\") (. result \"value\"))")
    return true
  end
  require("plenary.busted").it("generic rules and form-child-count validate", _9_)
  local function _10_()
    local result = validation({lint = {rules = {["module-import"] = {{severity = "error", ["applies-to"] = {modules = "eca.nfnl.core"}, options = {mode = "require", binding = "core"}, exclusions = {}}}}}})
    local assert_28_auto = require("luassert")
    local value_29_auto = (result.ok and ("require" == result.value.lint.rules["module-import"][1].options.mode) and ("core" == result.value.lint.rules["module-import"][1].options.binding))
    assert_28_auto.is_truthy(value_29_auto, "(and (. result \"ok\") (= \"require\" (. result \"value\" \"lint\" \"rules\" \"module-import\" 1 \"options\" \"mode\")) (= \"core\" (. result \"value\" \"lint\" \"rules\" \"module-import\" 1 \"options\" \"binding\")))")
    return true
  end
  return require("plenary.busted").it("the module-import require instance preserves mode and binding", _10_)
end
require("plenary.busted").describe("generic-rule-contract", _8_)
local function _11_()
  local function _12_()
    local result = validation({lint = {rules = {["module-import"] = {{severity = "error", ["applies-to"] = {forms = {"require"}, modules = {"plenary.busted"}}, options = {mode = "forbid"}, exclusions = {{path = "^spec/"}}}}}}})
    local assert_28_auto = require("luassert")
    local value_29_auto = (result.ok and vim.deep_equal({"require"}, result.value.lint.rules["module-import"][1]["applies-to"].forms) and vim.deep_equal({"plenary.busted"}, result.value.lint.rules["module-import"][1]["applies-to"].modules) and (nil == result.value.lint.rules["module-import"][1].options.forms) and (nil == result.value.lint.rules["module-import"][1].options.modules))
    assert_28_auto.is_truthy(value_29_auto, "(and (. result \"ok\") (vim.deep_equal [\"require\"] (. result \"value\" \"lint\" \"rules\" \"module-import\" 1 \"applies-to\" \"forms\")) (vim.deep_equal [\"plenary.busted\"] (. result \"value\" \"lint\" \"rules\" \"module-import\" 1 \"applies-to\" \"modules\")) (= nil (. result \"value\" \"lint\" \"rules\" \"module-import\" 1 \"options\" \"forms\")) (= nil (. result \"value\" \"lint\" \"rules\" \"module-import\" 1 \"options\" \"modules\")))")
    return true
  end
  require("plenary.busted").it("selector values live under applies-to and not under options", _12_)
  local function _13_()
    for _, options in ipairs({{forms = {"if"}}, {module = "module"}, {modules = {"luassert"}}}) do
      local result = validation({lint = {rules = {["module-import"] = {{severity = "warning", ["applies-to"] = {modules = {"module"}}, options = vim.tbl_extend("force", {mode = "forbid"}, options), exclusions = {}}}}}})
      local assert_28_auto = require("luassert")
      local value_29_auto = not result.ok
      assert_28_auto.is_truthy(value_29_auto, "(not (. result \"ok\"))")
    end
    return nil
  end
  return require("plenary.busted").it("the old selector option locations are rejected", _13_)
end
require("plenary.busted").describe("migrated-canonical-config-contract", _11_)
local function _14_()
  local function _15_()
    local file = assert(io.open(".fnl-extras.fnl", "r"))
    local source = file:read("*a")
    file:close()
    local assert_28_auto = require("luassert")
    local value_29_auto = (string.find(source, ":lint") and string.find(source, ":rules") and not string.find(source, "forbidden%-form"))
    assert_28_auto.is_truthy(value_29_auto, "(and (string.find source \":lint\") (string.find source \":rules\") (not (string.find source \"forbidden%-form\")))")
    return true
  end
  return require("plenary.busted").it("the canonical source keeps rule vectors inline and has no empty forbidden-form placeholder", _15_)
end
require("plenary.busted").describe("canonical-source-keeps-rule-vectors-inline", _14_)
local function _16_()
  local function _17_()
    local file = assert(io.open(".fnl-extras.fnl", "r"))
    local source = file:read("*a")
    file:close()
    local assert_28_auto = require("luassert")
    local value_29_auto = not string.find(source, "\n\n$")
    assert_28_auto.is_truthy(value_29_auto, "(not (string.find source \"\n\n$\"))")
    return true
  end
  return require("plenary.busted").it("the canonical source has no trailing blank lines", _17_)
end
require("plenary.busted").describe("canonical-source-has-no-trailing-blank-lines", _16_)
local function _18_()
  local loaded = config.load(".fnl-extras.fnl")
  local rules = loaded.lint.rules
  local function _19_()
    local assert_28_auto = require("luassert")
    local value_29_auto = (vim.deep_equal({"eca.nfnl.core"}, rules["module-import"][1]["applies-to"].modules) and vim.deep_equal({"fennel-extras.macros.test"}, rules["module-import"][2]["applies-to"].modules) and vim.deep_equal({"plenary.busted", "luassert"}, rules["module-import"][3]["applies-to"].modules) and true)
    assert_28_auto.is_truthy(value_29_auto, "(and (vim.deep_equal [\"eca.nfnl.core\"] (. rules \"module-import\" 1 \"applies-to\" \"modules\")) (vim.deep_equal [\"fennel-extras.macros.test\"] (. rules \"module-import\" 2 \"applies-to\" \"modules\")) (vim.deep_equal [\"plenary.busted\" \"luassert\"] (. rules \"module-import\" 3 \"applies-to\" \"modules\")) true)")
    return true
  end
  return require("plenary.busted").it("canonical module selectors are vectors", _19_)
end
require("plenary.busted").describe("canonical-module-selectors-are-vectors", _18_)
local function _20_()
  local function _21_()
    local rules = config.load(".fnl-extras.fnl").lint.rules
    local entries = rules["child-count"]
    local first = entries[4]
    local second = entries[5]
    local third = entries[6]
    local assert_28_auto = require("luassert")
    local value_29_auto = ((6 == #entries) and ("info" == first.severity) and vim.deep_equal({"cond"}, first["applies-to"].forms) and (true == first.options.direct) and vim.deep_equal({"else"}, first.options.children) and (1 == first.options["min-count"]) and ("info" == second.severity) and vim.deep_equal({"cond"}, second["applies-to"].forms) and (6 == second.options["min-count"]) and (true == second.options.direct) and ("prefer `if` over `cond` with fewer than three predicate/body clauses." == second.description) and ("info" == third.severity) and vim.deep_equal({"case"}, third["applies-to"].forms) and (7 == third.options["min-count"]) and (true == third.options.direct) and ("prefer `if` over `case` with fewer than three predicate/body clauses." == third.description))
    assert_28_auto.is_truthy(value_29_auto, "(and (= 6 (length entries)) (= \"info\" first.severity) (vim.deep_equal [\"cond\"] first.applies-to.forms) (= true first.options.direct) (vim.deep_equal [\"else\"] first.options.children) (= 1 first.options.min-count) (= \"info\" second.severity) (vim.deep_equal [\"cond\"] second.applies-to.forms) (= 6 second.options.min-count) (= true second.options.direct) (= \"prefer `if` over `cond` with fewer than three predicate/body clauses.\" second.description) (= \"info\" third.severity) (vim.deep_equal [\"case\"] third.applies-to.forms) (= 7 third.options.min-count) (= true third.options.direct) (= \"prefer `if` over `case` with fewer than three predicate/body clauses.\" third.description))")
    return true
  end
  return require("plenary.busted").it("canonical config contains direct cond child-count instances", _21_)
end
require("plenary.busted").describe("canonical-cond-child-count-instances", _20_)
local function _22_()
  local function _23_()
    local result = validation({lint = {rules = {["module-import"] = {{severity = "error", ["applies-to"] = {modules = {"one", "two"}}, options = {mode = "require", binding = "one"}, exclusions = {}}}}}})
    local assert_5_auto = require("luassert")
    local expected_6_auto = "lint.rules.module-import[1].applies-to.modules must contain at most one module"
    local actual_7_auto = error_message(result)
    assert_5_auto.same(expected_6_auto, actual_7_auto)
    return true
  end
  require("plenary.busted").it("module-import require rejects multiple semantic singleton modules", _23_)
  local function _24_()
    local result = validation({lint = {rules = {["module-import"] = {{severity = "error", ["applies-to"] = {modules = {"one", "two"}}, options = {mode = "forbid"}, exclusions = {}}}}}})
    local assert_28_auto = require("luassert")
    local value_29_auto = result.ok
    assert_28_auto.is_truthy(value_29_auto, "(. result \"ok\")")
    return true
  end
  require("plenary.busted").it("module-import forbid accepts multiple module selectors", _24_)
  local function _25_()
    local result = validation({lint = {rules = {["module-import"] = {{severity = "error", ["applies-to"] = {modules = {"one", "two"}}, exclusions = {}}}}}})
    local assert_5_auto = require("luassert")
    local expected_6_auto = "lint.rules.module-import[1].options must be a table"
    local actual_7_auto = error_message(result)
    assert_5_auto.same(expected_6_auto, actual_7_auto)
    return true
  end
  require("plenary.busted").it("module-import missing options returns a structured validation error", _25_)
  local function _26_()
    local result = validation({lint = {rules = {["module-import"] = {{severity = "error", ["applies-to"] = {modules = {"one", "two"}}, options = "require", exclusions = {}}}}}})
    local assert_5_auto = require("luassert")
    local expected_6_auto = "lint.rules.module-import[1].options must be a table"
    local actual_7_auto = error_message(result)
    assert_5_auto.same(expected_6_auto, actual_7_auto)
    return true
  end
  return require("plenary.busted").it("module-import non-map options returns a structured validation error", _26_)
end
require("plenary.busted").describe("canonical-module-selector-cardinality", _22_)
local function _27_()
  local function _28_()
    for _, rule in ipairs({"child-count", "form-child-count"}) do
      local rules = {}
      local _0
      rules[rule] = {{severity = "error", ["applies-to"] = {forms = {"testing"}}, options = {children = {"is"}, ["max-count"] = 1}, exclusions = {}}}
      _0 = nil
      local result = validation({lint = {rules = rules}})
      local assert_28_auto = require("luassert")
      local value_29_auto = result.ok
      assert_28_auto.is_truthy(value_29_auto, "(. result \"ok\")")
    end
    return nil
  end
  return require("plenary.busted").it("child-count is canonical and form-child-count remains an accepted alias", _28_)
end
require("plenary.busted").describe("migrated-rule-names", _27_)
local function _29_()
  local function _30_()
    local loaded = config.load(".fnl-extras.fnl")
    local rules = loaded.lint.rules
    local instance = rules["child-count"][2]
    local assert_28_auto = require("luassert")
    local value_29_auto = (instance and vim.deep_equal({forms = {"if"}}, instance["applies-to"]) and (2 == instance.options["min-count"]) and (2 == instance.options["max-count"]) and vim.deep_equal({"nil", "true", "false"}, instance.options["not-counted"]))
    assert_28_auto.is_truthy(value_29_auto, "(and instance (vim.deep_equal {:forms [\"if\"]} (. instance \"applies-to\")) (= 2 (. instance \"options\" \"min-count\")) (= 2 (. instance \"options\" \"max-count\")) (vim.deep_equal [\"nil\" \"true\" \"false\"] (. instance \"options\" \"not-counted\")))")
    return true
  end
  return require("plenary.busted").it("canonical config uses direct child-count for if arity", _30_)
end
require("plenary.busted").describe("canonical-config-uses-direct-child-count", _29_)
local function _31_()
  local function _32_()
    local loaded = config.load(".fnl-extras.fnl")
    local rules = loaded.lint.rules
    local or_instance = rules["child-count"][3]
    local and_instance = rules["form-chain"][2]
    local if_instance = rules["form-chain"][3]
    local when_instance = rules["form-chain"][4]
    local assert_28_auto = require("luassert")
    local value_29_auto = (or_instance and ("Prefer `case` for fixed-value dispatch; use `or` only when `case` cannot express the predicates." == or_instance.description) and ("info" == or_instance.severity) and vim.deep_equal({files = {"^fennel-extras/"}, forms = {"or"}}, or_instance["applies-to"]) and vim.deep_equal({"="}, or_instance.options.children) and (1 == or_instance.options["max-count"]) and (true == or_instance.options.direct) and and_instance and ("keep `and` operands simple; extract conditional logic into private functions." == and_instance.description) and vim.deep_equal({files = {"^fennel-extras/"}, forms = {"and", "or", "when", "when-let", "if", "if-let", "cond", "case"}}, and_instance["applies-to"]) and vim.deep_equal({{"and", "form"}, {"and", "forms-between", "form"}}, and_instance.options["forbidden-chains"]) and if_instance and ("Avoid nested `if` forms; they make control flow harder to read." == if_instance.description) and vim.deep_equal({files = {"^fennel-extras/"}, forms = {"if"}}, if_instance["applies-to"]) and vim.deep_equal({{"if", "form"}}, if_instance.options["forbidden-chains"]) and when_instance and ("Avoid nested `when` forms; they make control flow harder to read." == when_instance.description) and vim.deep_equal({files = {"^fennel-extras/"}, forms = {"when"}}, when_instance["applies-to"]) and vim.deep_equal({{"when", "form"}}, when_instance.options["forbidden-chains"]))
    assert_28_auto.is_truthy(value_29_auto, "(and or-instance (= \"Prefer `case` for fixed-value dispatch; use `or` only when `case` cannot express the predicates.\" (. or-instance \"description\")) (= \"info\" (. or-instance \"severity\")) (vim.deep_equal {:files [\"^fennel-extras/\"] :forms [\"or\"]} (. or-instance \"applies-to\")) (vim.deep_equal [\"=\"] (. or-instance \"options\" \"children\")) (= 1 (. or-instance \"options\" \"max-count\")) (= true (. or-instance \"options\" \"direct\")) and-instance (= \"keep `and` operands simple; extract conditional logic into private functions.\" (. and-instance \"description\")) (vim.deep_equal {:files [\"^fennel-extras/\"]\n :forms [\"and\" \"or\" \"when\" \"when-let\" \"if\" \"if-let\" \"cond\" \"case\"]} (. and-instance \"applies-to\")) (vim.deep_equal [[\"and\" \"form\"] [\"and\" \"forms-between\" \"form\"]] (. and-instance \"options\" \"forbidden-chains\")) if-instance (= \"Avoid nested `if` forms; they make control flow harder to read.\" (. if-instance \"description\")) (vim.deep_equal {:files [\"^fennel-extras/\"] :forms [\"if\"]} (. if-instance \"applies-to\")) (vim.deep_equal [[\"if\" \"form\"]] (. if-instance \"options\" \"forbidden-chains\")) when-instance (= \"Avoid nested `when` forms; they make control flow harder to read.\" (. when-instance \"description\")) (vim.deep_equal {:files [\"^fennel-extras/\"] :forms [\"when\"]} (. when-instance \"applies-to\")) (vim.deep_equal [[\"when\" \"form\"]] (. when-instance \"options\" \"forbidden-chains\")))")
    return true
  end
  return require("plenary.busted").it("canonical config moves the or guidance to child-count and keeps separate if and when rules", _32_)
end
require("plenary.busted").describe("canonical-config-uses-separate-same-form-chains", _31_)
local function _33_()
  local function _34_()
    local loaded = config.load(".fnl-extras.fnl").format.alignment["align-pairs"]
    local assert_28_auto = require("luassert")
    local value_29_auto = vim.deep_equal({"case", "cond", "match", "case-try", "match-try"}, loaded)
    assert_28_auto.is_truthy(value_29_auto, "(vim.deep_equal [\"case\" \"cond\" \"match\" \"case-try\" \"match-try\"] loaded)")
    return true
  end
  return require("plenary.busted").it("canonical formatter aligns cond pairs alongside case", _34_)
end
require("plenary.busted").describe("canonical-config-aligns-cond-clauses", _33_)
local removed_rules = {"call-data-arg", "module-style", "unused-and-or", "function-shape", "if-branch-call", "nested-forms", "leading-bindings", "no-mutation", "forbidden-form"}
local retained_rules = {"child-count", "module-import", "required-form", "file-size", "form-chain"}
local function removed_rule_instance()
  return {severity = "warning", ["applies-to"] = {}, options = {}, exclusions = {}}
end
local function _35_()
  local function _36_()
    local rules = config.load(".fnl-extras.fnl").lint.rules
    local assert_28_auto = require("luassert")
    local value_29_auto
    do
      local absent = true
      for _, rule in ipairs(removed_rules) do
        absent = (absent and (nil == rules[rule]))
      end
      value_29_auto = absent
    end
    assert_28_auto.is_truthy(value_29_auto, "(accumulate [absent true _ rule (ipairs removed-rules)] (and absent (= nil (. rules rule))))")
    return true
  end
  return require("plenary.busted").it("canonical config omits every removed rule", _36_)
end
require("plenary.busted").describe("canonical-config-removed-rules", _35_)
local function _37_()
  local function _38_()
    local assert_28_auto = require("luassert")
    local value_29_auto
    do
      local valid = true
      for _, rule in ipairs(removed_rules) do
        local rules = {}
        local _0
        rules[rule] = {removed_rule_instance()}
        _0 = nil
        local result = validation({lint = {rules = rules}})
        valid = (valid and not result.ok and (("unknown lint rule: " .. rule) == error_message(result)))
      end
      value_29_auto = valid
    end
    assert_28_auto.is_truthy(value_29_auto, "(accumulate [valid true _ rule (ipairs removed-rules)] (let [rules\n {}\n _\n (tset rules rule [(removed-rule-instance)])\n result\n (validation {:lint {:rules rules}})] (and valid (not (. result \"ok\")) (= (.. \"unknown lint rule: \" rule) (error-message result)))))")
    return true
  end
  return require("plenary.busted").it("canonical lint config rejects every removed rule name", _38_)
end
require("plenary.busted").describe("lint-validation-removed-rules", _37_)
local function _39_()
  local function _40_()
    local assert_28_auto = require("luassert")
    local value_29_auto
    do
      local valid = true
      for _, rule in ipairs(removed_rules) do
        local rules = {}
        local _0
        rules[rule] = {removed_rule_instance()}
        _0 = nil
        local result = validation({design = {rules = rules}})
        valid = (valid and not result.ok and (("unknown design rule: " .. rule) == error_message(result)))
      end
      value_29_auto = valid
    end
    assert_28_auto.is_truthy(value_29_auto, "(accumulate [valid true _ rule (ipairs removed-rules)] (let [rules\n {}\n _\n (tset rules rule [(removed-rule-instance)])\n result\n (validation {:design {:rules rules}})] (and valid (not (. result \"ok\")) (= (.. \"unknown design rule: \" rule) (error-message result)))))")
    return true
  end
  return require("plenary.busted").it("canonical design config rejects every removed rule name", _40_)
end
require("plenary.busted").describe("design-validation-removed-rules", _39_)
local function _41_()
  local function _42_()
    local names = registry["rule-names"]()
    local defaults = registry.defaults()
    local assert_28_auto = require("luassert")
    local value_29_auto
    local _43_
    do
      local absent = true
      for _, rule in ipairs(removed_rules) do
        absent = (absent and (nil == defaults[rule]) and not vim.tbl_contains(names, rule))
      end
      _43_ = absent
    end
    local and_44_ = _43_
    if and_44_ then
      local present = true
      for _, rule in ipairs(retained_rules) do
        present = (present and vim.tbl_contains(names, rule))
      end
      and_44_ = present
    end
    value_29_auto = and_44_
    assert_28_auto.is_truthy(value_29_auto, "(and (accumulate [absent true _ rule (ipairs removed-rules)] (and absent (= nil (. defaults rule)) (not (vim.tbl_contains names rule)))) (accumulate [present true _ rule (ipairs retained-rules)] (and present (vim.tbl_contains names rule))))")
    return true
  end
  return require("plenary.busted").it("the runtime registry omits removed rules and retains supported rules", _42_)
end
return require("plenary.busted").describe("runtime-registry-removed-rules", _41_)
