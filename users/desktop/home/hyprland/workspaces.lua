SPECIAL_WORKSPACES = {
    discord     = { key = "D", on_created_empty = ""                     },
    music       = { key = "S", on_created_empty = ""                     },
    email       = { key = "E", on_created_empty = ""                     },
    capturecard = { key = "C", on_created_empty = "CaptureCardRelay"     },
    windows     = { key = "G", on_created_empty = "looking-glass-client" },
}

-- special workspaces
for workspaceName, options in pairs(SPECIAL_WORKSPACES) do
    local name = "special:" .. workspaceName

    hl.workspace_rule({ workspace = name })

    hl.bind(string.format("%s + %s", MAIN_MODIFIER, options.key), hl.dsp.workspace.toggle_special(workspaceName))
    hl.bind(string.format("%s + SHIFT + %s", MAIN_MODIFIER, options.key), hl.dsp.window.move({ workspace = name }))
end

hl.on("workspace.created", function(ws)
    if ws.is_empty == false then
        return
    end

    -- strip special: out of the name
    local entry = SPECIAL_WORKSPACES[ws.name:sub(9)]
    if entry == nil then
        return
    end

    if entry.on_created_empty ~= nil and entry.on_created_empty:len() > 0 then
        hl.exec_cmd(entry.on_created_empty)
    end
end)
