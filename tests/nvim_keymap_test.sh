#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
config="$repo_root/stow/nvim/.config/nvim/init.lua"

test -f "$config"
nvim --headless --cmd "set rtp^=$repo_root/stow/nvim/.config/nvim" -u "$config" \
  '+lua local function mapped(mode, lhs) local item = vim.fn.maparg(lhs, mode, false, true); assert(item.lhs and item.lhs ~= "", "mapping ausente: " .. mode .. " " .. lhs) end; local ok, err = pcall(function() for _, lhs in ipairs({"<leader>w", "<leader>q", "<C-h>", "<C-j>", "<C-k>", "<C-l>", "<leader>ff", "<leader>fg", "<leader>cf", "<leader>tt", "<leader>ce", "<leader>cz", "<leader>cF", "<leader>cr", "<leader>cD", "<leader>ae", "<leader>ar", "<leader>af", "<leader>ax", "<leader>ad", "<leader>av"}) do mapped("n", lhs) end; local env = require("config.env"); if env.is_ci or env.is_aws then assert(vim.fn.maparg("<leader>db", "n") == "", "mapping DAP activo en CI/AWS") else mapped("n", "<leader>db") end; mapped("v", "<leader>av"); for _, name in ipairs({"CodexExplain", "CodexExplainRepo", "CodexFix", "CodexRefactor", "CodexDiff", "CodexVisual"}) do assert(vim.fn.exists(":" .. name) == 2, "comando ausente: " .. name) end end); if not ok then print(err); os.exit(1) end' \
  '+qa'

printf 'PASS: mappings y comandos Neovim estables\n'
