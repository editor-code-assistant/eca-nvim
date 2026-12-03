-- [nfnl] fnl/fennel-extras/config.fnl
local _2amodule_2a
do
  local pkg_1_auto = require("package")
  pkg_1_auto.loaded["fennel-extras.config"] = {}
  _2amodule_2a = pkg_1_auto.loaded["fennel-extras.config"]
end
local core = require("eca.nfnl.core")
local reader = require("fennel-extras.reader")
local parse = require("fennel-extras.config.parse")
local lint_config = require("fennel-extras.config.lint")
local format_config = require("fennel-extras.config.format")
local find_config = require("fennel-extras.config.find")
local parse_string
do
  local function parse_string0(text)
    return parse["parse-string"](text)
  end
  _2amodule_2a["parse-string"] = parse_string0
  parse_string = _2amodule_2a["parse-string"]
end
local function array_of_strings_step(value, index)
  local case_1_ = value[index]
  if (case_1_ == nil) then
    return true
  else
    local _ = case_1_
    local case_2_ = type(value[index])
    if (case_2_ == "string") then
      return array_of_strings_step(value, (index + 1))
    else
      local _0 = case_2_
      return false
    end
  end
end
local function array_of_strings_3f(value)
  local case_5_ = type(value)
  if (case_5_ == "table") then
    return array_of_strings_step(value, 1)
  else
    local _ = case_5_
    return false
  end
end
local function integer_3f(value)
  local case_7_ = type(value)
  if (case_7_ == "number") then
    return (value == math.floor(value))
  else
    local _ = case_7_
    return false
  end
end
local function valid_index_3f(index)
  if (index == nil) then
    return true
  else
    local _ = index
    local case_9_ = integer_3f(index)
    if (case_9_ == true) then
      return (index >= 0)
    else
      local _0 = case_9_
      return false
    end
  end
end
local function valid_rule_values_3f(rule)
  local kind = rule[1]
  local value = rule[2]
  local index = rule[3]
  if (kind == "block") then
    return (integer_3f(value) and (value >= 0) and (index == nil))
  elseif (kind == "inner") then
    return ((value == 0) and valid_index_3f(index))
  else
    local _ = kind
    return false
  end
end
local function valid_rule_3f(rule)
  return ((type(rule) == "table") and (type(rule[1]) == "string") and valid_rule_values_3f(rule))
end
local function valid_rule_list_step(value, index)
  local case_13_ = (index > #value)
  if (case_13_ == true) then
    return true
  else
    local _ = case_13_
    local case_14_ = valid_rule_3f(value[index])
    if (case_14_ == true) then
      return valid_rule_list_step(value, (index + 1))
    else
      local _0 = case_14_
      return false
    end
  end
end
local function valid_rule_list_3f(value)
  local case_17_ = type(value)
  if (case_17_ == "table") then
    return valid_rule_list_step(value, 1)
  else
    local _ = case_17_
    return false
  end
end
local function rule_map_error_step(value, prefix, name)
  local next_name, rule = next(value, name)
  if next_name then
    local case_19_ = valid_rule_list_3f(rule)
    if (case_19_ == true) then
      return rule_map_error_step(value, prefix, next_name)
    else
      local _ = case_19_
      return {message = (prefix .. next_name .. ": invalid indentation rule")}
    end
  else
    return nil
  end
end
local function rule_map_error(value, prefix)
  if (type(value) == "table") then
    return rule_map_error_step(value, prefix, nil)
  else
    return {message = (prefix .. ": invalid indentation rule")}
  end
end
local function extensions_step(value, index)
  local case_23_ = (index > #value)
  if (case_23_ == true) then
    return true
  else
    local _ = case_23_
    local case_24_ = ((type(value[index]) == "string") and (string.sub(value[index], 1, 1) == "."))
    if (case_24_ == true) then
      return extensions_step(value, (index + 1))
    else
      local _0 = case_24_
      return false
    end
  end
end
local function extensions_3f(value)
  return ((type(value) == "table") and (#value > 0) and extensions_step(value, 1))
end
local function lint_error_if_present(lint)
  return (lint and lint_config["lint-error"](lint))
end
local function configuration_error_with_lint(failure, lint)
  return (failure or lint_error_if_present(lint) or nil)
end
local function configuration_error(tbl)
  local format_error = (tbl.format and format_config.validate(tbl.format, false, false, false))
  local lint_error = configuration_error_with_lint(format_error, tbl.lint)
  if (lint_error == nil) then
    local case_27_ = tbl.design
    if (case_27_ == nil) then
      return nil
    else
      local _ = case_27_
      return lint_config["design-error"](tbl.design)
    end
  else
    local _ = lint_error
    return lint_error
  end
end
local function workspace_key_candidate_fallback_3f(candidate, name)
  if (candidate == nil) then
    return true
  else
    local _ = candidate
    return (tostring(name) < tostring(candidate))
  end
end
local function workspace_key_candidate_3f(allowed, candidate, name)
  local case_31_ = allowed[name]
  if (case_31_ == true) then
    return false
  else
    local _ = case_31_
    return workspace_key_candidate_fallback_3f(candidate, name)
  end
end
local function workspace_key(workspace)
  local allowed = {paths = true, exclude = true, extensions = true, dotfiles = true, symlinks = true, config = true}
  local candidate = nil
  for name, _ in pairs(workspace) do
    if workspace_key_candidate_3f(allowed, candidate, name) then
      candidate = name
    else
      candidate = candidate
    end
  end
  return candidate
end
local function workspace_key_error(workspace)
  local key = ((type(workspace) == "table") and workspace_key(workspace))
  if key then
    return {message = ("unknown workspace key: " .. key)}
  else
    return nil
  end
end
local function workspace_error_message(message)
  return {message = message}
end
local function boolean_3f(value)
  if (value == true) then
    return true
  elseif (value == false) then
    return true
  else
    local _ = value
    return false
  end
end
local function invalid_optional_boolean_3f(workspace, key)
  return (workspace and (workspace[key] ~= nil) and not boolean_3f(workspace[key]))
end
local function workspace_type_error(workspace, required, table_3f)
  if (required == true) then
    return (not table_3f and workspace_error_message("workspace must be a table"))
  else
    local _ = required
    return ((workspace ~= nil) and not table_3f and workspace_error_message("workspace must be a table"))
  end
end
local function workspace_paths_error(workspace, table_3f, required_3f)
  return (table_3f and required_3f and (workspace.paths == nil) and workspace_error_message("missing workspace.paths"))
end
local function workspace_array_error(workspace, key, message)
  return (workspace and (workspace[key] ~= nil) and not array_of_strings_3f(workspace[key]) and workspace_error_message(message))
end
local function workspace_extensions_error(workspace)
  return (workspace and (workspace.extensions ~= nil) and not extensions_3f(workspace.extensions) and workspace_error_message("workspace.extensions must be a non-empty list of strings starting with \".\""))
end
local function workspace_boolean_error(workspace, key)
  return (invalid_optional_boolean_3f(workspace, key) and workspace_error_message(("workspace." .. tostring(key) .. " must be a boolean")))
end
local function validate_workspace_value(workspace, require_workspace_3f, require_paths_3f)
  local table_3f = (type(workspace) == "table")
  return (workspace_type_error(workspace, require_workspace_3f, table_3f) or (workspace_key_error(workspace) or (workspace_paths_error(workspace, table_3f, require_paths_3f) or (workspace_array_error(workspace, "paths", "workspace.paths must be an array of strings") or (workspace_array_error(workspace, "exclude", "workspace.exclude must be an array of strings") or (workspace_extensions_error(workspace) or (workspace_boolean_error(workspace, "dotfiles") or (workspace_boolean_error(workspace, "symlinks") or workspace_boolean_error(workspace, "config")))))))))
end
local function workspace_error(tbl)
  return validate_workspace_value(tbl.workspace, false, false)
end
local validate_workspace
do
  local function validate_workspace0(workspace, require_paths_3f)
    return (validate_workspace_value(workspace, true, require_paths_3f) or nil)
  end
  _2amodule_2a["validate-workspace"] = validate_workspace0
  validate_workspace = _2amodule_2a["validate-workspace"]
end
local function validation_result(tbl, failure)
  if failure then
    return nil, failure
  else
    return tbl
  end
end
local function validation_failure(tbl)
  return (configuration_error(tbl) or workspace_error(tbl))
end
local function valid_table(tbl)
  return validation_result(tbl, validation_failure(tbl))
end
local function unknown_config_key(tbl)
  local allowed = {workspace = true, format = true, lint = true, design = true}
  local candidate = nil
  for key, _ in pairs(tbl) do
    if workspace_key_candidate_3f(allowed, candidate, key) then
      candidate = key
    else
      candidate = candidate
    end
  end
  return candidate
end
local function unknown_config_error(tbl)
  local key = unknown_config_key(tbl)
  if key then
    return {message = ("unknown configuration key: " .. key)}
  else
    return nil
  end
end
local function validate_table_result(tbl, failure)
  if failure then
    return nil, failure
  else
    return valid_table(tbl)
  end
end
local function validate_canonical_table(tbl)
  return validate_table_result(tbl, unknown_config_error(tbl))
end
local function validate_format_fragment(tbl)
  local failure = format_config["validate-fragment"](tbl)
  return validation_result(tbl, failure)
end
local function canonical_config_3f(tbl)
  return ((rawget(tbl, "workspace") ~= nil) or ((rawget(tbl, "format") ~= nil) or ((rawget(tbl, "lint") ~= nil) or (rawget(tbl, "design") ~= nil))))
end
local validate
do
  local function validate0(tbl)
    local case_41_ = type(tbl)
    if (case_41_ == "table") then
      local case_42_ = canonical_config_3f(tbl)
      if (case_42_ == true) then
        return validate_canonical_table(tbl)
      else
        local _ = case_42_
        return validate_format_fragment(tbl)
      end
    else
      local _ = case_41_
      return nil, {message = "configuration must be a table"}
    end
  end
  _2amodule_2a["validate"] = validate0
  validate = _2amodule_2a.validate
end
local function append_canonical_exclusion(result, rule, index, exclusion)
  return core.assoc(result, (#result + 1), core.merge(exclusion, {rule = rule, instance = index}))
end
local function append_canonical_instance_exclusions_step(result, rule, index, exclusions, exclusion_index)
  local exclusion = exclusions[exclusion_index]
  if (exclusion == nil) then
    return result
  else
    return append_canonical_instance_exclusions_step(append_canonical_exclusion(result, rule, index, exclusion), rule, index, exclusions, (exclusion_index + 1))
  end
end
local function append_canonical_instance_exclusions(result, rule, index, instance)
  return append_canonical_instance_exclusions_step(result, rule, index, (instance.exclusions or {}), 1)
end
local function append_canonical_rule_exclusions_step(result, rule, instances, instance_index)
  local instance = instances[instance_index]
  if (instance == nil) then
    return result
  else
    return append_canonical_rule_exclusions_step(append_canonical_instance_exclusions(result, rule, instance_index, instance), rule, instances, (instance_index + 1))
  end
end
local function append_canonical_rule_exclusions(result, rule, instances)
  return append_canonical_rule_exclusions_step(result, rule, (instances or {}), 1)
end
local function append_canonical_rule_exclusions_pair(result, pair)
  return append_canonical_rule_exclusions(result, pair[1], pair[2])
end
local function canonical_exclusions(rules)
  return core.reduce(append_canonical_rule_exclusions_pair, {}, core["kv-pairs"](rules))
end
local function normalize_lint_rules(rules)
  local normalized
  if (rules["form-child-count"] and rules["child-count"]) then
    normalized = core.assoc(rules, "form-child-count", nil)
  else
    normalized = rules
  end
  return normalized
end
local function valid_lint_policy_result(cfg, rules, design)
  local normalized = normalize_lint_rules(rules)
  return {rules = normalized, design = (cfg.design and {rules = design}), exclusions = canonical_exclusions(normalized)}
end
local function merge_design_rules(rules, design)
  local result = core.merge(rules)
  for rule, instances in pairs((design or {})) do
    if (result[rule] == nil) then
      result = core.assoc(result, rule, instances)
    else
      result = result
    end
  end
  return result
end
local function valid_lint_policy(cfg)
  local rules = core.merge(((cfg.lint and cfg.lint.rules) or {}))
  local design = (cfg.design and cfg.design.rules)
  return valid_lint_policy_result(cfg, merge_design_rules(rules, design), design)
end
local function lint_policy_valid(valid)
  if ((valid.lint == nil) and (valid.design == nil)) then
    return nil, {message = "missing lint or design"}
  else
    return valid_lint_policy(valid)
  end
end
local lint_policy
do
  local function lint_policy0(cfg)
    local valid, error = validate(cfg)
    if error then
      return nil, error
    else
      return lint_policy_valid(valid)
    end
  end
  _2amodule_2a["lint-policy"] = lint_policy0
  lint_policy = _2amodule_2a["lint-policy"]
end
local find
do
  local function find0(start_dir)
    return find_config.find(start_dir)
  end
  _2amodule_2a["find"] = find0
  find = _2amodule_2a.find
end
local function parse_loaded_text(text)
  local ok, parsed_or_error
  local function _51_()
    return parse_string(text)
  end
  ok, parsed_or_error = pcall(_51_)
  if not ok then
    return nil, parsed_or_error
  else
    return validate(parsed_or_error)
  end
end
local function read_file_text(file)
  local text = file:read("*a")
  file:close()
  return text
end
local load
do
  local function load0(path)
    local file = io.open(path, "r")
    if not file then
      return nil, {message = ("could not read config file: " .. path)}
    else
      return parse_loaded_text(read_file_text(file))
    end
  end
  _2amodule_2a["load"] = load0
  load = _2amodule_2a.load
end
return nil
