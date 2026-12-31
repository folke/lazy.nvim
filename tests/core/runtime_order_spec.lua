local Loader = require("lazy.core.loader")

describe("loader runtime order", function()
  local tmpdir = ""

  before_each(function()
    tmpdir = vim.fn.tempname()
    vim.g.lazy_test_runtime_order = ""
  end)

  after_each(function()
    vim.g.lazy_test_runtime_order = nil
    vim.fn.delete(tmpdir, "rf")
  end)

  ---@param relative string
  local function create(relative)
    local path = tmpdir .. "/" .. relative
    vim.fn.mkdir(vim.fn.fnamemodify(path, ":h"), "p")
    local line = 'vim.g.lazy_test_runtime_order = vim.g.lazy_test_runtime_order .. "' .. relative .. ',"'
    if relative:sub(-4) == ".vim" then
      line = "lua " .. line
    end
    vim.fn.writefile({ line }, path)
  end

  for _, dir in ipairs({ "plugin", "ftdetect", "after/plugin" }) do
    it("sources Vimscript before Lua in " .. dir, function()
      for _, name in ipairs({ "a.lua", "z.vim", "b.vim", "sub/a.lua", "sub/c.vim", "c.lua" }) do
        create(dir .. "/" .. name)
      end
      Loader.source_runtime(tmpdir, dir)
      local expected = {}
      for _, name in ipairs({ "b.vim", "sub/c.vim", "z.vim", "a.lua", "c.lua", "sub/a.lua" }) do
        expected[#expected + 1] = dir .. "/" .. name
      end
      assert.are.same(expected, vim.split(vim.g.lazy_test_runtime_order, ",", { trimempty = true }))
    end)
  end
end)
