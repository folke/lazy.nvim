local Render = require("lazy.view.render")

describe("render", function()
  it("initializes locations before first update", function()
    local buf = vim.api.nvim_create_buf(false, true)
    local win = vim.api.nvim_get_current_win()
    vim.api.nvim_win_set_buf(win, buf)

    local render = Render.new({ win = win, buf = buf, win_opts = { width = 80 } })
    assert.same({}, render.locations)
    assert.is_nil(render:get_plugin())
    assert.is_nil(render:get_row({ name = "lazy.nvim" }))

    vim.api.nvim_buf_delete(buf, { force = true })
  end)
end)
