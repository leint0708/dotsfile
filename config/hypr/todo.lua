----------------
----  TODO  ----
----------------

-- Simple floating zero-UI ~/todo-list.md window at top-right (no auto-pin or auto-hide).

hl.window_rule({
    name  = "floating-todo",
    match = { class = "^floating-todo$" },

    float = true,
    size  = "560 400",
    move  = "monitor_w-window_w-15 45",
})

local M = {}

function M.toggle()
    hl.exec_cmd("$HOME/.config/hypr/scripts/todo.sh")
end

return M
