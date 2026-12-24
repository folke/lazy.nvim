local Util = require("lazy.util")

---@class PackSpecDependency
---@field src string
---@field version? string

---@class PackSpec
---@field dependencies? table<string, string>|PackSpecDependency[]
---@field lazy? LazyPluginSpec
---
local M = {}

M.pkg_file = "pkg.json"

---@param plugin LazyPlugin
---@return LazyPkg?
function M.get(plugin)
  local file = Util.norm(plugin.dir .. "/" .. M.pkg_file)
  if not Util.file_exists(file) then
    return
  end
  ---@type PackSpec
  local pkg = Util.try(function()
    return vim.json.decode(Util.read_file(file))
  end, "`" .. M.pkg_file .. "` for **" .. plugin.name .. "** has errors:")

  if not pkg then
    return
  end

  ---@type LazySpec
  local ret = {}
  if pkg.dependencies then
    for key, value in pairs(pkg.dependencies) do
      ---@type string?, string?
      local url, version = key, value
      if type(key) == "number" then
        -- `vim.pack` manifest: a list of `{ src, version? }` (see `:h vim.pack-manifest`)
        url, version = nil, nil
        if type(value) == "table" then
          url, version = value.src, value.version
        end
        -- a quoted version names a branch, tag or commit, which can't be told apart here
        if type(version) == "string" and version:match("^'.*'$") then
          version = nil
        end
      end
      if type(url) == "string" then
        -- HACK: Add `.git` to github urls
        if url:find("github") and not url:match("%.git$") then
          url = url .. ".git"
        end
        ret[#ret + 1] = { url = url, version = version }
      end
    end
  end
  local p = pkg.lazy
  if p then
    p.url = p.url or plugin.url
    p.dir = p.dir or plugin.dir
    ret[#ret + 1] = p
  end
  if pkg.lazy then
    ret[#ret + 1] = pkg.lazy
  end
  return {
    source = "lazy",
    file = M.pkg_file,
    spec = ret,
  }
end

return M
