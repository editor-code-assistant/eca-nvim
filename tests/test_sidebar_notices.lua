local MiniTest = require("mini.test")
local eq = MiniTest.expect.equality
local child = MiniTest.new_child_neovim()

local function flush(ms)
  vim.uv.sleep(ms or 80)
  child.api.nvim_eval("1")
end

local function setup_env()
  _G.Server = require('eca.server').new()
  _G.State = require('eca.state').new()
  _G.Mediator = require('eca.mediator').new(_G.Server, _G.State)
  _G.Sidebar = require('eca.sidebar').new(1, _G.Mediator)
  _G.Sidebar:open()

  _G.receive = function(role, content)
    _G.Sidebar:handle_chat_content_received({ chatId = 'chat', role = role, content = content })
  end

  -- The chat from the line `first` on
  _G.chat_from = function(first)
    local lines = vim.api.nvim_buf_get_lines(_G.Sidebar.containers.chat.bufnr, 0, -1, false)
    for i, line in ipairs(lines) do
      if line == first then
        return vim.list_slice(lines, i)
      end
    end
    return lines
  end
end

local T = MiniTest.new_set({
  hooks = {
    pre_case = function()
      child.restart({ "-u", "scripts/minimal_init.lua" })
      child.lua_func(setup_env)
      -- Let deferred sidebar setup (like the welcome message) settle.
      flush(200)
    end,
    post_case = function()
      child.lua([[ if _G.Sidebar then _G.Sidebar:close() end ]])
    end,
    post_once = child.stop,
  },
})

T["notices"] = MiniTest.new_set({
  -- Older servers send line breaks around notices.
  parametrize = { { "Prompt stopped" }, { "\n\nPrompt stopped\n" } },
})

T["notices"]["show as their own block after an answer still being typed"] = function(notice)
  child.lua([[
    _G.receive('assistant', { type = 'text', text = 'An ' })
    _G.receive('assistant', { type = 'text', text = 'answer' })
    _G.receive('system', { type = 'text', text = ... })
    _G.receive('system', { type = 'progress', state = 'finished' })
  ]], { notice })
  flush(200)

  eq(child.lua_get("_G.chat_from('An answer')"), { "An answer", "", "Prompt stopped", "" })
end

T["notices"]["split the answer they arrive in"] = function(notice)
  child.lua([[
    _G.receive('assistant', { type = 'text', text = 'First part' })
    _G.receive('system', { type = 'text', text = ... })
    _G.receive('assistant', { type = 'text', text = 'Second part' })
    _G.receive('system', { type = 'progress', state = 'finished' })
  ]], { notice })
  flush(200)

  eq(
    child.lua_get("_G.chat_from('First part')"),
    { "First part", "", "Prompt stopped", "", "Second part", "" }
  )
end

return T
