-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

-- Set leader key before lazy
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Basic settings
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.mouse = "a"
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.hlsearch = false
vim.opt.wrap = false
vim.opt.breakindent = true
vim.opt.tabstop = 2
vim.opt.shiftwidth = 2
vim.opt.expandtab = true
vim.opt.signcolumn = "yes"
vim.opt.updatetime = 250
vim.opt.timeoutlen = 300
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.termguicolors = true
vim.opt.scrolloff = 8
vim.opt.undofile = true
vim.opt.clipboard = "unnamedplus"

-- VSCode-like Ctrl+click to go to definition (uses gd mapping which handles TypeScript properly)
vim.keymap.set("n", "<C-LeftMouse>", "<LeftMouse>gd", { desc = "Go to definition", remap = true })
-- Cmd+click for macOS (Cmd sends M- in most terminals)
vim.keymap.set("n", "<M-LeftMouse>", "<LeftMouse>gd", { desc = "Go to definition", remap = true })

-- Path copy utilities
local function copy_to_clipboard(text)
  vim.fn.setreg("+", text)
  vim.notify("Copied: " .. text, vim.log.levels.INFO)
end

-- Copy relative path
vim.keymap.set("n", "<leader>cr", function()
  copy_to_clipboard(vim.fn.expand("%"))
end, { desc = "Copy relative path" })

-- Copy absolute path
vim.keymap.set("n", "<leader>cA", function()
  copy_to_clipboard(vim.fn.expand("%:p"))
end, { desc = "Copy absolute path" })

-- Copy filename only
vim.keymap.set("n", "<leader>cf", function()
  copy_to_clipboard(vim.fn.expand("%:t"))
end, { desc = "Copy filename" })

-- Copy remote file URL (prompts for branch)
vim.keymap.set("n", "<leader>cu", function()
  local file = vim.fn.expand("%")
  local line = vim.fn.line(".")

  -- Get git remote URL
  local remote = vim.fn.system("git config --get remote.origin.url"):gsub("%s+", "")
  if vim.v.shell_error ~= 0 or remote == "" then
    vim.notify("Not a git repository or no remote found", vim.log.levels.ERROR)
    return
  end

  -- Get current branch as default
  local current_branch = vim.fn.system("git branch --show-current"):gsub("%s+", "")

  vim.ui.input({ prompt = "Branch: ", default = current_branch }, function(branch)
    if not branch or branch == "" then return end

    -- Convert SSH to HTTPS and build URL
    local url = remote
    url = url:gsub("git@github.com:", "https://github.com/")
    url = url:gsub("git@gitlab.com:", "https://gitlab.com/")
    url = url:gsub("git@bitbucket.org:", "https://bitbucket.org/")
    url = url:gsub("%.git$", "")

    -- Detect provider and build file URL
    local file_url
    if url:match("github.com") then
      file_url = url .. "/blob/" .. branch .. "/" .. file .. "#L" .. line
    elseif url:match("gitlab.com") then
      file_url = url .. "/-/blob/" .. branch .. "/" .. file .. "#L" .. line
    elseif url:match("bitbucket.org") then
      file_url = url .. "/src/" .. branch .. "/" .. file .. "#lines-" .. line
    else
      file_url = url .. "/blob/" .. branch .. "/" .. file .. "#L" .. line
    end

    copy_to_clipboard(file_url)
  end)
end, { desc = "Copy remote file URL" })

-- Copy remote file URL (current branch, no prompt)
vim.keymap.set("n", "<leader>cU", function()
  local file = vim.fn.expand("%")
  local line = vim.fn.line(".")

  local remote = vim.fn.system("git config --get remote.origin.url"):gsub("%s+", "")
  if vim.v.shell_error ~= 0 or remote == "" then
    vim.notify("Not a git repository or no remote found", vim.log.levels.ERROR)
    return
  end

  local branch = vim.fn.system("git branch --show-current"):gsub("%s+", "")

  local url = remote
  url = url:gsub("git@github.com:", "https://github.com/")
  url = url:gsub("git@gitlab.com:", "https://gitlab.com/")
  url = url:gsub("git@bitbucket.org:", "https://bitbucket.org/")
  url = url:gsub("%.git$", "")

  local file_url
  if url:match("github.com") then
    file_url = url .. "/blob/" .. branch .. "/" .. file .. "#L" .. line
  elseif url:match("gitlab.com") then
    file_url = url .. "/-/blob/" .. branch .. "/" .. file .. "#L" .. line
  elseif url:match("bitbucket.org") then
    file_url = url .. "/src/" .. branch .. "/" .. file .. "#lines-" .. line
  else
    file_url = url .. "/blob/" .. branch .. "/" .. file .. "#L" .. line
  end

  copy_to_clipboard(file_url)
end, { desc = "Copy remote URL (current branch)" })

-- Visual mode: Copy remote URL with line range
vim.keymap.set("v", "<leader>cu", function()
  local file = vim.fn.expand("%")
  local start_line = vim.fn.line("v")
  local end_line = vim.fn.line(".")
  if start_line > end_line then
    start_line, end_line = end_line, start_line
  end

  local remote = vim.fn.system("git config --get remote.origin.url"):gsub("%s+", "")
  if vim.v.shell_error ~= 0 or remote == "" then
    vim.notify("Not a git repository or no remote found", vim.log.levels.ERROR)
    return
  end

  local branch = vim.fn.system("git branch --show-current"):gsub("%s+", "")

  local url = remote
  url = url:gsub("git@github.com:", "https://github.com/")
  url = url:gsub("git@gitlab.com:", "https://gitlab.com/")
  url = url:gsub("git@bitbucket.org:", "https://bitbucket.org/")
  url = url:gsub("%.git$", "")

  local file_url
  if url:match("github.com") then
    file_url = url .. "/blob/" .. branch .. "/" .. file .. "#L" .. start_line .. "-L" .. end_line
  elseif url:match("gitlab.com") then
    file_url = url .. "/-/blob/" .. branch .. "/" .. file .. "#L" .. start_line .. "-" .. end_line
  elseif url:match("bitbucket.org") then
    file_url = url .. "/src/" .. branch .. "/" .. file .. "#lines-" .. start_line .. ":" .. end_line
  else
    file_url = url .. "/blob/" .. branch .. "/" .. file .. "#L" .. start_line .. "-L" .. end_line
  end

  copy_to_clipboard(file_url)
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "n", false)
end, { desc = "Copy remote URL with line range" })

-- Custom shortcuts help window
local help_content = [[
╭────────────────────────────────────────────────────────────────────╮
│                     VIM CHEATSHEET                                 │
│                   <leader> = Space                                 │
├────────────────────────────────────────────────────────────────────┤
│  MODES                                                             │
│    i             Insert mode (before cursor)                       │
│    a             Insert mode (after cursor)                        │
│    o / O         New line below/above                              │
│    v             Visual mode (select)                              │
│    V             Visual line mode                                  │
│    Ctrl+v        Visual block mode                                 │
│    Esc           Back to normal mode                               │
├────────────────────────────────────────────────────────────────────┤
│  NAVIGATION IN FILE                                                │
│    h j k l       Left/down/up/right                                │
│    w / b         Next/prev word                                    │
│    e             End of word                                       │
│    0 / $         Start/end of line                                 │
│    ^ / g_        First/last non-blank char                         │
│    gg / G        Start/end of file                                 │
│    { / }         Prev/next paragraph                               │
│    Ctrl+d / u    Half page down/up                                 │
│    Ctrl+f / b    Full page down/up                                 │
│    H / M / L     Top/middle/bottom of screen                       │
│    zz            Center cursor on screen                           │
│    :<number>     Go to line number                                 │
│    f<char>       Jump to next <char> on line                       │
│    %             Jump to matching bracket                          │
├────────────────────────────────────────────────────────────────────┤
│  NAVIGATION IN CODEBASE                                            │
│    <leader>e     Toggle file explorer                              │
│    <leader>ff    Find files                                        │
│    <leader>fg    Live grep (search in files)                       │
│    <leader>fb    List open buffers                                 │
│    <leader>fs    Document symbols                                  │
│    gd            Go to definition                                  │
│    gr            Go to references                                  │
│    gi            Go to implementation                              │
│    Ctrl+o        Jump back                                         │
│    Ctrl+i        Jump forward                                      │
│    <Tab>         Next buffer                                       │
│    <S-Tab>       Previous buffer                                   │
├────────────────────────────────────────────────────────────────────┤
│  COPY, CUT, PASTE, DELETE                                          │
│    y             Yank (copy) - use with motion: yw, yy, y$         │
│    yy            Yank entire line                                  │
│    d             Delete (cut) - use with motion: dw, dd, d$        │
│    dd            Delete entire line                                │
│    x             Delete character under cursor                     │
│    p / P         Paste after/before cursor                         │
│    c             Change (delete + insert mode): cw, cc, c$         │
│    r<char>       Replace single character                          │
│    ~             Toggle case                                       │
│    . (dot)       Repeat last command                               │
├────────────────────────────────────────────────────────────────────┤
│  VISUAL MODE OPERATIONS                                            │
│    v + motion    Select text, then:                                │
│      y           Yank selection                                    │
│      d           Delete selection                                  │
│      c           Change selection                                  │
│      >  /  <     Indent/unindent                                   │
│      =           Auto-indent                                       │
├────────────────────────────────────────────────────────────────────┤
│  UNDO / REDO                                                       │
│    u             Undo                                              │
│    Ctrl+r        Redo                                              │
├────────────────────────────────────────────────────────────────────┤
│  SEARCH & REPLACE                                                  │
│    /<pattern>    Search forward                                    │
│    ?<pattern>    Search backward                                   │
│    n / N         Next/prev match                                   │
│    *             Search word under cursor                          │
│    :%s/old/new/g Replace all in file                               │
│    :s/old/new/g  Replace all in line                               │
├────────────────────────────────────────────────────────────────────┤
│  COPY PATHS                                                        │
│    <leader>cr    Copy relative path                                │
│    <leader>cA    Copy absolute path                                │
│    <leader>cf    Copy filename only                                │
│    <leader>cu    Copy GitHub URL (prompts for branch)              │
│    <leader>cU    Copy GitHub URL (current branch)                  │
│    v<leader>cu   Copy GitHub URL with line range                   │
├────────────────────────────────────────────────────────────────────┤
│  GIT                                                               │
│    <leader>gg    Open LazyGit                                      │
│    <leader>gf    LazyGit file history                              │
│    <leader>gd    Open diff view                                    │
│    <leader>gh    File commit history                               │
│    <leader>gq    Close diff view                                   │
│    ]c / [c       Next/prev git hunk                                │
│    <leader>hp    Preview hunk                                      │
│    <leader>hb    Blame line                                        │
│    <leader>hs    Stage hunk                                        │
│    <leader>hr    Reset hunk                                        │
├────────────────────────────────────────────────────────────────────┤
│  BUFFERS/TABS                                                      │
│    <Tab>         Next buffer                                       │
│    <S-Tab>       Previous buffer                                   │
│    <leader>bc    Close current buffer                              │
│    <leader>bp    Pick buffer to close                              │
├────────────────────────────────────────────────────────────────────┤
│  LSP                                                               │
│    Ctrl+click    Go to definition (mouse)                          │
│    gd            Go to definition                                  │
│    gD            Go to declaration                                 │
│    gi            Go to implementation                              │
│    gr            Go to references                                  │
│    K             Hover documentation                               │
│    <leader>rn    Rename symbol                                     │
│    <leader>ca    Code action                                       │
│    <leader>f     Format file                                       │
│    [d / ]d       Prev/next diagnostic                              │
├────────────────────────────────────────────────────────────────────┤
│  WINDOWS & SPLITS                                                  │
│    :sp           Horizontal split                                  │
│    :vsp          Vertical split                                    │
│    Ctrl+w h/j/k/l  Navigate splits                                 │
│    Ctrl+w =      Equal size splits                                 │
│    Ctrl+w _      Maximize height                                   │
│    Ctrl+w |      Maximize width                                    │
│    :q            Close window                                      │
├────────────────────────────────────────────────────────────────────┤
│  SAVE & QUIT                                                       │
│    :w            Save                                              │
│    :q            Quit                                              │
│    :wq / :x      Save and quit                                     │
│    :q!           Quit without saving                               │
│    :wa           Save all buffers                                  │
├────────────────────────────────────────────────────────────────────┤
│  Press q or <Esc> to close    │    Press j/k to scroll             │
╰────────────────────────────────────────────────────────────────────╯
]]

vim.keymap.set("n", "<leader>?", function()
  local buf = vim.api.nvim_create_buf(false, true)
  local lines = vim.split(help_content, "\n")
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.api.nvim_buf_set_option(buf, "modifiable", false)
  vim.api.nvim_buf_set_option(buf, "bufhidden", "wipe")

  local width = 72
  local height = math.min(#lines, vim.o.lines - 4)
  vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    width = width,
    height = height,
    col = math.floor((vim.o.columns - width) / 2),
    row = math.floor((vim.o.lines - height) / 2),
    style = "minimal",
    border = "rounded",
  })

  -- Keymaps for the help window
  local opts = { noremap = true, silent = true, buffer = buf }
  vim.keymap.set("n", "q", ":close<CR>", opts)
  vim.keymap.set("n", "<Esc>", ":close<CR>", opts)
  vim.keymap.set("n", "j", "j", opts)
  vim.keymap.set("n", "k", "k", opts)
  vim.keymap.set("n", "<C-d>", "<C-d>", opts)
  vim.keymap.set("n", "<C-u>", "<C-u>", opts)
end, { desc = "Show shortcuts help" })

-- Load plugins
require("lazy").setup("plugins")
