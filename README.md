# draft.nvim

**draw** is a plugin for Neovim to improve the experience of writing prose.

> [!WARNING]  
> Project is still in early stage of development.

_Img: colorscheme: catppuccin-late_
<img width="1192" height="930" alt="basic" src="assets/basic.png" />

_Img: plugin: outline.nvim_
<img width="1192" height="930" alt="outline" src="assets/outline.png" />

_Img: plugin: zen-mode.nvim_
<img width="1192" height="930" alt="comments" src="assets/comments.png" />


## Idea

The plugin is designed to help writers by visual text formatting (indents, highlightx) and use characters (dashes and quotation marks) to create the most complete story draft possible. The text should have no additional formatting, with the rule:  **one line representing a single paragraph**.
~~Text should be fully portabled to other filetypes.~~

> [!NOTE]  
> The upcoming plan is to create a *converter* that removes all comments and other metadata from files to produce a clean .txt version for portability purposes.

## Features

- indents for better reading experince
- syntax for dialogues and quotes and in-file comments to distinguish it from actulal story
- auto repleacment for dashes and quotation marks
- fast/not distracting jumping through mulitple project files
- section and groups for createing a story context

```
  ┌────────────────main───────────────┐ ┌────────────────main───────────────┐  
  │                                   │ │                                   │  
  │ Story content:                    │ │   _Chapter I                      │  
  │ - narations                       │ │                                   │  
  │ - dialogues                       │ │       Neque porro quisquam est    │  
  │ - quotes                          │ │   qui dolorem ipsum quia dolor    │  
  │ - titles/asterisks                │ │   sit amet, consectetur, adipi    │  
  │                                   │ │   sci velit…                      │  
  │ Meta:                             │ │                ***                │  
  │ - free notes/comments             │ │       Lorem ipsum dolor sit am    │  
  │ - paragraph notes                 │ │   et, consectetur adipiscing e    │  
  │ - section headers                 │ │   lit. Proin diam odio, ultric    │  
  │ - story contexts                  │ │   ies sit amet sodales eu, mo…    │  
  │                                   │ │                                   │  
  ├───────────────footer──────────────┤ │   ~ markdown -----------------    │  
  │ - notes                           │ │                                   │  
  │ - todo-list                       │ │   # TODO:                         │  
  │ - outline                         │ │    - task 1                       │  
  │ - goals                           │ │    - task 2                       │  
  │ - etc.                            │ │                                   │  
  └───────────────────────────────────┘ └───────────────────────────────────┘  
```

## Requirements

- Neovim >= 0.10.0
- [tree-sitter-draft](https://github.com/anti-precog/tree-sitter-draft) parser for suport syntax and typography

## Installation

Install the plugin with lazy package manager:

### [lazy.nvim](https://github.com/folke/lazy.nvim)

Minimal setup:

```lua
{
    "anti-precog/draft.nvim",
    opts = {
    -- your configuration comes here
    -- or leave it empty to use the default settings
    -- refer to the configuration section below
    },
}
```

For proper lazy loading, it’s best to add the creation of the new file type in your neovim configuration:

Proposed (out of box) setup:
<details>
<summary>Installation snippet.</summary>

```lua
{
    "anti-precog/draft.nvim",
    ft = "draft",
    init = function()
        -- add filetype before lazy load
        vim.filetype.add({
            extension = {
                draft = "draft",
            },
        })
    end,
    opts = {
    -- your configuration comes here
    -- or leave it empty to use the default settings
    -- refer to the configuration section below
    },
}
```
</details>

## Configuration

Defualt options:

```lua
{
	-- Configuration for core module
	core = {
		repleace_dash = "--",
		repleace_ellipsis = "...",
		smart_quotes = true,
		move_by_visual_lines = true,
		auto_turn_page = true,

    	-- tree-sitter integration:
		skip_meta_lines = true,
		info_bar = true,
	},

	-- Configuration for typography module
	typography = {
		indent_size = 4,
		center_header = true,
		center_asterix = true,

    	-- tree-sitter integration:
		group_frames = true,
	},

}
```

## Suggestions for other plugins

- [zen-mode.nvim](https://github.com/folke/zen-mode.nvim) - to focus only on writing
- [indent-blankline.nvim](https://github.com/lukas-reineke/indent-blankline.nvim) - for better comment expose
- [catppucin](https://github.com/catppuccin/nvim) - syntax proposition 

### Sidebar extension
- [outline.nvim](https://github.com/hedyhli/outline.nvim) a sidebar with a tree-like outline of symbols from your story structure
    It can be integrated with external provider: [outline-draft-provider](https://github.com/anti-precog/outline-draft-provider.nvim)

