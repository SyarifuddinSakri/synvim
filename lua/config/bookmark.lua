
-- Log bookmark namespace
local bookmark_ns = vim.api.nvim_create_namespace("log_bookmarks")

-- Configure sign column
vim.opt.signcolumn = "yes"

-- Bookmark toggle function
function LogBookmark()
    local bufnr = vim.api.nvim_get_current_buf()
    local lnum = vim.fn.line(".")
    local row = lnum - 1

    local items = vim.fn.getqflist()
    local found = false

    -- Check whether current line is already bookmarked
    for i, item in ipairs(items) do
        if item.bufnr == bufnr and item.lnum == lnum then
            table.remove(items, i)
            found = true
            break
        end
    end

    if found then
        -- Remove sign
        local marks = vim.api.nvim_buf_get_extmarks(
            bufnr,
            bookmark_ns,
            { row, 0 },
            { row, -1 },
            {}
        )

        for _, mark in ipairs(marks) do
            vim.api.nvim_buf_del_extmark(bufnr, bookmark_ns, mark[1])
        end

        print("Bookmark removed")
    else
        -- Add bookmark
        table.insert(items, {
            bufnr = bufnr,
            lnum = lnum,
            col = 1,
            text = vim.fn.getline("."),
            valid = 1,
        })

        -- Add left-side sign
        vim.api.nvim_buf_set_extmark(
            bufnr,
            bookmark_ns,
            row,
            0,
            {
                sign_text = "●",
                sign_hl_group = "DiagnosticSignInfo",
                priority = 100,
            }
        )

        print("Bookmark added")
    end

    -- Sort by buffer, then line number
    table.sort(items, function(a, b)
        if a.bufnr ~= b.bufnr then
            return a.bufnr < b.bufnr
        end
        return a.lnum < b.lnum
    end)

    -- Update Quickfix list
    vim.fn.setqflist({}, "r", {
        items = items,
        title = "Log Bookmarks",
    })
end


-- Get bookmark line numbers in current buffer
local function GetBookmarkLines()
    local bufnr = vim.api.nvim_get_current_buf()
    local marks = vim.api.nvim_buf_get_extmarks(
        bufnr,
        bookmark_ns,
        0,
        -1,
        {}
    )

    local lines = {}

    for _, mark in ipairs(marks) do
        table.insert(lines, mark[2] + 1)
    end

    table.sort(lines)

    return lines
end

-- Quickfix navigation mappings
vim.keymap.set("n", "]m", "<cmd>cnext<CR>",
    { desc = "Next quickfix entry" })

vim.keymap.set("n", "[m", "<cmd>cprev<CR>",
    { desc = "Previous quickfix entry" })
    --
-- Key mappings
vim.keymap.set("n", "<leader>m", LogBookmark,
    { desc = "Toggle log bookmark" })

vim.keymap.set("n", "<leader>M", "<cmd>copen<CR>",
    { desc = "Open log bookmarks" })

