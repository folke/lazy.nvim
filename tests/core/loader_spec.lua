local Loader = require("lazy.core.loader")

describe("loader deactivate", function()
  local tmpdir

  before_each(function()
    tmpdir = vim.fn.tempname()
    vim.fn.mkdir(tmpdir .. "/lua", "p")
  end)

  after_each(function()
    package.loaded["test_deact_mod"] = nil
    package.loaded["test_meta_mod"] = nil
    package.loaded["test_bool_mod"] = nil
    package.loaded["test_unloaded_mod"] = nil
    if tmpdir then
      vim.fn.delete(tmpdir, "rf")
    end
  end)

  it("calls deactivate when defined as a function on a loaded main module", function()
    local called_with
    package.loaded["test_deact_mod"] = {
      deactivate = function(p)
        called_with = p
      end,
    }
    local plugin = {
      name = "test_deact_mod",
      main = "test_deact_mod",
      dir = tmpdir,
      _ = { loaded = { time = 0 } },
    }
    Loader.deactivate(plugin)
    assert.are.equal(plugin, called_with)
    assert.is_nil(plugin._.loaded)
  end)

  it("does not trigger __index metamethods or call non-callable deactivate fields", function()
    local index_called = false
    package.loaded["test_meta_mod"] = setmetatable({}, {
      __index = function(_, key)
        index_called = true
        return { key = key }
      end,
    })
    local plugin = {
      name = "test_meta_mod",
      main = "test_meta_mod",
      dir = tmpdir,
      _ = { loaded = { time = 0 } },
    }
    assert.has_no.errors(function()
      Loader.deactivate(plugin)
    end)
    assert.is_false(index_called)
    assert.is_nil(plugin._.loaded)
  end)

  it("handles loaded modules returning non-table values and unloaded main modules", function()
    package.loaded["test_bool_mod"] = true
    local bool_plugin = {
      name = "test_bool_mod",
      main = "test_bool_mod",
      dir = tmpdir,
      _ = { loaded = { time = 0 } },
    }
    assert.has_no.errors(function()
      Loader.deactivate(bool_plugin)
    end)
    assert.is_nil(bool_plugin._.loaded)

    local loaded_on_deactivate = false
    package.preload["test_unloaded_mod"] = function()
      loaded_on_deactivate = true
      return {}
    end
    local unloaded_plugin = {
      name = "test_unloaded_mod",
      main = "test_unloaded_mod",
      dir = tmpdir,
      _ = { loaded = { time = 0 } },
    }
    Loader.deactivate(unloaded_plugin)
    package.preload["test_unloaded_mod"] = nil
    assert.is_false(loaded_on_deactivate)
    assert.is_nil(unloaded_plugin._.loaded)
  end)
end)
