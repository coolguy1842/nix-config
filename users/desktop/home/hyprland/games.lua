local EForcingGameMode = Enum { "NotForcing", "ForcingOn", "ForcingOff" }
local forcingGameMode = EForcingGameMode.NotForcing

local gameModeEnabled = false
local function setGameModeEnabled(enabled, showStatus)
    if gameModeEnabled == enabled or type(enabled) ~= "boolean" then
        return
    end

    gameModeEnabled = enabled
    hl.monitor({ output = MAIN_MONITOR, scale = gameModeEnabled and 1.0 or MAIN_MONITOR_DEFAULT_SCALING, vrr = gameModeEnabled and 1 or 0 })
    hl.timer(function() UpdateSecondMonitorPosition() end, {timeout = 25, type = "oneshot"})

    if showStatus ~= false then
        switch(gameModeEnabled)
            .case(true, function() hl.notification.create({ text = "Game Mode Enabled", timeout = 1500, color = "#62BE5EFF" }) end)
            .case(false, function() hl.notification.create({ text = "Game Mode Disabled", timeout = 1500, color = "#C45C5CFF" }) end)
            .process()
    end
end

-- initialClass, should only be needed if game doesnt have game tag, follows lua pattern matching
local windowGameOverrides = {
    "^gamescope$",
    "^steam_app_%d+$",
    "^Minecraft.*$"
}

local windowValidContentTypes = {
    "game",
    "video"
}

local function shouldEnableGameMode(workspace)
    if workspace == nil then
        return false
    end

    local window = workspace.fullscreen_window
    return (
        window ~= nil and window.fullscreen ~= 0 and
        (
            HasValue(windowValidContentTypes, window.content_type) or
            HasValueMatchingPattern(windowGameOverrides, window.initial_class)
        )
    )
end

local function checkGameActive()
    if forcingGameMode ~= EForcingGameMode.NotForcing then
        return
    end

    local monitor = hl.get_monitor(MAIN_MONITOR)
    setGameModeEnabled(
        monitor ~= nil and
        (
            shouldEnableGameMode(monitor.active_workspace) or
            shouldEnableGameMode(monitor.active_special_workspace)
        )
    )
end

hl.on("workspace.active", checkGameActive)
hl.on("window.active", checkGameActive)
hl.on("window.fullscreen", checkGameActive)
hl.timer(checkGameActive, {timeout = 25, type = "oneshot"})

local function setGameModeForcing(mode)
    if forcingGameMode == mode then
        return
    end

    forcingGameMode = mode
    switch(forcingGameMode)
        .case(EForcingGameMode.NotForcing, function()
            hl.notification.create({ text = "Not Forcing Game Mode", timeout = 1500, color = "#C45C5CFF" })
            checkGameActive()
        end)
        .case(EForcingGameMode.ForcingOn, function()
            hl.notification.create({ text = "Forcing Game Mode On", timeout = 1500, color = "#62BE5EFF" })
            setGameModeEnabled(true, false)
        end)
        .case(EForcingGameMode.ForcingOff, function()
            hl.notification.create({ text = "Forcing Game Mode Off", timeout = 1500, color = "#C49C5C" })
            setGameModeEnabled(false, false)
        end)
        .process()
end

hl.bind(MAIN_MODIFIER .. " + F1", function()
    setGameModeForcing(EForcingGameMode.next(forcingGameMode))
end)

-- vr mode
VR_MODE_SOURCE = "alsa_input.usb-Sony_PlayStation__VR2-01.mono-fallback"
local EForcingVRMode = Enum { "NotForcing", "ForcingOn", "ForcingOff" }
local forcingVRMode = EForcingVRMode.NotForcing

local changingVRMode = false
local vrModePrevSink = nil
local vrModePrevSource = nil
local vrModeEnabled = false

local function cleanupVRMode()
    local after = function()
        hl.exec_cmd("pactl unload-module module-combine-sink")

        vrModeEnabled = false
        vrModePrevSink = nil

        changingVRMode = false
    end

    if vrModePrevSource ~= nil then
        hl.exec_cmd(string.format("pactl set-default-source \"%s\"", vrModePrevSource))
    end

    if vrModePrevSink ~= nil then
        -- needs timer to not cut out audio
        hl.exec_cmd(string.format("pactl set-default-sink \"%s\"", vrModePrevSink))
        hl.timer(after, {timeout = 25, type = "oneshot"})
    else
        after()
    end
end

local function setVRModeEnabled(enabled, showStatus)
    if vrModeEnabled == enabled or type(enabled) ~= "boolean" then
        return
    end

    if changingVRMode then
        hl.timer(function () setVRModeEnabled(enabled, showStatus) end, {timeout = 25, type = "oneshot"})
        return
    end

    vrModeEnabled = enabled
    changingVRMode = true
    switch(vrModeEnabled)
        .case(true, function()
            vrModePrevSink = execWithOutput("pactl get-default-sink")
            vrModePrevSource = execWithOutput("pactl get-default-source")

            hl.exec_cmd("pactl load-module module-combine-sink")
            hl.exec_cmd("pactl set-default-sink \"combined\"")
            hl.exec_cmd(string.format("pactl set-default-source \"%s\"", VR_MODE_SOURCE))

            hl.timer(function ()
                -- make sure option gets set
                hl.exec_cmd("pactl set-default-sink \"combined\"")
                changingVRMode = false
            end, {timeout = 25, type = "oneshot"})

        end)
        .case(false, cleanupVRMode)
        .process()

    if showStatus ~= false then
        switch(vrModeEnabled)
            .case(true, function() hl.notification.create({ text = "VR Mode Enabled", timeout = 1500, color = "#62BE5EFF" }) end)
            .case(false, function() hl.notification.create({ text = "VR Mode Disabled", timeout = 1500, color = "#C45C5CFF" }) end)
            .process()
    end
end

-- SteamVR detection requires steamvr window to be enabled
local function checkVRActive()
    if forcingGameMode ~= EForcingGameMode.NotForcing then
        return
    end

    -- no other detection mechanisms are done, probably should look at active processes, instead of windows
    local steamVRWindow = hl.get_window("class:vrmonitor")
    setVRModeEnabled(steamVRWindow ~= nil)
end

local function setVRModeForcing(mode)
    if forcingVRMode == mode then
        return
    end

    forcingVRMode = mode
    switch(forcingVRMode)
        .case(EForcingVRMode.NotForcing, function()
            hl.notification.create({ text = "Not Forcing VR Mode", timeout = 1500, color = "#C45C5CFF" })
            checkVRActive()
        end)
        .case(EForcingVRMode.ForcingOn, function()
            hl.notification.create({ text = "Forcing VR Mode On", timeout = 1500, color = "#62BE5EFF" })
            setVRModeEnabled(true, false)
        end)
        .case(EForcingVRMode.ForcingOff, function()
            hl.notification.create({ text = "Forcing VR Mode Off", timeout = 1500, color = "#C49C5C" })
            setVRModeEnabled(false, false)
        end)
        .process()
end

hl.bind(MAIN_MODIFIER .. " + V", function()
    setVRModeForcing(EForcingVRMode.next(forcingVRMode))
end)

hl.on("window.open", checkVRActive)
hl.on("window.destroy", checkVRActive)

cleanupVRMode()
hl.timer(checkVRActive, {timeout = 25, type = "oneshot"})
