return {
    'iamcco/markdown-preview.nvim',
    cmd = { 'MarkdownPreviewToggle', 'MarkdownPreview', 'MarkdownPreviewStop' },
    ft = { 'markdown' },
    build = function()
        -- the install function only exists once the plugin is loaded
        require('lazy').load { plugins = { 'markdown-preview.nvim' } }
        vim.fn['mkdp#util#install']()
    end,
}
