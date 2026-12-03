-- [nfnl] fnl/fennel-extras/lint/rules/executable.fnl
local _2amodule_2a
do
  local pkg_1_auto = require("package")
  pkg_1_auto.loaded["fennel-extras.lint.rules.executable"] = {}
  _2amodule_2a = pkg_1_auto.loaded["fennel-extras.lint.rules.executable"]
end
local reader = require("fennel-extras.reader")
local ast = require("fennel-extras.lint.rules.ast")
local function previous_node(node, index)
  if index then
    return node.children[index]
  else
    return nil
  end
end
local function mutation_mode_for_prefix(prefix, mode)
  if (prefix == "'") then
    return "quoted"
  elseif (prefix == "`") then
    return (mode + 1)
  elseif (prefix == ",") then
    return math.max(0, (mode - 1))
  else
    local _ = prefix
    if (mode == "quoted") then
      return "quoted"
    else
      return mode
    end
  end
end
local function quote_mode_for_child(node, index, mode)
  local case_4_ = ast["list-head"](node)
  if (case_4_ == "quote") then
    local case_5_ = (ast["meaningful-children"](node)[2] == node.children[index])
    if (case_5_ == true) then
      return "quoted"
    else
      local _ = case_5_
      return mode
    end
  else
    local _ = case_4_
    return mode
  end
end
local function mutation_mode_for_child(node, index, mode)
  local previous_index = ast["previous-meaningful-index"](node.children, index)
  local previous = previous_node(node, previous_index)
  if (previous == nil) then
    return quote_mode_for_child(node, index, mode)
  else
    local _ = previous
    local case_8_ = previous.kind
    if (case_8_ == "prefix") then
      return mutation_mode_for_prefix(previous.text, mutation_mode_for_child(node, previous_index, mode))
    else
      local _0 = case_8_
      return quote_mode_for_child(node, index, mode)
    end
  end
end
local function traversable_container_3f(node, mode)
  if (node == nil) then
    return false
  else
    local _ = node
    if (mode == "quoted") then
      return false
    else
      local _0 = mode
      local case_11_ = node.kind
      if (case_11_ == "list") then
        return true
      elseif (case_11_ == "sequence") then
        return true
      elseif (case_11_ == "table") then
        return true
      else
        local _1 = case_11_
        return false
      end
    end
  end
end
local function collect_executable_nodes(node, result, mode)
  if ((mode == 0) and (node.kind == "list") and ast["list-head"](node)) then
    table.insert(result, node)
  else
  end
  for index, child in ipairs((node.children or {})) do
    if traversable_container_3f(child, mutation_mode_for_child(node, index, mode)) then
      collect_executable_nodes(child, result, mutation_mode_for_child(node, index, mode))
    else
    end
  end
  return result
end
local function collect_root_executable_child(root, result, index, child)
  if traversable_container_3f(child, mutation_mode_for_child(root, index, 0)) then
    return collect_executable_nodes(child, result, mutation_mode_for_child(root, index, 0))
  else
    return nil
  end
end
local function executable_nodes_from_root(root)
  local result = {}
  for index, child in ipairs(root.children) do
    collect_root_executable_child(root, result, index, child)
  end
  return result
end
local executable_nodes
do
  local function executable_nodes0(source)
    local root, error = reader.parse(source)
    if root then
      return executable_nodes_from_root(root)
    else
      return nil, error
    end
  end
  _2amodule_2a["executable-nodes"] = executable_nodes0
  executable_nodes = _2amodule_2a["executable-nodes"]
end
return nil
