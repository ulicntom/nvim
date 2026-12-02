-- Visual debugging for C/C++ using gdb's built-in debug adapter (`gdb -i dap`).
-- <F5> compiles the current file with debug info and starts debugging it.
-- The program runs in the source file's folder, so it can open files there by name.

vim.pack.add {
  'https://github.com/mfussenegger/nvim-dap',
  'https://github.com/nvim-neotest/nvim-nio',
  'https://github.com/rcarriga/nvim-dap-ui',
}

local dap = require 'dap'
local dapui = require 'dapui'

-- [[ Adapter ]]
dap.adapters.gdb = function(callback, config)
  local args = { '--quiet', '-iex', 'set debuginfod enabled off' }
  vim.list_extend(args, { '-i', 'dap' })
  -- Load the program up front so gdb can resolve breakpoints right away
  if config.program then table.insert(args, config.program) end
  callback { type = 'executable', command = 'gdb', args = args }
end

-- [[ Compile the current file ]]
local function compile()
  vim.cmd 'silent update'
  local src = vim.api.nvim_buf_get_name(0)
  local out_dir = vim.fs.joinpath(vim.fn.stdpath 'cache', 'debug-bin')
  vim.fn.mkdir(out_dir, 'p')
  local out = vim.fs.joinpath(out_dir, vim.fn.sha256(src):sub(1, 8) .. '-' .. vim.fn.fnamemodify(src, ':t:r'))
  local cmd = vim.bo.filetype == 'cpp' and { 'g++', '-std=c++23' } or { 'gcc' }
  vim.list_extend(cmd, { '-g', '-O0', '-Wall', '-Wextra', src, '-o', out })
  if vim.bo.filetype == 'c' then table.insert(cmd, '-lm') end
  local result = vim.system(cmd, { text = true }):wait()
  if result.code ~= 0 then
    vim.fn.setqflist({}, ' ', { title = 'Compile errors', lines = vim.split(result.stderr, '\n', { trimempty = true }) })
    vim.cmd 'copen'
    return dap.ABORT
  end
  return out
end

local function source_dir() return vim.fs.dirname(vim.api.nvim_buf_get_name(0)) end

local config = {
  name = 'Compile and debug this file',
  type = 'gdb',
  request = 'launch',
  program = compile,
  cwd = source_dir,
  -- With no breakpoints set, stop at the start of main()
  stopAtBeginningOfMainSubprogram = function() return vim.tbl_isempty(require('dap.breakpoints').get()) end,
}
dap.configurations.cpp = { config }
dap.configurations.c = { config }

-- [[ UI ]]
dapui.setup {
  icons = { expanded = '▾', collapsed = '▸', current_frame = '*' },
  controls = { enabled = false },
  layouts = {
    {
      position = 'left',
      size = 50,
      elements = {
        { id = 'scopes', size = 0.6 },
        { id = 'watches', size = 0.2 },
        { id = 'stacks', size = 0.2 },
      },
    },
    { position = 'bottom', size = 12, elements = { { id = 'repl', size = 1 } } },
  },
}
-- Opens by itself; stays open when the program ends so its output can still be read
dap.listeners.after.event_initialized['dapui_config'] = function() dapui.open() end

vim.fn.sign_define('DapBreakpoint', { text = '●', texthl = 'DiagnosticError' })
vim.fn.sign_define('DapBreakpointCondition', { text = '◆', texthl = 'DiagnosticError' })
vim.fn.sign_define('DapBreakpointRejected', { text = '○', texthl = 'DiagnosticWarn' })
vim.fn.sign_define('DapStopped', { text = '▶', texthl = 'DiagnosticOk', linehl = 'Visual' })

-- [[ Keys ]]
local map = function(keys, func, desc, mode) vim.keymap.set(mode or 'n', keys, func, { desc = 'Debug: ' .. desc }) end
map('<F5>', dap.continue, 'Start / Continue')
map('<F9>', dap.toggle_breakpoint, 'Toggle breakpoint')
map('<F10>', dap.step_over, 'Step over')
map('<F11>', dap.step_into, 'Step into')
map('<F12>', dap.step_out, 'Step out')
map('<leader>dc', dap.run_to_cursor, 'Run to [c]ursor')
map('<leader>db', function() dap.set_breakpoint(vim.fn.input 'Breakpoint condition: ') end, 'Conditional [b]reakpoint')
map('<leader>de', function() dapui.eval(nil, { enter = true }) end, '[E]valuate expression', { 'n', 'v' })
map('<leader>dw', function() dapui.elements.watches.add(vim.fn.expand '<cword>') end, '[W]atch word under cursor')
map('<leader>dm', function()
  local expr = vim.fn.input('Memory at (address or &variable): ', '&' .. vim.fn.expand '<cword>')
  if expr ~= '' then dap.repl.execute('x/64xb ' .. expr) end
end, 'Show [m]emory')
map('<leader>du', dapui.toggle, 'Toggle [u]I')
map('<leader>dq', dap.terminate, '[Q]uit debugging')
