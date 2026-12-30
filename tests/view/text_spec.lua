local Text = require("lazy.view.text")

describe("view text", function()
  it("wraps by display width after a multibyte segment", function()
    local buf = vim.api.nvim_create_buf(false, true)
    local text = Text.new()
    text.padding = 2
    text.wrap = 6
    text:append("猫", "Normal")
    text:append("ab", "Normal", { wrap = true })
    text:append("x", "Normal", { wrap = true })
    text:render(buf)
    local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
    vim.api.nvim_buf_delete(buf, { force = true })
    assert.same({ "  猫ab", "  x" }, lines)
  end)
end)
