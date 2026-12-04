---@type LazySpec
return {
  {
    "olimorris/codecompanion.nvim",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-treesitter/nvim-treesitter",
      {
        "AstroNvim/astrocore",
        ---@param opts AstroCoreOpts
        opts = function(_, opts)
          local maps = opts.mappings
          local prefix = "<Leader>a"

          maps.n[prefix] = { desc = "AI (CodeCompanion)" }
          maps.v[prefix] = { desc = "AI (CodeCompanion)" }

          maps.n[prefix .. "c"] = { "<cmd>CodeCompanionChat Toggle<cr>", desc = "Toggle Chat" }
          maps.v[prefix .. "c"] = { "<cmd>CodeCompanionChat Toggle<cr>", desc = "Toggle Chat" }
          maps.n[prefix .. "p"] = { "<cmd>CodeCompanionActions<cr>", desc = "Action Palette" }
          maps.v[prefix .. "p"] = { "<cmd>CodeCompanionActions<cr>", desc = "Action Palette" }
          maps.n[prefix .. "i"] = { "<cmd>CodeCompanion<cr>", desc = "Inline Assistant" }
          maps.v[prefix .. "i"] = { ":CodeCompanion ", desc = "Inline Assistant" }
          maps.v[prefix .. "a"] = { "<cmd>CodeCompanionChat Add<cr>", desc = "Add Selection to Chat" }
        end,
      },
    },
    cmd = {
      "CodeCompanion",
      "CodeCompanionActions",
      "CodeCompanionChat",
      "CodeCompanionCmd",
    },
    opts = {
      adapters = {
        http = {
          vllm = function()
            return require("codecompanion.adapters").extend("openai_compatible", {
              name = "vllm",
              formatted_name = "vLLM",
              env = {
                -- Replace with your vLLM server URL (no trailing slash)
                url = "VVLM_API_BASE",
                api_key = "VLLM_API_KEY",
                chat_url = "/v1/chat/completions",
                models_endpoint = "/v1/models",
              },
              schema = {
                model = {
                  -- Must match the exact model ID served by vLLM
                  default = "qwen",
                },
              },
              handlers = {
                form_messages = function(self, messages)
                  local system_parts = {}
                  local other_messages = {}

                  for _, msg in ipairs(messages) do
                    if msg.role == "system" then
                      if type(msg.content) == "string" and msg.content ~= "" then
                        table.insert(system_parts, msg.content)
                      end
                    else
                      table.insert(other_messages, msg)
                    end
                  end

                  local cleaned = {}
                  if #system_parts > 0 then
                    table.insert(cleaned, {
                      role = "system",
                      content = table.concat(system_parts, "\n\n"),
                    })
                  end

                  for _, msg in ipairs(other_messages) do
                    table.insert(cleaned, msg)
                  end

                  local parent = require("codecompanion.adapters").resolve "openai_compatible"
                  return parent.handlers.form_messages(self, cleaned)
                end,
              },
            })
          end,
        },
      },
      interactions = {
        chat = {
          adapter = "vllm",
        },
        inline = {
          adapter = "vllm",
        },
      },
    },
  },
  -- Optional: nicer markdown rendering inside the chat buffer if you use render-markdown
  {
    "MeanderingProgrammer/render-markdown.nvim",
    optional = true,
    opts = function(_, opts)
      opts.file_types = opts.file_types or { "markdown" }
      opts.file_types = require("astrocore").list_insert_unique(opts.file_types, { "codecompanion" })
    end,
  },
}
