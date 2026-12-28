local function shell(cmd)
  local f = io.popen(cmd)
  local out = f and f:read("*a") or ""
  if f then
    f:close()
  end
  return (out:gsub("\n$", ""))
end

local hostname = shell("hostname")
local username = shell("whoami")

return {
  cmd = { "nixd" },
  filetypes = { "nix" },
  root_markers = { "flake.nix", ".git" },
  settings = {
    nixd = {
      nixpkgs = {
        expr = "import <nixpkgs> { }",
      },
      formatting = {
        command = { "nixfmt" },
      },
      options = {
        nixos = {
          expr = '(builtins.getFlake ("git+file://" + toString ./.)).nixosConfigurations.'
            .. hostname
            .. ".options",
        },
        home_manager = {
          expr = '(builtins.getFlake ("git+file://" + toString ./.)).homeConfigurations."'
            .. username
            .. "@"
            .. hostname
            .. '".options',
        },
      },
    },
  },
}
