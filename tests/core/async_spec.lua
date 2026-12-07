local Async = require("lazy.async")
local Util = require("lazy.core.util")

describe("async", function()
  it("runs and completes when waited on", function()
    local ran = false
    local async = Async.new(function()
      ran = true
    end)
    async:wait()
    assert.is_true(ran)
    assert.is_false(async:running())
  end)

  it("unblocks Async:wait() when Neovim is exiting", function()
    local orig_exiting = Util.exiting
    local exiting = false
    Util.exiting = function()
      return exiting
    end

    local ok, err = pcall(function()
      -- Already exiting before :wait()
      exiting = true
      local a1 = Async.new(function() end)
      assert.are.equal(a1, a1:wait())
      assert.is_true(a1:running())

      -- Becomes exiting while blocked inside :wait()
      exiting = false
      local a2 = Async.new(function()
        while not exiting do
          Async.yield()
        end
      end)
      vim.defer_fn(function()
        exiting = true
      end, 30)
      assert.are.equal(a2, a2:wait())
      assert.is_true(exiting)
    end)

    Util.exiting = orig_exiting
    Async.abort()
    assert.is_true(ok, err)
  end)
end)
