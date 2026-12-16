local Helpers = require("tests.helpers")
local Packspec = require("lazy.pkg.packspec")
local Util = require("lazy.util")

describe("packspec", function()
  before_each(function()
    Helpers.fs_rm("")
  end)

  ---@param pkg table
  local function get(pkg)
    local dir = Helpers.path("plugin")
    vim.fn.mkdir(dir, "p")
    Util.write_file(dir .. "/" .. Packspec.pkg_file, vim.json.encode(pkg))
    return Packspec.get({ name = "plugin", dir = dir, url = "https://github.com/user/plugin" })
  end

  it("reads dependencies as a map of url to version", function()
    local pkg = get({ dependencies = { ["https://github.com/user/plugin1"] = ">=1.0.0" } })
    assert(pkg)
    assert.same({ { url = "https://github.com/user/plugin1.git", version = ">=1.0.0" } }, pkg.spec)
  end)

  it("reads dependencies as a vim.pack manifest list", function()
    local pkg = get({
      dependencies = {
        { src = "https://codeberg.org/user/plugin1" },
        { src = "https://github.com/user/plugin2", version = ">=1.0.0" },
        { src = "https://github.com/user/plugin3", version = "'main'" },
      },
    })
    assert(pkg)
    assert.same({
      { url = "https://codeberg.org/user/plugin1" },
      { url = "https://github.com/user/plugin2.git", version = ">=1.0.0" },
      { url = "https://github.com/user/plugin3.git" },
    }, pkg.spec)
  end)
end)
