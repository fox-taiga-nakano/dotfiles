local status, mason = pcall(require, "mason")
if (not status) then return end

mason.setup()

-- nvim だけが使うツールを mason で入れる
-- typescript-language-server は Claude Code も使うので mise 管理のまま (ここには含めない)
local tools = { "eslint_d" }

local registry = require("mason-registry")
registry.refresh(function()
  for _, name in ipairs(tools) do
    local ok, pkg = pcall(registry.get_package, name)
    if ok and not pkg:is_installed() then
      pkg:install()
    end
  end
end)
