return {
    'iamcco/markdown-preview.nvim',
    cmd = { 'MarkdownPreviewToggle', 'MarkdownPreview', 'MarkdownPreviewStop' },
    ft = { 'markdown' },
    -- a shell build, so lazy.nvim waits for the download to finish
    build = 'cd app && ./install.sh',
}
