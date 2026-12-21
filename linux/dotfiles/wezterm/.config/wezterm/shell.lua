local M = {}

local candidates = {
  "/bin/zsh",
  "/usr/bin/zsh",
  "/usr/local/bin/zsh",
}

local function find_zsh()
  for _, path in ipairs(candidates) do
    local handle = io.open(path, "r")
    if handle then
      handle:close()
      return path
    end
  end

  return nil
end

function M.apply(config)
  local zsh = find_zsh()

  -- Without an explicit prog WezTerm falls back to the login shell in
  -- /etc/passwd, which is the right behaviour when zsh is not installed.
  if zsh then
    config.default_prog = { zsh, "-l" }
  end
end

return M
