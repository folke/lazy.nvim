--# selene:allow(incorrect_standard_library_use)
local Async = require("lazy.async")
local Task = require("lazy.manage.task")

describe("task", function()
  local plugin = { name = "test", _ = {} }

  ---@type {done?:boolean, error:string?}
  local task_result = {}

  local opts = {
    ---@param task LazyTask
    on_done = function(task)
      task_result = { done = true, error = task.error }
    end,
  }

  before_each(function()
    task_result = {}
  end)

  it("simple function", function()
    local task = Task.new(plugin, "test", function() end, opts)
    assert(task:running())
    task:wait()
    assert(not task:running())
    assert(task_result.done)
  end)

  it("detects errors", function()
    local task = Task.new(plugin, "test", function()
      error("test")
    end, opts)
    assert(task:running())
    task:wait()
    assert(not task:running())
    assert(task_result.done)
    assert(task_result.error)
    assert(task:has_errors() and task:output(vim.log.levels.ERROR):find("test"))
  end)

  it("async", function()
    local running = true
    ---@async
    local task = Task.new(plugin, "test", function()
      Async.yield()
      running = false
    end, opts)
    assert(task:running())
    assert(running)
    assert(task:running())
    task:wait()
    assert(not running)
    assert(not task:running())
    assert(task_result.done)
    assert(not task:has_errors())
  end)

  it("spawn errors", function()
    local task = Task.new(plugin, "spawn_errors", function(task)
      task:spawn("foobar")
    end, opts)
    assert(task:running())
    task:wait()
    assert(not task:running())
    assert(task_result.done)
    assert(task:has_errors() and task:output(vim.log.levels.ERROR):find("Failed to spawn"), task:output())
  end)

  it("spawn", function()
    local task = Task.new(plugin, "test", function(task)
      task:spawn("echo", { args = { "foo" } })
    end, opts)
    assert(task:running())
    assert(task:running())
    task:wait()
    assert.same(task:output(), "foo")
    assert(task_result.done)
    assert(not task:has_errors())
  end)

  it("spawn 2x", function()
    local task = Task.new(plugin, "test", function(task)
      task:spawn("echo", { args = { "foo" } })
      task:spawn("echo", { args = { "bar" } })
    end, opts)
    assert(task:running())
    assert(task:running())
    task:wait()
    assert(task:output() == "foo\nbar" or task:output() == "bar\nfoo", task:output())
    assert(task_result.done)
    assert(not task:has_errors())
  end)

  it("git.log handles updated cleared before run", function()
    local GitTask = require("lazy.manage.task.git")
    local Manage = require("lazy.manage")
    local p = {
      name = "test-git-log",
      dir = vim.fn.getcwd(),
      _ = {
        updated = { from = "HEAD~1", to = "HEAD" },
      },
    }
    assert.is_false(GitTask.log.skip(p, { updated = true }))
    local task = Task.new(p, "log", GitTask.log.run, { updated = true })
    Manage.clear({ p })
    task:wait()
    assert.is_false(task:has_errors(), task:output(vim.log.levels.ERROR))
    assert.same("", task:output())
  end)

  it("git.log skips run when updated range is empty", function()
    local GitTask = require("lazy.manage.task.git")
    local p = {
      name = "test-git-log-noop",
      dir = vim.fn.getcwd(),
      _ = {
        updated = { from = "HEAD", to = "HEAD" },
      },
    }
    assert.is_true(GitTask.log.skip(p, { updated = true }))
    local task = Task.new(p, "log", GitTask.log.run, { updated = true })
    task:wait()
    assert.is_false(task:has_errors(), task:output(vim.log.levels.ERROR))
    assert.same("", task:output())
  end)
end)
