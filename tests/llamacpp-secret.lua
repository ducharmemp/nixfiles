local source = vim.fn.system({ "nix", "eval", "--raw", "--no-update-lock-file", '.#homeConfigurations."matt@rincewind".config.programs.nixvim.extraConfigLua' })
assert(vim.v.shell_error == 0, source)
local setup
for candidate in source:gmatch('(require%("straps_suite"%)%.setup%b())') do
  if candidate:find("llamacpp_base_url", 1, true) then setup = candidate end
end
assert(setup, "host-specific straps suite setup missing")
local mutation = vim.env.LLAMACPP_TEST_MUTATION
if mutation == "trim" then setup = setup:gsub("vim.trim", "tostring") end
if mutation == "expand" then setup = setup:gsub("vim.fn.expandcmd", "tostring") end
if mutation == "missing" then
  setup = setup:gsub("vim.fn.readfile", "(function(path) if vim.fn.filereadable(path) == 0 then return {} end return vim.fn.readfile(path) end)")
end
local directory = vim.fn.tempname()
local original_runtime = vim.env.XDG_RUNTIME_DIR
local original_suite = package.loaded.straps_suite
local configured
package.loaded.straps_suite = { setup = function(config) configured = config end }
vim.env.XDG_RUNTIME_DIR = directory
vim.fn.mkdir(directory .. "/agenix", "p")
local path = directory .. "/agenix/llamacpp-url"
local ok, err = pcall(function()
  vim.fn.writefile({ "  http://example.invalid:8080  " }, path)
  local loaded, load_error = pcall(assert(loadstring(setup)))
  assert(loaded, "runtime URL read, expansion or trim failed: " .. tostring(load_error))
  assert(configured.core.llamacpp_base_url == "http://example.invalid:8080", "runtime URL read, expansion or trim failed")
  vim.fn.delete(path)
  local readable = pcall(assert(loadstring(setup)))
  assert(not readable, "missing secret must raise an error")
end)
vim.env.XDG_RUNTIME_DIR = original_runtime
package.loaded.straps_suite = original_suite
vim.fn.delete(directory, "rf")
if not ok then error(err) end
print("llamacpp secret tests passed")
