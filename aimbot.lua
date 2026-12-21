--[[
    uorkee hub by lev_usach
    Clean functional reconstruction of the WeAreDevs-obfuscated script.

    The VM obfuscator irreversibly removes the author's comments and original
    local-variable names. This file restores the observed behavior, constants,
    interface text, defaults, model-highlight ESP and aim routine.
]]

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local GuiService = game:GetService("GuiService")
local SoundService = game:GetService("SoundService")

local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()
local Camera = workspace.CurrentCamera
local RuntimeEnvironment = _G
pcall(function()
    if getgenv then
        RuntimeEnvironment = getgenv()
    end
end)

local previousDeathStatueCleanup = RuntimeEnvironment.uorkeeDeathStatueCleanup
if type(previousDeathStatueCleanup) == "function" then
    pcall(previousDeathStatueCleanup)
    RuntimeEnvironment.uorkeeDeathStatueCleanup = nil
end

local previousHitSoundCleanup = RuntimeEnvironment.uorkeeHitSoundCleanup
if type(previousHitSoundCleanup) == "function" then
    pcall(previousHitSoundCleanup)
    RuntimeEnvironment.uorkeeHitSoundCleanup = nil
end

local previousVictoryMusicCleanup = RuntimeEnvironment.uorkeeVictoryMusicCleanup
if type(previousVictoryMusicCleanup) == "function" then
    pcall(previousVictoryMusicCleanup)
    RuntimeEnvironment.uorkeeVictoryMusicCleanup = nil
end

do
    local previousAmbientCleanup = RuntimeEnvironment.uorkeeAmbientModeCleanup
    if type(previousAmbientCleanup) == "function" then
        pcall(previousAmbientCleanup)
    end
    RuntimeEnvironment.uorkeeAmbientModeCleanup = nil
    RuntimeEnvironment.uorkeeSetAmbientMode = nil
    RuntimeEnvironment.uorkeeUpdateAmbient = nil
    RuntimeEnvironment.uorkeeAmbientState = nil
end

if type(RuntimeEnvironment.uorkeeBoundaryCleanup) == "function" then
    pcall(RuntimeEnvironment.uorkeeBoundaryCleanup)
end
RuntimeEnvironment.uorkeeBoundaryCleanup = nil
RuntimeEnvironment.uorkeeBoundaryState = nil
RuntimeEnvironment.uorkeeSetBoundaryESP = nil

do
    local previousMovementCleanup = RuntimeEnvironment.uorkeeMovementCleanup
    if type(previousMovementCleanup) == "function" then
        pcall(previousMovementCleanup)
    end
    RuntimeEnvironment.uorkeeMovementCleanup = nil
    RuntimeEnvironment.uorkeeMovementState = nil
end

do
    local previousThirdPersonCleanup = RuntimeEnvironment.uorkeeThirdPersonCleanup
    if type(previousThirdPersonCleanup) == "function" then
        pcall(previousThirdPersonCleanup)
    end
    RuntimeEnvironment.uorkeeThirdPersonCleanup = nil
    RuntimeEnvironment.uorkeeThirdPersonState = nil
end

do
    local previousAntiZoomCleanup = RuntimeEnvironment.uorkeeAntiZoomCleanup
    if type(previousAntiZoomCleanup) == "function" then
        pcall(previousAntiZoomCleanup)
    end
    RuntimeEnvironment.uorkeeAntiZoomCleanup = nil
    RuntimeEnvironment.uorkeeAntiZoomState = nil
end

do
    local previousCustomScopeCleanup = RuntimeEnvironment.uorkeeCustomScopeCleanup
    if type(previousCustomScopeCleanup) == "function" then
        pcall(previousCustomScopeCleanup)
    end
    RuntimeEnvironment.uorkeeCustomScopeCleanup = nil
    RuntimeEnvironment.uorkeeCustomScopeState = nil
end

do
    local previousCombatNotificationsCleanup = RuntimeEnvironment.uorkeeCombatNotificationsCleanup
    if type(previousCombatNotificationsCleanup) == "function" then
        pcall(previousCombatNotificationsCleanup)
    end
    RuntimeEnvironment.uorkeeCombatNotificationsCleanup = nil
    RuntimeEnvironment.uorkeeCombatNotificationsState = nil
end

local function findRuntimeFunction(...)
    for index = 1, select("#", ...) do
        local name = select(index, ...)
        local candidate
        pcall(function()
            candidate = RuntimeEnvironment[name]
        end)
        if type(candidate) == "function" then
            return candidate
        end
    end
end

local SetHiddenProperty = findRuntimeFunction("sethiddenproperty", "set_hidden_property")
local ReadFile = findRuntimeFunction("readfile", "read_file")
local WriteFile = findRuntimeFunction("writefile", "write_file")
local DeleteFile = findRuntimeFunction("delfile", "deletefile", "delete_file")
local IsFile = findRuntimeFunction("isfile", "is_file")
local MakeFolder = findRuntimeFunction("makefolder", "make_folder")
local IsFolder = findRuntimeFunction("isfolder", "is_folder")

local function cleanupRuntime(prefix)
    local fakeLagRootKey = prefix .. "FakeLagRoot"
    local fakeLagSetterKey = prefix .. "FakeLagSetter"
    local fakeLagRoot = RuntimeEnvironment[fakeLagRootKey]
    if fakeLagRoot then
        local previousSetter = RuntimeEnvironment[fakeLagSetterKey] or SetHiddenProperty
        if type(previousSetter) == "function" then
            pcall(previousSetter, fakeLagRoot, "NetworkIsSleeping", false)
        end
        RuntimeEnvironment[fakeLagRootKey] = nil
        RuntimeEnvironment[fakeLagSetterKey] = nil
    end

    local jumpConnectionKey = prefix .. "InfiniteJumpConnection"
    local jumpConnection = RuntimeEnvironment[jumpConnectionKey]
    if jumpConnection then
        pcall(function() jumpConnection:Disconnect() end)
        RuntimeEnvironment[jumpConnectionKey] = nil
    end

    local inputConnectionsKey = prefix .. "InputConnections"
    local inputConnections = RuntimeEnvironment[inputConnectionsKey]
    if type(inputConnections) == "table" then
        for _, connection in ipairs(inputConnections) do
            pcall(function() connection:Disconnect() end)
        end
        RuntimeEnvironment[inputConnectionsKey] = nil
    end

    local cameraConnectionsKey = prefix .. "CustomCameraConnections"
    local cameraConnections = RuntimeEnvironment[cameraConnectionsKey]
    if type(cameraConnections) == "table" then
        for _, connection in ipairs(cameraConnections) do
            pcall(function() connection:Disconnect() end)
        end
        RuntimeEnvironment[cameraConnectionsKey] = nil
    end

    local spinHumanoidKey = prefix .. "SpinHumanoid"
    local spinAutoRotateKey = prefix .. "SpinAutoRotate"
    local spinHumanoid = RuntimeEnvironment[spinHumanoidKey]
    if spinHumanoid then
        pcall(function()
            spinHumanoid.AutoRotate = RuntimeEnvironment[spinAutoRotateKey]
        end)
        RuntimeEnvironment[spinHumanoidKey] = nil
        RuntimeEnvironment[spinAutoRotateKey] = nil
    end

    local spinRootKey = prefix .. "SpinRoot"
    local spinVelocityKey = prefix .. "SpinAngularVelocity"
    local spinRoot = RuntimeEnvironment[spinRootKey]
    if spinRoot then
        pcall(function()
            spinRoot.AssemblyAngularVelocity =
                RuntimeEnvironment[spinVelocityKey] or Vector3.new(0, 0, 0)
        end)
        RuntimeEnvironment[spinRootKey] = nil
        RuntimeEnvironment[spinVelocityKey] = nil
    end
end

-- Clean both the current build and the pre-rebrand build on reinjection.
cleanupRuntime("uorkee")
cleanupRuntime("Kesici")

local previousCameraSettings = RuntimeEnvironment.uorkeeOriginalCameraSettings
    or RuntimeEnvironment.KesiciOriginalCameraSettings
if type(previousCameraSettings) == "table" then
    pcall(function()
        local restoredCamera = workspace.CurrentCamera or Camera
        LocalPlayer.CameraMinZoomDistance = 0.5
        LocalPlayer.CameraMaxZoomDistance = previousCameraSettings.MaxZoom
        LocalPlayer.CameraMinZoomDistance = previousCameraSettings.MinZoom
        LocalPlayer.CameraMode = previousCameraSettings.CameraMode
        if previousCameraSettings.OcclusionMode then
            LocalPlayer.DevCameraOcclusionMode = previousCameraSettings.OcclusionMode
        end
        if restoredCamera then
            restoredCamera.CameraType = previousCameraSettings.CameraType
            restoredCamera.CameraSubject = previousCameraSettings.CameraSubject
        end
        UserInputService.MouseBehavior = previousCameraSettings.MouseBehavior
        UserInputService.MouseIconEnabled = previousCameraSettings.MouseIconEnabled
    end)
end
RuntimeEnvironment.uorkeeOriginalCameraSettings = nil
RuntimeEnvironment.KesiciOriginalCameraSettings = nil

for _, guiName in ipairs({"uorkeeHub", "KesiciHubV2"}) do
    local oldGui = CoreGui:FindFirstChild(guiName)
    if oldGui then oldGui:Destroy() end
end

pcall(function()
    for _, prefix in ipairs({"uorkee", "Kesici"}) do
        RunService:UnbindFromRenderStep(prefix .. "ESP")
        RunService:UnbindFromRenderStep(prefix .. "Aimlock")
        RunService:UnbindFromRenderStep(prefix .. "Triggerbot")
        RunService:UnbindFromRenderStep(prefix .. "TeleportBind")
        RunService:UnbindFromRenderStep(prefix .. "BackstabTeleport")
        RunService:UnbindFromRenderStep(prefix .. "ForceThirdPerson")
        RunService:UnbindFromRenderStep(prefix .. "AntiZoom")
        RunService:UnbindFromRenderStep(prefix .. "CustomScope")
        RunService:UnbindFromRenderStep(prefix .. "SpinBot")
        RunService:UnbindFromRenderStep(prefix .. "MovementBypass")
        RunService:UnbindFromRenderStep(prefix .. "FakeLag")
        RunService:UnbindFromRenderStep(prefix .. "MenuFX")
        RunService:UnbindFromRenderStep(prefix .. "AmbientMode")
    end
end)

local Settings = {
    TeamCheck = false,

    ESPEnabled = true,
    NamesESP = true,
    BoundaryESPEnabled = true,
    DeathStatueEnabled = true,
    DeathStatueText = "REST IN NEON — {player}",
    CustomScopeEnabled = true,
    FinalKillcamEnabled = true,

    AimbotEnabled = true,
    TriggerbotEnabled = true,
    TriggerDelay = 0.001,
    CombatNotificationsEnabled = true,
    HitSoundEnabled = true,
    HitSoundVolume = 0.65,
    HitSoundPitch = 1.0,
    HitSoundUseCustom = false,
    HitSoundCustomId = "",
    KillSoundEnabled = true,
    KillSoundVolume = 0.8,
    KillSoundPitch = 0.72,
    KillSoundUseCustom = false,
    KillSoundCustomId = "",
    VictoryMusicEnabled = true,
    VictoryMusicVolume = 0.65,
    VictoryMusicId1 = "",
    VictoryMusicStartOffset1 = 0,
    VictoryMusicId2 = "",
    VictoryMusicStartOffset2 = 0,
    VictoryMusicId3 = "",
    VictoryMusicStartOffset3 = 0,
    VictoryMusicId4 = "",
    VictoryMusicStartOffset4 = 0,
    VictoryMusicId5 = "",
    VictoryMusicStartOffset5 = 0,
    AmbientModeEnabled = true,
    AmbientTintStrength = 0.24,
    AmbientParticleRate = 34,
    NoclipEnabled = false,
    FlyEnabled = false,
    FlySpeed = 90,
    InfiniteJumpEnabled = true,
    ForceThirdPersonEnabled = false,
    ThirdPersonDistance = 8,
    FakeLagEnabled = true,
    FakeLagHold = 0.25,
    FakeLagRelease = 0.04,
    WallCheck = true,
    AimSpeed = 10,

    MenuOpacity = 0.0,
    FeatureHUDX = 82,
    FeatureHUDY = 18,
    Red = 28,
    Green = 30,
    Blue = 234,
    MenuKey = Enum.KeyCode.RightShift,
    TeleportKey = Enum.KeyCode.T,
    TeleportBindMode = "Hold",
    BackstabTeleportKey = Enum.KeyCode.B,
    BackstabTeleportBindMode = "Hold",
    AimbotKey = Enum.KeyCode.Q,
    AimbotBindMode = "Toggle",
    TriggerbotKey = Enum.KeyCode.E,
    TriggerbotBindMode = "Toggle",
    NoclipKey = Enum.KeyCode.N,
    NoclipBindMode = "Toggle",
    FlyKey = Enum.KeyCode.F,
    FlyBindMode = "Toggle",
    ThirdPersonKey = Enum.KeyCode.H,
    EmoteKey = Enum.KeyCode.G,
    DanceIndex = 1,
    TrailHead = false,
    TrailLeftHand = false,
    TrailRightHand = false,
    TrailLeftFoot = false,
    TrailRightFoot = false,
    ThirdPersonBindMode = "Toggle",
    TeleportOffset = 3,
    TeleportWhitelist = {"fffdtrrrr","rivalsmaster_new"
    },
}

local ConfigRoot = "uorkeeHub"
local ConfigFolder = ConfigRoot .. "/configs"
local ConfigStatePath = ConfigRoot .. "/config_state.json"
local LegacyConfigRoot = "KesiciHub"
local LegacyConfigFolder = LegacyConfigRoot .. "/configs"
local LegacyConfigStatePath = LegacyConfigRoot .. "/config_state.json"
local ConfigState = {
    ActiveConfig = "default",
    AutoSave = true,
    LoadSection = "All",
}
local ConfigControls = {}
local ConfigApplying = false
local ConfigStatusLabel
local refreshKeyButtons
local autoSaveRevision = 0
local ConfigSessionToken = {}
RuntimeEnvironment.uorkeeConfigSessionToken = ConfigSessionToken
local TeleportBindHeld = false
local TeleportBindToggled = false
RuntimeEnvironment.uorkeeBackstabState = {Held = false, Toggled = false, Target = nil}
local AimbotBindHeld = false
local TriggerbotBindHeld = false
local nextTeleportBindAt = 0
local stopVictoryMusic
local updateVictoryMusicVolume
local updateVictoryMusicOffset
local requestVictoryMusicEvaluation

local ConfigKeys = {
    "TeamCheck",
    "ESPEnabled", "NamesESP", "BoundaryESPEnabled", "DeathStatueEnabled", "DeathStatueText",
    "CustomScopeEnabled",
    "AimbotEnabled", "TriggerbotEnabled", "TriggerDelay",
    "CombatNotificationsEnabled",
    "HitSoundEnabled", "HitSoundVolume", "HitSoundPitch",
    "HitSoundUseCustom", "HitSoundCustomId",
    "KillSoundEnabled", "KillSoundVolume", "KillSoundPitch",
    "KillSoundUseCustom", "KillSoundCustomId",
    "VictoryMusicEnabled", "VictoryMusicVolume",
    "VictoryMusicId1", "VictoryMusicStartOffset1",
    "VictoryMusicId2", "VictoryMusicStartOffset2",
    "VictoryMusicId3", "VictoryMusicStartOffset3",
    "VictoryMusicId4", "VictoryMusicStartOffset4",
    "VictoryMusicId5", "VictoryMusicStartOffset5",
    "AmbientModeEnabled", "AmbientTintStrength", "AmbientParticleRate",
    "NoclipEnabled", "FlyEnabled", "FlySpeed", "InfiniteJumpEnabled",
    "ForceThirdPersonEnabled", "ThirdPersonDistance",
    "FakeLagEnabled", "FakeLagHold", "FakeLagRelease",
    "WallCheck", "AimSpeed",
    "MenuOpacity", "FeatureHUDX", "FeatureHUDY", "Red", "Green", "Blue",
    "MenuKey", "TeleportKey", "TeleportBindMode",
    "BackstabTeleportKey", "BackstabTeleportBindMode",
    "AimbotKey", "AimbotBindMode", "TriggerbotKey", "TriggerbotBindMode",
    "NoclipKey", "NoclipBindMode",
    "FlyKey", "FlyBindMode",
    "ThirdPersonKey", "ThirdPersonBindMode",
    "EmoteKey", "DanceIndex",
    "FinalKillcamEnabled",
    "TrailHead", "TrailLeftHand", "TrailRightHand", "TrailLeftFoot", "TrailRightFoot",
    "TeleportOffset", "TeleportWhitelist",
}

RuntimeEnvironment.uorkeeConfigSections = {
    Combat = {
        TeamCheck = true,
        AimbotEnabled = true,
        TriggerbotEnabled = true,
        TriggerDelay = true,
        CombatNotificationsEnabled = true,
        WallCheck = true,
        AimSpeed = true,
    },
    Audio = {
        HitSoundEnabled = true,
        HitSoundVolume = true,
        HitSoundPitch = true,
        HitSoundUseCustom = true,
        HitSoundCustomId = true,
        KillSoundEnabled = true,
        KillSoundVolume = true,
        KillSoundPitch = true,
        KillSoundUseCustom = true,
        KillSoundCustomId = true,
        VictoryMusicEnabled = true,
        VictoryMusicVolume = true,
        VictoryMusicId1 = true,
        VictoryMusicStartOffset1 = true,
        VictoryMusicId2 = true,
        VictoryMusicStartOffset2 = true,
        VictoryMusicId3 = true,
        VictoryMusicStartOffset3 = true,
        VictoryMusicId4 = true,
        VictoryMusicStartOffset4 = true,
        VictoryMusicId5 = true,
        VictoryMusicStartOffset5 = true,
    },
    Visuals = {
        FinalKillcamEnabled = true,
        TrailHead = true, TrailLeftHand = true, TrailRightHand = true,
        TrailLeftFoot = true, TrailRightFoot = true,
        ESPEnabled = true,
        NamesESP = true,
        BoundaryESPEnabled = true,
        DeathStatueEnabled = true,
        DeathStatueText = true,
        CustomScopeEnabled = true,
    },
    Movement = {
        NoclipEnabled = true,
        FlyEnabled = true,
        FlySpeed = true,
        InfiniteJumpEnabled = true,
        ForceThirdPersonEnabled = true,
        ThirdPersonDistance = true,
        DanceIndex = true,
        FakeLagEnabled = true,
        FakeLagHold = true,
        FakeLagRelease = true,
        TeleportOffset = true,
        TeleportWhitelist = true,
    },
    Keybinds = {
        MenuKey = true,
        TeleportKey = true,
        TeleportBindMode = true,
        BackstabTeleportKey = true,
        BackstabTeleportBindMode = true,
        AimbotKey = true,
        AimbotBindMode = true,
        TriggerbotKey = true,
        TriggerbotBindMode = true,
        NoclipKey = true,
        NoclipBindMode = true,
        FlyKey = true,
        FlyBindMode = true,
        ThirdPersonKey = true,
        EmoteKey = true,
        ThirdPersonBindMode = true,
    },
    Appearance = {
        MenuOpacity = true,
        FeatureHUDX = true,
        FeatureHUDY = true,
        Red = true,
        Green = true,
        Blue = true,
        AmbientModeEnabled = true,
        AmbientTintStrength = true,
        AmbientParticleRate = true,
    },
}
RuntimeEnvironment.uorkeeConfigSectionOrder = {
    "All", "Combat", "Audio", "Visuals", "Movement", "Keybinds", "Appearance",
}
RuntimeEnvironment.uorkeeConfigSectionLabels = {
    All = "ALL SETTINGS",
    Combat = "COMBAT",
    Audio = "AUDIO",
    Visuals = "VISUALS",
    Movement = "MOVEMENT",
    Keybinds = "KEYBINDS",
    Appearance = "APPEARANCE",
}

local BindingSettingKeys = {
    MenuKey = true,
    TeleportKey = true,
    BackstabTeleportKey = true,
    AimbotKey = true,
    TriggerbotKey = true,
    NoclipKey = true,
    FlyKey = true,
    ThirdPersonKey = true,
    EmoteKey = true,
}

local BindModeSettingKeys = {
    TeleportBindMode = true,
    BackstabTeleportBindMode = true,
    AimbotBindMode = true,
    TriggerbotBindMode = true,
    NoclipBindMode = true,
    FlyBindMode = true,
    ThirdPersonBindMode = true,
}

local ExpectedSettingTypes = {}
for _, key in ipairs(ConfigKeys) do
    ExpectedSettingTypes[key] = type(Settings[key])
end

local function sanitizeConfigName(value)
    local name = tostring(value or "")
    name = name:gsub("[^%w_%- ]", "")
    name = name:gsub("^%s+", ""):gsub("%s+$", ""):gsub("%s+", "_")
    if name == "" then name = "default" end
    return name:sub(1, 32)
end

local function ensureFolder(path)
    if type(IsFolder) == "function" then
        local checked, exists = pcall(IsFolder, path)
        if checked and exists then return true end
    end
    if type(MakeFolder) ~= "function" then return false end
    local made = pcall(MakeFolder, path)
    if made then return true end
    if type(IsFolder) == "function" then
        local checked, exists = pcall(IsFolder, path)
        return checked and exists
    end
    return false
end

local function ensureConfigFolders()
    return ensureFolder(ConfigRoot) and ensureFolder(ConfigFolder)
end

local function configPath(name)
    return ConfigFolder .. "/" .. sanitizeConfigName(name) .. ".json"
end

local function fileExists(path)
    if type(IsFile) == "function" then
        local success, exists = pcall(IsFile, path)
        if success then return exists end
    end
    if type(ReadFile) ~= "function" then return false end
    return pcall(ReadFile, path)
end

local function readJson(path)
    if type(ReadFile) ~= "function" or not fileExists(path) then
        return nil, "file not found"
    end
    local readSuccess, contents = pcall(ReadFile, path)
    if not readSuccess then return nil, tostring(contents) end
    local decodeSuccess, data = pcall(function()
        return HttpService:JSONDecode(contents)
    end)
    if not decodeSuccess or type(data) ~= "table" then
        return nil, "invalid JSON"
    end
    return data
end

local function writeJson(path, data)
    if type(WriteFile) ~= "function" or not ensureConfigFolders() then
        return false, "filesystem API unavailable"
    end
    local encodeSuccess, contents = pcall(function()
        return HttpService:JSONEncode(data)
    end)
    if not encodeSuccess then return false, tostring(contents) end
    local writeSuccess, writeError = pcall(WriteFile, path, contents)
    if not writeSuccess then return false, tostring(writeError) end
    return true
end

local function bindingFromName(value)
    if type(value) ~= "string" then return nil end

    if value == "MouseButton1" or value == "MouseButton2" or value == "MouseButton3" then
        local mouseSuccess, mouseButton = pcall(function()
            return Enum.UserInputType[value]
        end)
        if mouseSuccess then return mouseButton end
    end

    local success, keyCode = pcall(function()
        return Enum.KeyCode[value]
    end)
    if success and keyCode and keyCode ~= Enum.KeyCode.Unknown then
        return keyCode
    end

end

local function serializeSettings()
    local result = {}
    for _, key in ipairs(ConfigKeys) do
        local value = Settings[key]
        if BindingSettingKeys[key] then
            result[key] = value and value.Name or nil
        elseif key == "TeleportWhitelist" then
            local playerList = {}
            for _, playerIdentity in ipairs(value or {}) do
                if type(playerIdentity) == "string" or type(playerIdentity) == "number" then
                    playerList[#playerList + 1] = playerIdentity
                end
            end
            result[key] = playerList
        else
            result[key] = value
        end
    end
    return result
end

local function applySettings(data, updateControls, allowedKeys)
    if type(data) ~= "table" then return false end
    ConfigApplying = true
    if type(data.VictoryMusicStartOffset) == "number"
        and (not allowedKeys or allowedKeys.VictoryMusicStartOffset1) then
        for slot = 1, 5 do
            local offsetKey = "VictoryMusicStartOffset" .. tostring(slot)
            if data[offsetKey] == nil then
                Settings[offsetKey] = data.VictoryMusicStartOffset
            end
        end
    end
    for _, key in ipairs(ConfigKeys) do
        local value = data[key]
        if value ~= nil and (not allowedKeys or allowedKeys[key]) then
            if BindingSettingKeys[key] then
                local binding = bindingFromName(value)
                if binding then Settings[key] = binding end
            elseif BindModeSettingKeys[key] then
                if value == "Hold" or value == "Toggle" then
                    Settings[key] = value
                end
            elseif key == "TeleportWhitelist" and type(value) == "table" then
                local playerList = {}
                for _, playerIdentity in ipairs(value) do
                    if type(playerIdentity) == "string" or type(playerIdentity) == "number" then
                        playerList[#playerList + 1] = playerIdentity
                    end
                end
                Settings[key] = playerList
            elseif type(value) == ExpectedSettingTypes[key] then
                Settings[key] = value
            end
        end
    end

    if updateControls then
        for key, setter in pairs(ConfigControls) do
            if not allowedKeys or allowedKeys[key] then
                setter(Settings[key])
            end
        end
        if refreshKeyButtons then refreshKeyButtons() end
    end
    ConfigApplying = false
    return true
end

local function saveConfig(name)
    name = sanitizeConfigName(name or "default")
    return writeJson(configPath(name), {
        Version = 1,
        Settings = serializeSettings(),
    })
end

local function loadConfig(name, updateControls, sectionName)
    name = sanitizeConfigName(name or "default")
    local payload, loadError = readJson(configPath(name))
    if not payload then return false, loadError end
    local data = payload.Settings or payload
    local allowedKeys
    if sectionName then
        allowedKeys = RuntimeEnvironment.uorkeeConfigSections[sectionName]
        if type(allowedKeys) ~= "table" then
            return false, "unknown config section"
        end
    end
    if not applySettings(data, updateControls, allowedKeys) then
        return false, "invalid config data"
    end
    return true
end

local function saveConfigState()
    return writeJson(ConfigStatePath, {
        Version = 1,
        ActiveConfig = "default",
        AutoSave = ConfigState.AutoSave == true,
        LoadSection = ConfigState.LoadSection,
    })
end

do
    local state = readJson(ConfigStatePath)
    local migratedLegacyState = false
    ConfigState.PreviousActiveConfig = "default"
    if type(state) ~= "table" then
        state = readJson(LegacyConfigStatePath)
        migratedLegacyState = type(state) == "table"
    end
    if type(state) == "table" then
        ConfigState.PreviousActiveConfig = sanitizeConfigName(state.ActiveConfig)
        if type(state.AutoSave) == "boolean" then
            ConfigState.AutoSave = state.AutoSave
        end
        if state.LoadSection == "All"
            or RuntimeEnvironment.uorkeeConfigSections[state.LoadSection] then
            ConfigState.LoadSection = state.LoadSection
        end
    end
    ConfigState.ActiveConfig = "default"
    local loaded = false
    if ConfigState.PreviousActiveConfig ~= "default" then
        loaded = loadConfig(ConfigState.PreviousActiveConfig, false)
        if loaded then
            saveConfig("default")
            migratedLegacyState = true
        end
    end
    if not loaded then
        loaded = loadConfig("default", false)
    end
    if not loaded then
        local legacyPath = LegacyConfigFolder .. "/"
            .. (ConfigState.PreviousActiveConfig ~= "default" and ConfigState.PreviousActiveConfig or "default")
            .. ".json"
        local legacyPayload = readJson(legacyPath)
        if type(legacyPayload) == "table" then
            applySettings(legacyPayload.Settings or legacyPayload, false)
            saveConfig("default")
            migratedLegacyState = true
        end
    end
    ConfigState.PreviousActiveConfig = nil
    if migratedLegacyState then saveConfigState() end
end

local function setConfigStatus(message, success)
    if ConfigStatusLabel then
        ConfigStatusLabel.Text = " " .. tostring(message)
        ConfigStatusLabel.TextColor3 = success == false
            and Color3.fromRGB(255, 115, 115)
            or Color3.fromRGB(180, 235, 180)
    end
end

local function queueAutoSave()
    if ConfigApplying or not ConfigState.AutoSave then return end
    autoSaveRevision = autoSaveRevision + 1
    local revision = autoSaveRevision
    task.delay(0.35, function()
        if revision ~= autoSaveRevision then return end
        if RuntimeEnvironment.uorkeeConfigSessionToken ~= ConfigSessionToken then return end
        ConfigState.ActiveConfig = "default"
        local success, saveError = saveConfig("default")
        if success then
            saveConfigState()
            setConfigStatus("Auto-saved: default", true)
        else
            setConfigStatus("Auto-save failed: " .. tostring(saveError), false)
        end
    end)
end

local function themeColor()
    return Color3.fromRGB(Settings.Red, Settings.Green, Settings.Blue)
end

local function viewportCenter()
    return Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
end

local function create(className, parent, properties)
    local object = Instance.new(className)
    for property, value in pairs(properties or {}) do
        object[property] = value
    end
    object.Parent = parent
    return object
end

local function addCorner(parent, radius)
    return create("UICorner", parent, {
        CornerRadius = UDim.new(0, radius or 6),
    })
end

local function addStroke(parent, color, thickness, transparency)
    return create("UIStroke", parent, {
        Color = color,
        Thickness = thickness or 1,
        Transparency = transparency or 0,
    })
end

local GlassPalette = {
    Base = Color3.fromRGB(17, 17, 21),
    Surface = Color3.fromRGB(31, 31, 37),
    Raised = Color3.fromRGB(43, 43, 50),
    Text = Color3.fromRGB(247, 247, 250),
    SecondaryText = Color3.fromRGB(174, 174, 184),
    TertiaryText = Color3.fromRGB(124, 124, 135),
    Hairline = Color3.fromRGB(255, 255, 255),
}

local function glassTransparency()
    return math.clamp(0.16 + Settings.MenuOpacity * 0.56, 0.16, 0.72)
end

local function menuTransparency()
    -- Roblox has no per-frame backdrop blur, so a restrained dark tint keeps
    -- the translucent material readable without looking like an opaque panel.
    return 0.12 + math.clamp(Settings.MenuOpacity, 0, 1) * 0.30
end

local function liquidColors(accent, darkness)
    darkness = darkness or 0.84
    local base = GlassPalette.Base
    local tint = math.clamp((1 - darkness) * 0.34, 0.018, 0.085)
    local upper = GlassPalette.Raised:Lerp(accent, tint)
    local middle = GlassPalette.Surface:Lerp(accent, tint * 0.72)
    local lower = base:Lerp(accent, tint * 0.48)
    return ColorSequence.new({
        ColorSequenceKeypoint.new(0, upper),
        ColorSequenceKeypoint.new(0.38, middle),
        ColorSequenceKeypoint.new(1, lower),
    })
end

local function addLiquidGradient(parent, rotation)
    return create("UIGradient", parent, {
        Color = liquidColors(themeColor()),
        Rotation = rotation or 25,
        -- A gradient on a text object also multiplies its text color.
        Enabled = parent.ClassName ~= "TextButton" and parent.ClassName ~= "TextLabel"
            and parent.ClassName ~= "TextBox",
    })
end

local function addLiquidHover(object, normalTransparency, hoverTransparency)
    object.MouseEnter:Connect(function()
        TweenService:Create(object, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            BackgroundTransparency = hoverTransparency,
        }):Play()
    end)
    object.MouseLeave:Connect(function()
        TweenService:Create(object, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            BackgroundTransparency = normalTransparency,
        }):Play()
    end)
end

local ScreenGui = create("ScreenGui", CoreGui, {
    Name = "uorkeeHub",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})

local CustomScopeOverlay = create("Frame", ScreenGui, {
    Name = "CustomScopeOverlay",
    Size = UDim2.fromScale(1, 1),
    Position = UDim2.fromScale(0, 0),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Active = false,
    Visible = false,
    ZIndex = 15,
})

local CustomScopeHorizontal = create("Frame", CustomScopeOverlay, {
    Name = "Horizontal",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.new(1, 0, 0, 2),
    BackgroundColor3 = themeColor(),
    BackgroundTransparency = 0,
    BorderSizePixel = 0,
    ZIndex = 15,
})

local CustomScopeVertical = create("Frame", CustomScopeOverlay, {
    Name = "Vertical",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.new(0, 2, 1, 0),
    BackgroundColor3 = themeColor(),
    BackgroundTransparency = 0,
    BorderSizePixel = 0,
    ZIndex = 15,
})

local MenuButton = create("TextButton", ScreenGui, {
    Name = "MenuButton",
    Size = UDim2.new(0, 48, 0, 48),
    Position = UDim2.new(0, 18, 0, 18),
    BackgroundColor3 = GlassPalette.Surface,
    BackgroundTransparency = 0.18,
    BorderSizePixel = 0,
    Text = "u",
    TextColor3 = GlassPalette.Text,
    TextSize = 20,
    Font = Enum.Font.GothamMedium,
    AutoButtonColor = false,
    ZIndex = 12,
})
addCorner(MenuButton, 16)
local MenuButtonStroke = addStroke(MenuButton, Color3.fromRGB(255, 255, 255), 1, 0.72)
local MenuButtonGradient = addLiquidGradient(MenuButton, 35)
local MenuButtonDot = create("Frame", MenuButton, {
    Size = UDim2.new(0, 6, 0, 6),
    Position = UDim2.new(1, -10, 0, 5),
    BackgroundColor3 = themeColor(),
    BorderSizePixel = 0,
    ZIndex = 13,
})
addCorner(MenuButtonDot, 20)
addLiquidHover(MenuButton, 0.18, 0.08)

-- Use a Frame: CanvasGroup flattens children, so its gradient darkens all text.
local Main = create("Frame", ScreenGui, {
    Name = "Main",
    Size = UDim2.new(0.78, 0, 0.80, 0),
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0.5, 0, 0.5, 0),
    ZIndex = 20,
    Active = true,
    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    BackgroundTransparency = menuTransparency(),
    BorderSizePixel = 0,
    ClipsDescendants = true,
    Visible = false,
})
addCorner(Main, 26)
create("UISizeConstraint", Main, {
    MinSize = Vector2.new(680, 480),
    MaxSize = Vector2.new(1280, 780),
})
local MainStroke = addStroke(Main, themeColor(), 1, 0.62)
addStroke(Main, GlassPalette.Hairline, 1, 0.84)
local MainGradient = addLiquidGradient(Main, 28)

local MainGlowA = create("Frame", Main, {
    Size = UDim2.new(0, 520, 0, 520),
    Position = UDim2.new(0, -230, 0, -300),
    BackgroundColor3 = themeColor(),
    BackgroundTransparency = 0.965,
    BorderSizePixel = 0,
    ZIndex = 1,
})
addCorner(MainGlowA, 999)
local MainGlowB = create("Frame", Main, {
    Size = UDim2.new(0, 620, 0, 620),
    Position = UDim2.new(1, -360, 1, -310),
    BackgroundColor3 = themeColor(),
    BackgroundTransparency = 0.975,
    BorderSizePixel = 0,
    ZIndex = 1,
})
addCorner(MainGlowB, 999)

do
    local specular = create("Frame", Main, {
        Name = "GlassReflection",
        Size = UDim2.fromScale(1, 0.42),
        Position = UDim2.fromScale(0, 0),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 0.88,
        BorderSizePixel = 0,
        ZIndex = 2,
    })
    addCorner(specular, 26)
    create("UIGradient", specular, {
        Rotation = 90,
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.18),
            NumberSequenceKeypoint.new(0.34, 0.78),
            NumberSequenceKeypoint.new(1, 1),
        }),
    })
end

local HeaderGlass = create("Frame", Main, {
    Name = "HeaderGlass",
    Size = UDim2.new(1, -28, 0, 70),
    Position = UDim2.new(0, 14, 0, 14),
    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    BackgroundTransparency = 0.24,
    BorderSizePixel = 0,
    ZIndex = 3,
})
addCorner(HeaderGlass, 18)
addStroke(HeaderGlass, GlassPalette.Hairline, 1, 0.82)
local HeaderGradient = addLiquidGradient(HeaderGlass, 12)
local HeaderShine = create("Frame", HeaderGlass, {
    Size = UDim2.new(1, -24, 0, 1),
    Position = UDim2.new(0, 12, 0, 1),
    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    BackgroundTransparency = 0.76,
    BorderSizePixel = 0,
    ZIndex = 4,
})
addCorner(HeaderShine, 2)

create("TextLabel", HeaderGlass, {
    Name = "Title",
    Size = UDim2.new(1, -58, 0, 27),
    Position = UDim2.new(0, 16, 0, 8),
    BackgroundTransparency = 1,
    Text = "uorkee hub",
    TextColor3 = GlassPalette.Text,
    TextSize = 21,
    Font = Enum.Font.GothamMedium,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 4,
})

local HeaderAccent = create("Frame", HeaderGlass, {
    Size = UDim2.new(0, 22, 0, 2),
    Position = UDim2.new(0, 16, 0, 36),
    BackgroundColor3 = themeColor(),
    BorderSizePixel = 0,
    ZIndex = 4,
})
addCorner(HeaderAccent, 4)

create("TextLabel", HeaderGlass, {
    Name = "Information",
    Size = UDim2.new(1, -32, 0, 20),
    Position = UDim2.new(0, 16, 0, 43),
    BackgroundTransparency = 1,
    Text = "by lev_usach",
    TextColor3 = GlassPalette.SecondaryText,
    TextSize = 11,
    Font = Enum.Font.GothamMedium,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 4,
})

local MenuUI = {Open = false, Alive = true, Serial = 0, Tweens = {}, Pages = {}, Tabs = {}, Particles = {}}
local setFeatureHUDInteractive
local CloseButton = create("TextButton", HeaderGlass, {
    Name = "Close",
    Size = UDim2.new(0, 32, 0, 32),
    Position = UDim2.new(1, -40, 0, 8),
    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    BackgroundTransparency = 0.92,
    BorderSizePixel = 0,
    Text = "x",
    TextColor3 = GlassPalette.SecondaryText,
    TextSize = 19,
    Font = Enum.Font.GothamMedium,
    AutoButtonColor = false,
    ZIndex = 5,
})
addCorner(CloseButton, 10)
addStroke(CloseButton, GlassPalette.Hairline, 1, 0.9)
addLiquidHover(CloseButton, 0.92, 0.82)
CloseButton.MouseButton1Click:Connect(function()
    MenuUI.setOpen(false)
end)

MenuUI.Scale = create("UIScale", Main, {Scale = 1})
MenuUI.Sidebar = create("ScrollingFrame", Main, {
    Name = "Navigation", Position = UDim2.new(0, 16, 0, 110),
    Size = UDim2.new(0, 210, 1, -126), BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    BackgroundTransparency = 0.26, BorderSizePixel = 0, ZIndex = 3,
    CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollBarThickness = 0,
})
addCorner(MenuUI.Sidebar, 18)
MenuUI.SideStroke = addStroke(MenuUI.Sidebar, GlassPalette.Hairline, 1, 0.86)
MenuUI.SideGradient = addLiquidGradient(MenuUI.Sidebar, 88)
create("UIListLayout", MenuUI.Sidebar, {Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder})
create("UIPadding", MenuUI.Sidebar, {
    PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12),
    PaddingTop = UDim.new(0, 16), PaddingBottom = UDim.new(0, 16),
})
create("TextLabel", MenuUI.Sidebar, {
    Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1,
    Text = "Controls", TextSize = 11, Font = Enum.Font.GothamMedium,
    TextColor3 = GlassPalette.TertiaryText, TextXAlignment = Enum.TextXAlignment.Left,
    LayoutOrder = 0,
})
MenuUI.Body = create("Frame", Main, {
    Name = "PageHost", Position = UDim2.new(0, 242, 0, 110),
    Size = UDim2.new(1, -258, 1, -126), BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    BackgroundTransparency = 0.22, BorderSizePixel = 0, ZIndex = 3, ClipsDescendants = true,
})
addCorner(MenuUI.Body, 18)
MenuUI.BodyStroke = addStroke(MenuUI.Body, GlassPalette.Hairline, 1, 0.87)
MenuUI.BodyGradient = addLiquidGradient(MenuUI.Body, 92)
MenuUI.Heading = create("TextLabel", MenuUI.Body, {
    Position = UDim2.new(0, 22, 0, 16), Size = UDim2.new(1, -44, 0, 34),
    BackgroundTransparency = 1, Text = "", TextSize = 23, Font = Enum.Font.GothamMedium,
    TextColor3 = GlassPalette.Text, TextXAlignment = Enum.TextXAlignment.Left,
})
MenuUI.Caption = create("TextLabel", MenuUI.Body, {
    Position = UDim2.new(0, 22, 0, 53), Size = UDim2.new(1, -44, 0, 32),
    BackgroundTransparency = 1, Text = "", TextSize = 13, TextWrapped = true,
    Font = Enum.Font.Gotham, TextColor3 = GlassPalette.SecondaryText,
    TextXAlignment = Enum.TextXAlignment.Left,
})
MenuUI.Sweep = create("Frame", Main, {
    Name = "RevealSweep", Size = UDim2.new(0, 2, 1, 0), BackgroundColor3 = themeColor(),
    BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 6,
})

function MenuUI.tween(object, duration, properties)
    local tween = TweenService:Create(object, TweenInfo.new(duration, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), properties)
    MenuUI.Tweens[#MenuUI.Tweens + 1] = tween
    tween:Play()
end

function MenuUI.paintTabs()
    for id, tab in pairs(MenuUI.Tabs) do
        local selected = MenuUI.Selected == id
        tab.Button.BackgroundColor3 = selected
            and GlassPalette.Raised:Lerp(themeColor(), 0.16)
            or Color3.fromRGB(255, 255, 255)
        tab.Button.BackgroundTransparency = selected and 0.32 or 0.96
        tab.Button.TextColor3 = selected and GlassPalette.Text or GlassPalette.SecondaryText
        tab.Bar.BackgroundColor3 = themeColor()
        tab.Bar.Visible = selected
        tab.Stroke.Color = selected and themeColor():Lerp(Color3.fromRGB(255, 255, 255), 0.62)
            or GlassPalette.Hairline
        tab.Stroke.Transparency = selected and 0.76 or 0.94
    end
end

function MenuUI.select(id)
    if MenuUI.Selected == id then return end
    MenuUI.Selected = id
    if MenuUI.PageTween then MenuUI.PageTween:Cancel() end
    for name, page in pairs(MenuUI.Pages) do page.Visible = name == id end
    local tab, page = MenuUI.Tabs[id], MenuUI.Pages[id]
    MenuUI.Heading.Text = tab.Title
    MenuUI.Caption.Text = tab.Caption
    page.Position = UDim2.new(0, 14, 0, 102)
    MenuUI.PageTween = TweenService:Create(page, TweenInfo.new(0.24, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
        Position = UDim2.new(0, 14, 0, 94),
    })
    MenuUI.PageTween:Play()
    MenuUI.paintTabs()
end

do
    local definitions = {
        {"combat", "Combat", "Targeting and input"},
        {"audio", "Audio", "Hit, kill and victory sounds"},
        {"visuals", "Visuals", "Players and world"},
        {"movement", "Movement", "Speed and navigation"},
        {"binds", "Keybinds", "Keys and activation modes"},
        {"theme", "Appearance", "Color, glass and atmosphere"},
        {"configs", "Configs", "Local presets and autosave"},
    }
    for index, definition in ipairs(definitions) do
        local id = definition[1]
        local button = create("TextButton", MenuUI.Sidebar, {
            Name = id, Size = UDim2.new(1, 0, 0, 46), LayoutOrder = index,
            BackgroundColor3 = Color3.fromRGB(255, 255, 255), BackgroundTransparency = 0.96,
            BorderSizePixel = 0, Text = "      " .. definition[2],
            TextSize = 13, Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = GlassPalette.SecondaryText, AutoButtonColor = false,
        })
        addCorner(button, 13)
        local buttonStroke = addStroke(button, GlassPalette.Hairline, 1, 0.94)
        local bar = create("Frame", button, {
            Size = UDim2.new(0, 6, 0, 6), Position = UDim2.new(0, 13, 0.5, -3),
            BorderSizePixel = 0, BackgroundColor3 = themeColor(),
        })
        addCorner(bar, 3)
        local page = create("ScrollingFrame", MenuUI.Body, {
            Name = id .. "Page", Position = UDim2.new(0, 14, 0, 94), Size = UDim2.new(1, -28, 1, -108),
            BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
            ScrollBarImageColor3 = themeColor(), CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false,
        })
        create("UIListLayout", page, {Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder})
        create("UIPadding", page, {
            PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 12), PaddingBottom = UDim.new(0, 18),
        })
        MenuUI.Pages[id] = page
        MenuUI.Tabs[id] = {
            Button = button, Bar = bar, Stroke = buttonStroke,
            Title = definition[2], Caption = definition[3],
        }
        button.MouseButton1Click:Connect(function() MenuUI.select(id) end)
        button.MouseEnter:Connect(function()
            if MenuUI.Selected ~= id then button.BackgroundTransparency = 0.90 end
        end)
        button.MouseLeave:Connect(MenuUI.paintTabs)
    end
    -- A few restrained motes keep the glass alive without turning it into a
    -- neon particle backdrop.
    for index = 1, 12 do
        local size = math.random(2, 4)
        local particle = create("Frame", Main, {
            Name = "GlowParticle", Size = UDim2.new(0, size, 0, size),
            BackgroundColor3 = themeColor(), BackgroundTransparency = 0.72,
            BorderSizePixel = 0, ZIndex = 2, AnchorPoint = Vector2.new(0.5, 0.5),
        })
        addCorner(particle, 99)
        local halos = {}
        for layer = 1, 2 do
            local halo = create("Frame", particle, {
                AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
                Size = UDim2.new(0, size + layer * 10, 0, size + layer * 10),
                BackgroundColor3 = themeColor(), BackgroundTransparency = 0.97 + layer * 0.008,
                BorderSizePixel = 0, ZIndex = 2,
            })
            addCorner(halo, 99)
            halos[#halos + 1] = halo
        end
        MenuUI.Particles[index] = {Object = particle, Halos = halos, X = math.random(), Y = math.random(),
            Speed = 0.004 + math.random() * 0.008, Phase = math.random() * math.pi * 2}
    end
end

function MenuUI.resize()
    local width = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize.X or 1280
    local sidebarWidth = math.clamp(math.floor(width * 0.78 * 0.17), 164, 205)
    MenuUI.Sidebar.Size = UDim2.new(0, sidebarWidth, 1, -126)
    MenuUI.Body.Position = UDim2.new(0, sidebarWidth + 32, 0, 110)
    MenuUI.Body.Size = UDim2.new(1, -sidebarWidth - 48, 1, -126)
    MenuUI.Width = width
end

function MenuUI.setOpen(open)
    if not MenuUI.Alive or MenuUI.Open == open then return end
    if RuntimeEnvironment.uorkeeConfigSessionToken ~= ConfigSessionToken then return end
    MenuUI.Open = open
    if setFeatureHUDInteractive then setFeatureHUDInteractive(open) end
    MenuUI.Serial = MenuUI.Serial + 1
    local serial = MenuUI.Serial
    for _, tween in ipairs(MenuUI.Tweens) do tween:Cancel() end
    MenuUI.Tweens = {}
    if open then
        MenuUI.resize()
        Main.Visible = true
        MenuButton.Visible = false
        Main.Position = UDim2.new(0.5, 0, 0.5, 14)
        Main.BackgroundTransparency = 1
        MenuUI.Scale.Scale = 0.985
        MenuUI.Sidebar.Position = UDim2.new(0, 7, 0, 110)
        HeaderGlass.Position = UDim2.new(0, 14, 0, 2)
        MenuUI.Sweep.BackgroundTransparency = 1
        MenuUI.tween(Main, 0.34, {
            Position = UDim2.new(0.5, 0, 0.5, 0), BackgroundTransparency = menuTransparency(),
        })
        MenuUI.tween(MenuUI.Scale, 0.38, {Scale = 1})
        MenuUI.tween(MenuUI.Sidebar, 0.38, {Position = UDim2.new(0, 16, 0, 110)})
        MenuUI.tween(HeaderGlass, 0.32, {Position = UDim2.new(0, 14, 0, 14)})
    else
        MenuUI.tween(Main, 0.20, {
            Position = UDim2.new(0.5, 0, 0.5, 10), BackgroundTransparency = 1,
        })
        MenuUI.tween(MenuUI.Scale, 0.20, {Scale = 0.99})
        task.delay(0.21, function()
            if RuntimeEnvironment.uorkeeConfigSessionToken ~= ConfigSessionToken then return end
            if MenuUI.Alive and MenuUI.Serial == serial and not MenuUI.Open then
                Main.Visible = false
                MenuButton.Visible = true
            end
        end)
    end
end

MenuUI.resize()
MenuUI.select("combat")
RunService:UnbindFromRenderStep("uorkeeMenuFX")
RunService:BindToRenderStep("uorkeeMenuFX", Enum.RenderPriority.Last.Value, function(delta)
    if not MenuUI.Alive or not Main.Visible then return end
    if RuntimeEnvironment.uorkeeConfigSessionToken ~= ConfigSessionToken then return end
    MenuUI.Time = (MenuUI.Time or 0) + math.min(delta, 0.05)
    local time = MenuUI.Time
    local currentCamera = workspace.CurrentCamera
    if currentCamera and MenuUI.Width ~= currentCamera.ViewportSize.X then MenuUI.resize() end
    for _, particle in ipairs(MenuUI.Particles) do
        particle.Object.Position = UDim2.new(
            (particle.X + math.sin(time * 0.19 + particle.Phase) * 0.055) % 1, 0,
            (particle.Y - time * particle.Speed) % 1, 0)
        particle.Object.BackgroundTransparency = 0.68
            + (math.sin(time * 0.82 + particle.Phase) + 1) * 0.08
    end
    MainGradient.Rotation = 28 + math.sin(time * 0.08) * 4
end)

local Content = MenuUI.Pages.binds

local refreshers = {}
local function registerRefresh(callback)
    refreshers[#refreshers + 1] = callback
    callback()
end

local function refreshTheme()
    local color = themeColor()
    MenuButtonDot.BackgroundColor3 = color
    MenuButtonStroke.Color = color:Lerp(Color3.fromRGB(255, 255, 255), 0.68)
    MenuButtonGradient.Color = liquidColors(color)
    MainStroke.Color = color:Lerp(Color3.fromRGB(255, 255, 255), 0.42)
    MainGradient.Color = liquidColors(color, 0.84)
    HeaderGradient.Color = liquidColors(color, 0.88)
    HeaderAccent.BackgroundColor3 = color
    MainGlowA.BackgroundColor3 = color
    MainGlowB.BackgroundColor3 = color
    MenuUI.SideStroke.Color = color:Lerp(Color3.fromRGB(255, 255, 255), 0.78)
    MenuUI.BodyStroke.Color = color:Lerp(Color3.fromRGB(255, 255, 255), 0.82)
    MenuUI.SideGradient.Color = liquidColors(color, 0.93)
    MenuUI.BodyGradient.Color = liquidColors(color, 0.94)
    MenuUI.Sweep.BackgroundColor3 = color
    CustomScopeHorizontal.BackgroundColor3 = color
    CustomScopeVertical.BackgroundColor3 = color
    MenuUI.paintTabs()
    for _, page in pairs(MenuUI.Pages) do page.ScrollBarImageColor3 = color end
    for _, particle in ipairs(MenuUI.Particles) do
        particle.Object.BackgroundColor3 = color
        for _, halo in ipairs(particle.Halos) do halo.BackgroundColor3 = color end
    end
    for _, callback in ipairs(refreshers) do
        callback(color)
    end
end

local function makeDraggable(handle, target)
    local dragging = false
    local dragInput
    local dragStart
    local startPosition

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPosition = target.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    handle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            target.Position = UDim2.new(
                startPosition.X.Scale,
                startPosition.X.Offset + delta.X,
                startPosition.Y.Scale,
                startPosition.Y.Offset + delta.Y
            )
        end
    end)
end

makeDraggable(MenuButton, MenuButton)

local function addSection(text)
    local cleanText = text:gsub("%-", ""):gsub("^%s+", ""):gsub("%s+$", "")
    local friendlyNames = {
        KEYBINDS = "Keybinds",
        MOVEMENT = "Movement",
        ["CAMERA PROTECTION"] = "Camera protection",
        ["ESP SETTINGS"] = "ESP",
        ["DEATH STATUE"] = "Death statue",
        ["AIMBOT SETTINGS / 360 TARGETING"] = "Aimbot / 360 targeting",
        ["HIT FEEDBACK"] = "Hit feedback",
        ["ROUND VICTORY MUSIC"] = "Round victory music",
        TARGETING = "Targeting",
        ["LIQUID GLASS THEME"] = "Liquid Glass",
        ["WORLD AMBIENT"] = "World ambient",
        CONFIGS = "Configs",
        ["LOAD SCOPE"] = "Load scope",
    }
    cleanText = friendlyNames[cleanText] or cleanText
    local label = create("TextLabel", Content, {
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Text = "      " .. cleanText,
        TextColor3 = GlassPalette.SecondaryText,
        TextSize = 12,
        TextWrapped = true,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left,
    })
    local stroke = addStroke(label, GlassPalette.Hairline, 1, 1)
    local accent = create("Frame", label, {
        Size = UDim2.new(0, 5, 0, 5),
        Position = UDim2.new(0, 8, 0.5, -2),
        BackgroundColor3 = themeColor(),
        BorderSizePixel = 0,
    })
    addCorner(accent, 5)
    local divider = create("Frame", label, {
        Size = UDim2.new(1, -8, 0, 1),
        Position = UDim2.new(0, 4, 1, -1),
        BackgroundColor3 = GlassPalette.Hairline,
        BackgroundTransparency = 0.92,
        BorderSizePixel = 0,
    })
    registerRefresh(function(color)
        color = color or themeColor()
        label.TextColor3 = GlassPalette.SecondaryText
        stroke.Color = GlassPalette.Hairline
        accent.BackgroundColor3 = color
        divider.BackgroundColor3 = color:Lerp(GlassPalette.Hairline, 0.84)
    end)
    return label
end

local function addToggle(text, initialValue, changed, settingKey)
    local enabled = initialValue
    local button = create("TextButton", Content, {
        Size = UDim2.new(1, 0, 0, 42),
        BackgroundColor3 = GlassPalette.Surface,
        BackgroundTransparency = 0.34,
        BorderSizePixel = 0,
        Text = "   " .. text,
        TextColor3 = GlassPalette.Text,
        TextSize = 13,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left,
        AutoButtonColor = false,
    })
    addCorner(button, 12)
    local buttonStroke = addStroke(button, GlassPalette.Hairline, 1, 0.89)
    local buttonGradient = addLiquidGradient(button, 8)
    addLiquidHover(button, 0.34, 0.23)

    local indicator = create("Frame", button, {
        Size = UDim2.new(0, 40, 0, 22),
        Position = UDim2.new(1, -50, 0.5, -11),
        BackgroundColor3 = enabled and themeColor() or GlassPalette.Raised,
        BackgroundTransparency = enabled and 0.04 or 0.16,
        BorderSizePixel = 0,
    })
    addCorner(indicator, 13)
    local indicatorStroke = addStroke(indicator, GlassPalette.Hairline, 1, 0.78)
    local fill = create("Frame", indicator, {
        Size = UDim2.new(0, 18, 0, 18),
        Position = enabled and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
    })
    addCorner(fill, 11)
    addStroke(fill, Color3.fromRGB(255, 255, 255), 1, 0.65)

    local fillTween
    local function repaint(color)
        color = color or themeColor()
        button.BackgroundColor3 = GlassPalette.Surface:Lerp(color, enabled and 0.075 or 0.025)
        buttonStroke.Color = enabled and color:Lerp(GlassPalette.Hairline, 0.56)
            or GlassPalette.Hairline
        buttonStroke.Transparency = enabled and 0.74 or 0.89
        buttonGradient.Color = liquidColors(color, 0.92)
        indicatorStroke.Color = GlassPalette.Hairline
        indicator.BackgroundColor3 = enabled and color or GlassPalette.Raised
        indicator.BackgroundTransparency = enabled and 0.04 or 0.16
        if fillTween then fillTween:Cancel() end
        fillTween = TweenService:Create(
            fill,
            TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
            {Position = enabled and UDim2.new(1, -20, 0.5, -9)
                or UDim2.new(0, 2, 0.5, -9)}
        )
        fillTween:Play()
    end
    registerRefresh(repaint)

    local function setValue(value)
        enabled = value == true
        repaint()
        changed(enabled)
        queueAutoSave()
    end

    button.MouseButton1Click:Connect(function()
        setValue(not enabled)
    end)
    if settingKey then
        ConfigControls[settingKey] = setValue
    end
    return button, setValue
end

local function addSlider(text, minimum, maximum, initialValue, decimals, changed, settingKey)
    local value = initialValue
    local dragging = false
    local row = create("Frame", Content, {
        Size = UDim2.new(1, 0, 0, 58),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 0.46,
        BorderSizePixel = 0,
    })
    addCorner(row, 12)
    local rowStroke = addStroke(row, GlassPalette.Hairline, 1, 0.9)
    local rowGradient = addLiquidGradient(row, 8)
    addLiquidHover(row, 0.46, 0.37)
    local label = create("TextLabel", row, {
        Size = UDim2.new(1, -20, 0, 25),
        Position = UDim2.new(0, 10, 0, 5),
        BackgroundTransparency = 1,
        TextColor3 = GlassPalette.Text,
        TextSize = 11,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left,
    })
    local track = create("TextButton", row, {
        Size = UDim2.new(1, -20, 0, 5),
        Position = UDim2.new(0, 10, 0, 40),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 0.86,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
    })
    addCorner(track, 4)
    local fill = create("Frame", track, {
        BackgroundColor3 = themeColor(),
        BorderSizePixel = 0,
    })
    addCorner(fill, 4)
    local knob = create("Frame", track, {
        Size = UDim2.new(0, 16, 0, 16),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = Color3.fromRGB(248, 249, 255),
        BorderSizePixel = 0,
    })
    addCorner(knob, 9)
    local knobStroke = addStroke(knob, GlassPalette.Hairline, 1, 0.48)

    local function formattedValue()
        if decimals == 0 then
            return tostring(math.floor(value + 0.5))
        end
        return string.format("%." .. tostring(decimals) .. "f", value)
    end

    local function redraw(color)
        color = color or themeColor()
        local fraction = math.clamp((value - minimum) / (maximum - minimum), 0, 1)
        label.Text = text .. formattedValue()
        fill.Size = UDim2.new(fraction, 0, 1, 0)
        knob.Position = UDim2.new(fraction, 7 - fraction * 14, 0.5, 0)
        fill.BackgroundColor3 = color
        knobStroke.Color = color
        rowStroke.Color = color:Lerp(GlassPalette.Hairline, 0.82)
        rowGradient.Color = liquidColors(color, 0.94)
    end

    local function setFromX(mouseX)
        local fraction = math.clamp((mouseX - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
        local raw = minimum + (maximum - minimum) * fraction
        if decimals == 0 then
            value = math.floor(raw + 0.5)
        else
            local scale = 10 ^ decimals
            value = math.floor(raw * scale + 0.5) / scale
        end
        redraw()
        changed(value)
        queueAutoSave()
    end

    local function setValue(newValue)
        local raw = math.clamp(newValue, minimum, maximum)
        if decimals == 0 then
            value = math.floor(raw + 0.5)
        else
            local scale = 10 ^ decimals
            value = math.floor(raw * scale + 0.5) / scale
        end
        redraw()
        changed(value)
        queueAutoSave()
    end

    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            setFromX(input.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    RunService.RenderStepped:Connect(function()
        if dragging then
            setFromX(UserInputService:GetMouseLocation().X)
        end
    end)

    registerRefresh(redraw)
    if settingKey then
        ConfigControls[settingKey] = setValue
    end
    return row, setValue
end

local function addTextInput(labelText, initialValue, changed, settingKey, placeholderText)
    local row = create("Frame", Content, {
        Size = UDim2.new(1, 0, 0, 66),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 0.46,
        BorderSizePixel = 0,
    })
    addCorner(row, 12)
    local rowStroke = addStroke(row, GlassPalette.Hairline, 1, 0.9)
    local rowGradient = addLiquidGradient(row, 8)
    addLiquidHover(row, 0.46, 0.37)

    create("TextLabel", row, {
        Size = UDim2.new(1, -20, 0, 23),
        Position = UDim2.new(0, 10, 0, 3),
        BackgroundTransparency = 1,
        Text = labelText,
        TextColor3 = GlassPalette.Text,
        TextSize = 11,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left,
    })

    local box = create("TextBox", row, {
        Size = UDim2.new(1, -20, 0, 30),
        Position = UDim2.new(0, 10, 0, 29),
        BackgroundColor3 = GlassPalette.Base,
        BackgroundTransparency = 0.18,
        BorderSizePixel = 0,
        Text = tostring(initialValue or ""),
        PlaceholderText = placeholderText or "Enter value",
        PlaceholderColor3 = GlassPalette.TertiaryText,
        TextColor3 = GlassPalette.Text,
        TextSize = 11,
        Font = Enum.Font.GothamMedium,
        ClearTextOnFocus = false,
        TextXAlignment = Enum.TextXAlignment.Left,
    })
    addCorner(box, 9)
    local boxStroke = addStroke(box, GlassPalette.Hairline, 1, 0.86)

    local function clean(value)
        value = tostring(value or ""):gsub("[%c\r\n]", " ")
        value = value:gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
        return value:sub(1, 120)
    end

    local function setValue(value)
        value = clean(value)
        box.Text = value
        changed(value)
        queueAutoSave()
    end

    box.FocusLost:Connect(function()
        setValue(box.Text)
    end)
    registerRefresh(function(color)
        color = color or themeColor()
        rowStroke.Color = color:Lerp(GlassPalette.Hairline, 0.82)
        boxStroke.Color = color:Lerp(GlassPalette.Hairline, 0.72)
        rowGradient.Color = liquidColors(color, 0.94)
    end)
    if settingKey then ConfigControls[settingKey] = setValue end
    return row, setValue
end

local function addColorPicker()
    local pickerCard = create("Frame", Content, {
        Size = UDim2.new(1, 0, 0, 190),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 0.46,
        BorderSizePixel = 0,
    })
    addCorner(pickerCard, 12)
    local cardStroke = addStroke(pickerCard, GlassPalette.Hairline, 1, 0.88)
    local cardGradient = addLiquidGradient(pickerCard, 8)

    local title = create("TextLabel", pickerCard, {
        Size = UDim2.new(1, -20, 0, 24),
        Position = UDim2.new(0, 10, 0, 5),
        BackgroundTransparency = 1,
        Text = "Accent color",
        TextColor3 = GlassPalette.Text,
        TextSize = 12,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left,
    })

    local wheel = create("ImageButton", pickerCard, {
        Name = "ColorWheel",
        Size = UDim2.new(0, 140, 0, 140),
        Position = UDim2.new(0, 10, 0, 36),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Image = "rbxassetid://6020299385",
        ImageColor3 = Color3.fromRGB(255, 255, 255),
        AutoButtonColor = false,
    })

    local wheelCursor = create("Frame", wheel, {
        Size = UDim2.new(0, 14, 0, 14),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 0.18,
        BorderSizePixel = 0,
        ZIndex = 6,
    })
    addCorner(wheelCursor, 8)
    addStroke(wheelCursor, Color3.fromRGB(5, 7, 12), 2, 0.1)

    local brightness = create("TextButton", pickerCard, {
        Name = "Brightness",
        Size = UDim2.new(0, 22, 0, 140),
        Position = UDim2.new(0, 160, 0, 36),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
    })
    addCorner(brightness, 11)
    local brightnessGradient = create("UIGradient", brightness, {
        Rotation = 90,
    })
    local brightnessCursor = create("Frame", brightness, {
        Size = UDim2.new(1, 8, 0, 4),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0, 0),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
        ZIndex = 6,
    })
    addCorner(brightnessCursor, 4)
    addStroke(brightnessCursor, Color3.fromRGB(5, 7, 12), 1, 0.15)

    local preview = create("Frame", pickerCard, {
        Size = UDim2.new(0, 44, 0, 44),
        Position = UDim2.new(0, 194, 0, 42),
        BackgroundColor3 = themeColor(),
        BorderSizePixel = 0,
    })
    addCorner(preview, 22)
    local previewStroke = addStroke(preview, Color3.fromRGB(255, 255, 255), 2, 0.28)

    local hexLabel = create("TextLabel", pickerCard, {
        Size = UDim2.new(0, 64, 0, 24),
        Position = UDim2.new(0, 184, 0, 100),
        BackgroundTransparency = 1,
        TextColor3 = GlassPalette.Text,
        TextSize = 10,
        Font = Enum.Font.Code,
        TextXAlignment = Enum.TextXAlignment.Center,
    })
    create("TextLabel", pickerCard, {
        Size = UDim2.new(0, 64, 0, 40),
        Position = UDim2.new(0, 184, 0, 128),
        BackgroundTransparency = 1,
        Text = "Drag\nto pick",
        TextColor3 = GlassPalette.TertiaryText,
        TextSize = 9,
        Font = Enum.Font.GothamMedium,
        TextWrapped = true,
    })

    local hue, saturation, brightnessValue = Color3.toHSV(themeColor())
    local wheelDragging = false
    local brightnessDragging = false
    local activeWheelTouch
    local activeBrightnessTouch
    local atan2 = math.atan2 or math.atan

    local function redrawPicker()
        local visualHue = (hue - 0.5) % 1
        local angle = visualHue * math.pi * 2
        local radius = saturation * 0.5
        wheelCursor.Position = UDim2.new(
            0.5 + math.cos(angle) * radius,
            0,
            0.5 - math.sin(angle) * radius,
            0
        )
        brightnessCursor.Position = UDim2.new(0.5, 0, 1 - brightnessValue, 0)
        local fullBrightness = Color3.fromHSV(hue, saturation, 1)
        brightnessGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, fullBrightness),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0)),
        })
        local color = Color3.fromHSV(hue, saturation, brightnessValue)
        preview.BackgroundColor3 = color
        hexLabel.Text = string.format(
            "#%02X%02X%02X",
            math.floor(color.R * 255 + 0.5),
            math.floor(color.G * 255 + 0.5),
            math.floor(color.B * 255 + 0.5)
        )
    end

    local function applyPickerColor()
        local color = Color3.fromHSV(hue, saturation, brightnessValue)
        Settings.Red = math.floor(color.R * 255 + 0.5)
        Settings.Green = math.floor(color.G * 255 + 0.5)
        Settings.Blue = math.floor(color.B * 255 + 0.5)
        redrawPicker()
        refreshTheme()
        queueAutoSave()
    end

    local function setFromSettings()
        hue, saturation, brightnessValue = Color3.toHSV(Color3.fromRGB(
            Settings.Red,
            Settings.Green,
            Settings.Blue
        ))
        redrawPicker()
        refreshTheme()
    end

    local function updateWheel(position)
        local center = wheel.AbsolutePosition + wheel.AbsoluteSize / 2
        local topLeftInset = ScreenGui.IgnoreGuiInset and Vector2.new(0, 0) or GuiService:GetGuiInset()
        local guiPosition = Vector2.new(
            position.X - topLeftInset.X,
            position.Y - topLeftInset.Y
        )
        local offset = guiPosition - center
        local radius = wheel.AbsoluteSize.X / 2
        local distance = math.min(offset.Magnitude, radius)
        saturation = math.clamp(distance / radius, 0, 1)
        hue = (atan2(-offset.Y, offset.X) / (math.pi * 2) + 0.5) % 1
        applyPickerColor()
    end

    local function updateBrightness(position)
        local topLeftInset = ScreenGui.IgnoreGuiInset and Vector2.new(0, 0) or GuiService:GetGuiInset()
        local fraction = math.clamp(
            (position.Y - topLeftInset.Y - brightness.AbsolutePosition.Y) / brightness.AbsoluteSize.Y,
            0,
            1
        )
        brightnessValue = 1 - fraction
        applyPickerColor()
    end

    wheel.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            wheelDragging = true
            updateWheel(UserInputService:GetMouseLocation())
        elseif input.UserInputType == Enum.UserInputType.Touch then
            activeWheelTouch = input
            updateWheel(input.Position)
        end
    end)
    brightness.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            brightnessDragging = true
            updateBrightness(UserInputService:GetMouseLocation())
        elseif input.UserInputType == Enum.UserInputType.Touch then
            activeBrightnessTouch = input
            updateBrightness(input.Position)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if wheelDragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            updateWheel(UserInputService:GetMouseLocation())
        elseif input == activeWheelTouch then
            updateWheel(input.Position)
        end

        if brightnessDragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            updateBrightness(UserInputService:GetMouseLocation())
        elseif input == activeBrightnessTouch then
            updateBrightness(input.Position)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            wheelDragging = false
            brightnessDragging = false
        end
        if input == activeWheelTouch then activeWheelTouch = nil end
        if input == activeBrightnessTouch then activeBrightnessTouch = nil end
    end)

    ConfigControls.Red = setFromSettings
    ConfigControls.Green = setFromSettings
    ConfigControls.Blue = setFromSettings
    registerRefresh(function(color)
        color = color or themeColor()
        cardStroke.Color = color:Lerp(GlassPalette.Hairline, 0.76)
        cardGradient.Color = liquidColors(color, 0.94)
        previewStroke.Color = color:Lerp(Color3.fromRGB(255, 255, 255), 0.45)
    end)
    redrawPicker()
    return pickerCard, setFromSettings
end

addSection("--- KEYBINDS ---")

local waitingForBindingSetting
local BindKeyButtons = {}
local BindModeButtons = {}
local BindLabels = {}

local function bindingDisplay(binding)
    local name = binding and binding.Name or "None"
    local aliases = {
        MouseButton1 = "M1",
        MouseButton2 = "M2",
        MouseButton3 = "M3",
    }
    return aliases[name] or name
end

local keyButton = create("TextButton", Content, {
    Size = UDim2.new(1, 0, 0, 42),
    BackgroundColor3 = GlassPalette.Surface,
    BackgroundTransparency = 0.34,
    BorderSizePixel = 0,
    Text = "   Toggle Menu: [" .. bindingDisplay(Settings.MenuKey) .. "]",
    TextColor3 = GlassPalette.Text,
    TextSize = 11,
    Font = Enum.Font.GothamMedium,
    TextXAlignment = Enum.TextXAlignment.Left,
    AutoButtonColor = false,
})
addCorner(keyButton, 12)
do
    local stroke = addStroke(keyButton, GlassPalette.Hairline, 1, 0.88)
    registerRefresh(function(color)
        stroke.Color = (color or themeColor()):Lerp(GlassPalette.Hairline, 0.76)
    end)
end
addLiquidHover(keyButton, 0.34, 0.23)
keyButton.MouseButton1Click:Connect(function()
    waitingForBindingSetting = "MenuKey"
    keyButton.Text = "   Press any key or mouse button..."
end)
BindKeyButtons.MenuKey = keyButton
BindLabels.MenuKey = "Toggle Menu"

local function addBindControl(label, bindingSetting, modeSetting)
    local row = create("Frame", Content, {
        Size = UDim2.new(1, 0, 0, 42),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    })
    local bindButton = create("TextButton", row, {
        Size = UDim2.new(0.68, -3, 1, 0),
        BackgroundColor3 = GlassPalette.Surface,
        BackgroundTransparency = 0.34,
        BorderSizePixel = 0,
        Text = "   " .. label .. ": [" .. bindingDisplay(Settings[bindingSetting]) .. "]",
        TextColor3 = GlassPalette.Text,
        TextSize = 11,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left,
        AutoButtonColor = false,
    })
    local modeButton = create("TextButton", row, {
        Size = UDim2.new(0.32, -3, 1, 0),
        Position = UDim2.new(0.68, 3, 0, 0),
        BackgroundColor3 = GlassPalette.Raised,
        BackgroundTransparency = 0.26,
        BorderSizePixel = 0,
        Text = string.upper(Settings[modeSetting]),
        TextColor3 = themeColor(),
        TextSize = 10,
        Font = Enum.Font.GothamMedium,
        AutoButtonColor = false,
    })
    addCorner(bindButton, 12)
    addCorner(modeButton, 12)
    local bindStroke = addStroke(bindButton, GlassPalette.Hairline, 1, 0.88)
    local modeStroke = addStroke(modeButton, GlassPalette.Hairline, 1, 0.82)
    addLiquidGradient(bindButton, 8)
    addLiquidGradient(modeButton, 8)
    addLiquidHover(bindButton, 0.34, 0.23)
    addLiquidHover(modeButton, 0.26, 0.16)
    registerRefresh(function(color)
        color = color or themeColor()
        bindStroke.Color = color:Lerp(GlassPalette.Hairline, 0.78)
        modeStroke.Color = color:Lerp(GlassPalette.Hairline, 0.60)
        modeButton.TextColor3 = color:Lerp(GlassPalette.Text, 0.68)
    end)

    local function setMode(value)
        local mode = value == "Hold" and "Hold" or "Toggle"
        Settings[modeSetting] = mode
        modeButton.Text = string.upper(mode)
        if modeSetting == "TeleportBindMode" then
            TeleportBindHeld = false
            TeleportBindToggled = false
            nextTeleportBindAt = 0
        elseif modeSetting == "BackstabTeleportBindMode" then
            local state = RuntimeEnvironment.uorkeeBackstabState
            state.Held, state.Toggled, state.Target = false, false, nil
        elseif modeSetting == "AimbotBindMode" then
            AimbotBindHeld = false
        elseif modeSetting == "TriggerbotBindMode" then
            TriggerbotBindHeld = false
        elseif modeSetting == "NoclipBindMode" then
            local state = RuntimeEnvironment.uorkeeMovementState
            if state then state.NoclipHeld = false end
        elseif modeSetting == "FlyBindMode" then
            local state = RuntimeEnvironment.uorkeeMovementState
            if state then
                state.FlyHeld = false
                if state.RestoreFly then state.RestoreFly() end
            end
        elseif modeSetting == "ThirdPersonBindMode" then
            local state = RuntimeEnvironment.uorkeeThirdPersonState
            if state then state.Held = false end
        end
        queueAutoSave()
    end

    bindButton.MouseButton1Click:Connect(function()
        waitingForBindingSetting = bindingSetting
        bindButton.Text = "   Press any key or mouse button..."
    end)
    modeButton.MouseButton1Click:Connect(function()
        setMode(Settings[modeSetting] == "Hold" and "Toggle" or "Hold")
    end)

    BindKeyButtons[bindingSetting] = bindButton
    BindModeButtons[modeSetting] = modeButton
    BindLabels[bindingSetting] = label
    ConfigControls[modeSetting] = setMode
    return row
end

addBindControl("Teleport", "TeleportKey", "TeleportBindMode")
addBindControl("Behind Target", "BackstabTeleportKey", "BackstabTeleportBindMode")
addBindControl("Aimbot", "AimbotKey", "AimbotBindMode")
addBindControl("Triggerbot", "TriggerbotKey", "TriggerbotBindMode")
addBindControl("Noclip", "NoclipKey", "NoclipBindMode")
addBindControl("Fly", "FlyKey", "FlyBindMode")
addBindControl("Third Person", "ThirdPersonKey", "ThirdPersonBindMode")
do
    local button = keyButton:Clone()
    button.Parent = Content
    button.Text = "   Emote Wheel (hold): [" .. bindingDisplay(Settings.EmoteKey) .. "]"
    BindKeyButtons.EmoteKey = button
    BindLabels.EmoteKey = "Emote Wheel (hold)"
    addLiquidHover(button, 0.34, 0.23)
    button.MouseButton1Click:Connect(function()
        waitingForBindingSetting = "EmoteKey"
        button.Text = "   Press any key or mouse button..."
    end)
end

refreshKeyButtons = function()
    for settingKey, button in pairs(BindKeyButtons) do
        button.Text = "   " .. BindLabels[settingKey] .. ": ["
            .. bindingDisplay(Settings[settingKey]) .. "]"
    end
    for settingKey, button in pairs(BindModeButtons) do
        button.Text = string.upper(Settings[settingKey])
    end
end

local function addAction(text, callback)
    local button = create("TextButton", Content, {
        Size = UDim2.new(1, 0, 0, 42),
        BackgroundColor3 = GlassPalette.Raised,
        BackgroundTransparency = 0.26,
        BorderSizePixel = 0,
        Text = text,
        TextColor3 = GlassPalette.Text,
        TextSize = 11,
        Font = Enum.Font.GothamMedium,
        AutoButtonColor = false,
    })
    addCorner(button, 12)
    local stroke = addStroke(button, GlassPalette.Hairline, 1, 0.84)
    addLiquidHover(button, 0.26, 0.14)
    registerRefresh(function(color)
        stroke.Color = (color or themeColor()):Lerp(GlassPalette.Hairline, 0.62)
    end)
    button.MouseButton1Click:Connect(callback)
    return button
end

function MenuUI.makeSettingsCard(title, description)
    local card = create("Frame", Content, {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = GlassPalette.Surface,
        BackgroundTransparency = 0.35,
        BorderSizePixel = 0,
    })
    addCorner(card, 18)
    local stroke = addStroke(card, themeColor():Lerp(GlassPalette.Hairline, 0.58), 1, 0.78)
    local gradient = addLiquidGradient(card, 6)
    create("UIPadding", card, {
        PaddingTop = UDim.new(0, 13), PaddingBottom = UDim.new(0, 16),
        PaddingLeft = UDim.new(0, 15), PaddingRight = UDim.new(0, 15),
    })
    create("UIListLayout", card, {
        Padding = UDim.new(0, 9), SortOrder = Enum.SortOrder.LayoutOrder,
    })
    create("TextLabel", card, {
        Size = UDim2.new(1, 0, 0, 23), BackgroundTransparency = 1,
        Text = title, TextColor3 = GlassPalette.Text, TextSize = 15,
        Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left,
    })
    create("TextLabel", card, {
        Size = UDim2.new(1, 0, 0, 33), BackgroundTransparency = 1,
        Text = description, TextColor3 = GlassPalette.SecondaryText, TextSize = 11,
        TextWrapped = true, Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
    })
    local body = create("Frame", card, {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
    })
    create("UIListLayout", body, {
        Padding = UDim.new(0, 9), SortOrder = Enum.SortOrder.LayoutOrder,
    })
    registerRefresh(function(color)
        color = color or themeColor()
        stroke.Color = color:Lerp(GlassPalette.Hairline, 0.58)
        gradient.Color = liquidColors(color, 0.94)
    end)
    return card, body
end

Content = MenuUI.Pages.combat
do
    local combatPage = Content
    local _, basicsBody = MenuUI.makeSettingsCard("Combat Basics", "Team filtering and on-screen hit / kill notifications.")
    Content = basicsBody
    addToggle("Team Check", Settings.TeamCheck, function(value)
        Settings.TeamCheck = value
    end, "TeamCheck")
    addToggle("Hit / Kill Notifications", Settings.CombatNotificationsEnabled, function(value)
        Settings.CombatNotificationsEnabled = value
    end, "CombatNotificationsEnabled")
    Content = combatPage
end

Content = MenuUI.Pages.movement
do
local movementPage = Content
local _, movementBody = MenuUI.makeSettingsCard("Movement", "Fly: WASD to move, Space up, Ctrl down. Set its bind in Keybinds.")
Content = movementBody
addToggle("Noclip", Settings.NoclipEnabled, function(value)
    Settings.NoclipEnabled = value
end, "NoclipEnabled")
addToggle("Ultra Fly", Settings.FlyEnabled, function(value)
    Settings.FlyEnabled = value
end, "FlyEnabled")
addSlider("Fly Speed (studs/s): ", 10, 300, Settings.FlySpeed, 0, function(value)
    Settings.FlySpeed = value
end, "FlySpeed")
addToggle("Infinite Jump", Settings.InfiniteJumpEnabled, function(value)
    Settings.InfiniteJumpEnabled = value
end, "InfiniteJumpEnabled")
Content = movementPage
local _, cameraBody = MenuUI.makeSettingsCard("Third Person", "Show your character even when the game tries to force first person.")
Content = cameraBody
addToggle("Force Third Person", Settings.ForceThirdPersonEnabled, function(value)
    Settings.ForceThirdPersonEnabled = value
end, "ForceThirdPersonEnabled")
addSlider("Third Person Distance: ", 4, 20, Settings.ThirdPersonDistance, 1, function(value)
    Settings.ThirdPersonDistance = value
end, "ThirdPersonDistance")
Content = movementPage
local _, networkBody = MenuUI.makeSettingsCard("Network Simulation", "Fake lag timing; only works in supported executors.")
Content = networkBody
addToggle("Fake Lag" .. (SetHiddenProperty and "" or " [unsupported]"), Settings.FakeLagEnabled, function(value)
    Settings.FakeLagEnabled = value
end, "FakeLagEnabled")
addSlider("Fake Lag Hold: ", 0.05, 0.8, Settings.FakeLagHold, 2, function(value)
    Settings.FakeLagHold = value
end, "FakeLagHold")
addSlider("Fake Lag Release: ", 0.01, 0.2, Settings.FakeLagRelease, 2, function(value)
    Settings.FakeLagRelease = value
end, "FakeLagRelease")
Content = movementPage
end

MenuUI.TrailSlots = {
    {"Head", "Head"},
    {"LeftHand", "Left Arm", "LeftLowerArm", "Left Arm"},
    {"RightHand", "Right Arm", "RightLowerArm", "Right Arm"},
    {"LeftFoot", "Left Leg", "LeftLowerLeg", "Left Leg"},
    {"RightFoot", "Right Leg", "RightLowerLeg", "Right Leg"},
}
MenuUI.BuildTrailCard = function()
    local page = Content
    local _, body = MenuUI.makeSettingsCard("Limb Trails", "Third person only. Pick any combination to trace your movement and dances.")
    Content = body
    for _, slot in ipairs(MenuUI.TrailSlots) do
        local key = "Trail" .. slot[1]
        addToggle(slot[2], Settings[key], function(enabled)
            Settings[key] = enabled
            local third = RuntimeEnvironment.uorkeeThirdPersonState
            if third and third.RefreshTrails then third.RefreshTrails() end
        end, key)
    end
    Content = page
end
Content = MenuUI.Pages.visuals
MenuUI.BuildTrailCard()
do
    local page = Content
    local _, body = MenuUI.makeSettingsCard("Final Killcam", "3.5 seconds before the elimination, then a 1-second statue hold.")
    Content = body
    addToggle("Final Killcam", Settings.FinalKillcamEnabled, function(enabled)
        Settings.FinalKillcamEnabled = enabled
        local replay = RuntimeEnvironment.uorkeeKillReplay
        if not enabled and replay then replay.Stop() end
    end, "FinalKillcamEnabled")
    Content = page
end
do
local visualsPage = Content
local _, cameraBody = MenuUI.makeSettingsCard("Scope Overlay", "Replace weapon scope images with clean cross bars.")
Content = cameraBody
addToggle("Custom Scope", Settings.CustomScopeEnabled, function(value)
    Settings.CustomScopeEnabled = value
end, "CustomScopeEnabled")
Content = visualsPage
local _, espBody = MenuUI.makeSettingsCard("ESP & Map", "Player labels and diagnostic danger-zone boundaries.")
Content = espBody
addToggle("Enable ESP", Settings.ESPEnabled, function(value) Settings.ESPEnabled = value end, "ESPEnabled")
addToggle("Names ESP", Settings.NamesESP, function(value) Settings.NamesESP = value end, "NamesESP")
addToggle("Map Boundary ESP [diagnostic]", Settings.BoundaryESPEnabled, function(value)
    Settings.BoundaryESPEnabled = value
    local setter = RuntimeEnvironment.uorkeeSetBoundaryESP
    if type(setter) == "function" then setter(value) end
end, "BoundaryESPEnabled")
Content = visualsPage
local _, statueBody = MenuUI.makeSettingsCard("Death Statue", "A neon memorial for enemies whose elimination was yours.")
Content = statueBody
addToggle("Neon Statue On Death", Settings.DeathStatueEnabled, function(value)
    Settings.DeathStatueEnabled = value
end, "DeathStatueEnabled")
addTextInput("Statue Text", Settings.DeathStatueText, function(value)
    Settings.DeathStatueText = value
end, "DeathStatueText", "Use {player} for the player's name")
Content = visualsPage
end

Content = MenuUI.Pages.combat
do
local combatPage = Content
local _, aimBody = MenuUI.makeSettingsCard("Aim & Trigger", "Aimbot target tracking and automatic firing. Knife uses RMB.")
Content = aimBody
addToggle("Enable Aimbot", Settings.AimbotEnabled, function(value) Settings.AimbotEnabled = value end, "AimbotEnabled")
addToggle("Auto Fire (Knife: RMB)", Settings.TriggerbotEnabled, function(value)
    Settings.TriggerbotEnabled = value
end, "TriggerbotEnabled")
Content = combatPage
end

Content = MenuUI.Pages.audio
do
    local audioPage = Content
    local _, hitBody = MenuUI.makeSettingsCard("Hit Sound", "A short confirmation when your shot hits an enemy.")
    Content = hitBody
    addToggle("Enable Hit Sound", Settings.HitSoundEnabled, function(value)
        Settings.HitSoundEnabled = value
    end, "HitSoundEnabled")
    addSlider("Volume: ", 0, 1, Settings.HitSoundVolume, 2, function(value)
        Settings.HitSoundVolume = value
    end, "HitSoundVolume")
    addSlider("Pitch: ", 0.55, 1.25, Settings.HitSoundPitch, 2, function(value)
        Settings.HitSoundPitch = value
    end, "HitSoundPitch")
    addToggle("Custom Sound (OFF = default XP orb)", Settings.HitSoundUseCustom, function(value)
        Settings.HitSoundUseCustom = value
    end, "HitSoundUseCustom")
    addTextInput("Hit Sound ID", Settings.HitSoundCustomId, function(value)
        Settings.HitSoundCustomId = value
    end, "HitSoundCustomId", "123456789 or rbxassetid://123456789")
    addAction("Preview Hit Sound", function()
        local preview = RuntimeEnvironment.uorkeePreviewCombatSound
        if preview then preview("hit") end
    end)

    Content = audioPage
    local _, killBody = MenuUI.makeSettingsCard("Kill Sound", "Plays once when an enemy's death is attributed to you.")
    Content = killBody
    addToggle("Enable Kill Sound", Settings.KillSoundEnabled, function(value)
        Settings.KillSoundEnabled = value
    end, "KillSoundEnabled")
    addSlider("Volume: ", 0, 1, Settings.KillSoundVolume, 2, function(value)
        Settings.KillSoundVolume = value
    end, "KillSoundVolume")
    addSlider("Pitch: ", 0.5, 1.5, Settings.KillSoundPitch, 2, function(value)
        Settings.KillSoundPitch = value
    end, "KillSoundPitch")
    addToggle("Custom Sound (OFF = default low XP orb)", Settings.KillSoundUseCustom, function(value)
        Settings.KillSoundUseCustom = value
    end, "KillSoundUseCustom")
    addTextInput("Kill Sound ID", Settings.KillSoundCustomId, function(value)
        Settings.KillSoundCustomId = value
    end, "KillSoundCustomId", "123456789 or rbxassetid://123456789")
    addAction("Preview Kill Sound", function()
        local preview = RuntimeEnvironment.uorkeePreviewCombatSound
        if preview then preview("kill") end
    end)

    Content = audioPage
    local _, musicBody = MenuUI.makeSettingsCard("Victory Music", "After all opponents are out, one of these tracks plays until the next round.")
    Content = musicBody
    addToggle("Enable Victory Music", Settings.VictoryMusicEnabled, function(value)
        Settings.VictoryMusicEnabled = value
        if not value and stopVictoryMusic then stopVictoryMusic(false) end
        if value and requestVictoryMusicEvaluation then task.defer(requestVictoryMusicEvaluation) end
    end, "VictoryMusicEnabled")
    addSlider("Music Volume: ", 0, 1, Settings.VictoryMusicVolume, 2, function(value)
        Settings.VictoryMusicVolume = value
        if updateVictoryMusicVolume then updateVictoryMusicVolume(value) end
    end, "VictoryMusicVolume")
    for slot = 1, 5 do
        local slotNumber = slot
        local settingKey = "VictoryMusicId" .. tostring(slot)
        local offsetKey = "VictoryMusicStartOffset" .. tostring(slot)
        local _, trackBody = MenuUI.makeSettingsCard("Track " .. tostring(slot), "Optional audio ID, start offset and preview.")
        Content = trackBody
        addTextInput("Audio ID", Settings[settingKey], function(value)
            Settings[settingKey] = value
            if requestVictoryMusicEvaluation then task.defer(requestVictoryMusicEvaluation) end
        end, settingKey, "Roblox audio asset ID")
        addSlider("Start (seconds): ", 0, 300, Settings[offsetKey], 1, function(value)
            Settings[offsetKey] = value
            if updateVictoryMusicOffset then updateVictoryMusicOffset(slotNumber, value) end
        end, offsetKey)
        addAction("Preview / Stop Track " .. tostring(slot), function()
            local preview = RuntimeEnvironment.uorkeePreviewVictoryMusic
            if preview then preview(slotNumber) end
        end)
        Content = musicBody
    end
    Content = audioPage
end

Content = MenuUI.Pages.combat
do
local combatPage = Content
local _, targetBody = MenuUI.makeSettingsCard("Targeting", "Visibility checks and aim speed.")
Content = targetBody
addToggle("Wall Check", Settings.WallCheck, function(value) Settings.WallCheck = value end, "WallCheck")
addSlider("Aim Speed (1=Legit, 10=Rage): ", 1, 10, Settings.AimSpeed, 0, function(value)
    Settings.AimSpeed = value
end, "AimSpeed")
Content = combatPage
end
Content = MenuUI.Pages.theme
do
local appearancePage = Content
local _, glassBody = MenuUI.makeSettingsCard("Liquid Glass", "Adjust transparency and pick any interface color.")
Content = glassBody
addSlider("Glass Transparency: ", 0, 1, Settings.MenuOpacity, 1, function(value)
    Settings.MenuOpacity = value
    Main.BackgroundTransparency = menuTransparency()
end, "MenuOpacity")
addColorPicker()
Content = appearancePage
local _, ambientBody = MenuUI.makeSettingsCard("World Ambient", "Tint the scene and fill the air with subtle glowing particles.")
Content = ambientBody
addToggle("Ambient Mode (Tint + Air Particles)", Settings.AmbientModeEnabled, function(value)
    Settings.AmbientModeEnabled = value
    local setter = RuntimeEnvironment.uorkeeSetAmbientMode
    if setter then setter(value) end
end, "AmbientModeEnabled")
addSlider("Ambient Tint Strength: ", 0.05, 0.4, Settings.AmbientTintStrength, 2, function(value)
    Settings.AmbientTintStrength = value
    local updater = RuntimeEnvironment.uorkeeUpdateAmbient
    if updater then updater() end
end, "AmbientTintStrength")
addSlider("Ambient Particle Density: ", 10, 60, Settings.AmbientParticleRate, 0, function(value)
    Settings.AmbientParticleRate = value
    local updater = RuntimeEnvironment.uorkeeUpdateAmbient
    if updater then updater() end
end, "AmbientParticleRate")
Content = appearancePage
end

Content = MenuUI.Pages.configs
addSection("--- CONFIGS ---")
local ConfigNameBox = create("TextBox", Content, {
    Size = UDim2.new(1, 0, 0, 42),
    BackgroundColor3 = GlassPalette.Surface,
    BackgroundTransparency = 0.30,
    BorderSizePixel = 0,
    Text = ConfigState.ActiveConfig,
    PlaceholderText = "Config name",
    ClearTextOnFocus = false,
    TextColor3 = GlassPalette.Text,
    PlaceholderColor3 = GlassPalette.TertiaryText,
    TextSize = 11,
    Font = Enum.Font.GothamMedium,
})
addCorner(ConfigNameBox, 12)
do
    local stroke = addStroke(ConfigNameBox, GlassPalette.Hairline, 1, 0.84)
    registerRefresh(function(color)
        stroke.Color = (color or themeColor()):Lerp(GlassPalette.Hairline, 0.62)
    end)
end

local function selectedConfigName()
    local name = sanitizeConfigName(ConfigNameBox.Text)
    ConfigNameBox.Text = name
    return name
end

ConfigNameBox.FocusLost:Connect(function()
    selectedConfigName()
end)

addToggle("Auto Save", ConfigState.AutoSave, function(value)
    ConfigState.AutoSave = value
    local success, stateError = saveConfigState()
    if not success then
        setConfigStatus("State save failed: " .. tostring(stateError), false)
    elseif not value then
        setConfigStatus("Auto Save disabled", true)
    else
        queueAutoSave()
        setConfigStatus("Auto Save enabled: default", true)
    end
end)

addSection("--- LOAD SCOPE ---")
ConfigState.LoadSectionButton = addAction(
    "Load Mode: " .. RuntimeEnvironment.uorkeeConfigSectionLabels[ConfigState.LoadSection]
        .. "  (click to change)",
    function()
        local order = RuntimeEnvironment.uorkeeConfigSectionOrder
        local currentIndex = 1
        for index, sectionName in ipairs(order) do
            if sectionName == ConfigState.LoadSection then
                currentIndex = index
                break
            end
        end
        ConfigState.LoadSection = order[currentIndex % #order + 1]
        ConfigState.LoadSectionButton.Text = "Load Mode: "
            .. RuntimeEnvironment.uorkeeConfigSectionLabels[ConfigState.LoadSection]
            .. "  (click to change)"
        saveConfigState()
        setConfigStatus("Load mode: "
            .. RuntimeEnvironment.uorkeeConfigSectionLabels[ConfigState.LoadSection], true)
    end
)

addAction("Save Config", function()
    local name = selectedConfigName()
    local success, saveError = saveConfig(name)
    if success then
        saveConfigState()
        setConfigStatus("Saved preset: " .. name .. " (Auto Save -> default)", true)
    else
        setConfigStatus("Save failed: " .. tostring(saveError), false)
    end
end)

addAction("Load Config / Selected Section", function()
    local name = selectedConfigName()
    local sectionName = ConfigState.LoadSection ~= "All" and ConfigState.LoadSection or nil
    local success, loadError = loadConfig(name, true, sectionName)
    if success then
        ConfigState.ActiveConfig = "default"
        ConfigNameBox.Text = "default"
        saveConfigState()
        queueAutoSave()
        if sectionName then
            setConfigStatus(
                "Imported " .. RuntimeEnvironment.uorkeeConfigSectionLabels[sectionName]
                    .. " from " .. name .. " into default",
                true
            )
        else
            setConfigStatus("Loaded all from " .. name .. " into default", true)
        end
    else
        setConfigStatus("Load failed: " .. tostring(loadError), false)
    end
end)

addAction("Delete Config", function()
    local name = selectedConfigName()
    if name == "default" then
        setConfigStatus("Default is universal and cannot be deleted", false)
        return
    end
    if type(DeleteFile) ~= "function" then
        setConfigStatus("Delete API unavailable", false)
        return
    end
    local path = configPath(name)
    if not fileExists(path) then
        setConfigStatus("Config not found: " .. name, false)
        return
    end
    local success, deleteError = pcall(DeleteFile, path)
    if not success then
        setConfigStatus("Delete failed: " .. tostring(deleteError), false)
        return
    end
    setConfigStatus("Deleted: " .. name, true)
end)

ConfigStatusLabel = create("TextLabel", Content, {
    Size = UDim2.new(1, 0, 0, 28),
    BackgroundTransparency = 1,
    Text = type(ReadFile) == "function" and type(WriteFile) == "function"
        and " Config system ready"
        or " Config filesystem unsupported",
    TextColor3 = type(ReadFile) == "function" and type(WriteFile) == "function"
        and Color3.fromRGB(180, 235, 180)
        or Color3.fromRGB(255, 115, 115),
    TextSize = 11,
    Font = Enum.Font.GothamMedium,
    TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left,
})

RuntimeEnvironment.uorkeeAmbientState = {
    Alive = true,
    Lighting = game:GetService("Lighting"),
}
RuntimeEnvironment.uorkeeAmbientState.ColorEffect = create(
    "ColorCorrectionEffect",
    RuntimeEnvironment.uorkeeAmbientState.Lighting,
    {
        Name = "uorkeeAmbientColor",
        Enabled = false,
        TintColor = Color3.new(1, 1, 1),
        Brightness = 0.018,
        Contrast = 0.025,
        Saturation = 0.075,
    }
)
RuntimeEnvironment.uorkeeAmbientState.ParticlePart = create("Part", workspace, {
    Name = "uorkeeAmbientParticles",
    Anchored = true,
    CanCollide = false,
    CanQuery = false,
    CanTouch = false,
    CastShadow = false,
    Transparency = 1,
    Size = Vector3.new(54, 28, 54),
    CFrame = Camera and Camera.CFrame or CFrame.new(),
})
RuntimeEnvironment.uorkeeAmbientState.Emitter = create(
    "ParticleEmitter",
    RuntimeEnvironment.uorkeeAmbientState.ParticlePart,
    {
        Name = "AmbientDust",
        Enabled = false,
        Texture = "rbxasset://textures/particles/sparkles_main.dds",
        Rate = Settings.AmbientParticleRate,
        Color = ColorSequence.new(themeColor():Lerp(Color3.new(1, 1, 1), 0.42), themeColor()),
        LightEmission = 0.82,
        LightInfluence = 0,
        EmissionDirection = Enum.NormalId.Top,
        SpreadAngle = Vector2.new(180, 180),
        Rotation = NumberRange and NumberRange.new(0, 360) or nil,
        RotSpeed = NumberRange and NumberRange.new(-18, 18) or nil,
        Shape = Enum.ParticleEmitterShape.Box,
        ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
        ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward,
        ZOffset = -0.15,
    }
)
RuntimeEnvironment.uorkeeAmbientState.GlowEmitter = create(
    "ParticleEmitter",
    RuntimeEnvironment.uorkeeAmbientState.ParticlePart,
    {
        Name = "AmbientGlow",
        Enabled = false,
        Texture = "rbxasset://textures/particles/flare_main.dds",
        Rate = math.max(4, Settings.AmbientParticleRate * 0.24),
        Color = ColorSequence.new(themeColor():Lerp(Color3.new(1, 1, 1), 0.62), themeColor()),
        LightEmission = 0.92,
        LightInfluence = 0,
        EmissionDirection = Enum.NormalId.Top,
        SpreadAngle = Vector2.new(180, 180),
        Rotation = NumberRange and NumberRange.new(0, 360) or nil,
        RotSpeed = NumberRange and NumberRange.new(-9, 9) or nil,
        Shape = Enum.ParticleEmitterShape.Box,
        ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
        ShapeInOut = Enum.ParticleEmitterShapeInOut.InAndOut,
        ZOffset = -0.2,
    }
)
pcall(function()
    local emitter = RuntimeEnvironment.uorkeeAmbientState.Emitter
    emitter.Lifetime = NumberRange.new(5, 8)
    emitter.Speed = NumberRange.new(0.18, 0.55)
    emitter.Drag = 0.3
    emitter.Acceleration = Vector3.new(0, 0.2, 0)
    emitter.Size = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.045),
        NumberSequenceKeypoint.new(0.22, 0.23),
        NumberSequenceKeypoint.new(0.78, 0.14),
        NumberSequenceKeypoint.new(1, 0),
    })
    emitter.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.16, 0.2),
        NumberSequenceKeypoint.new(0.8, 0.42),
        NumberSequenceKeypoint.new(1, 1),
    })

    local glow = RuntimeEnvironment.uorkeeAmbientState.GlowEmitter
    glow.Lifetime = NumberRange.new(4.5, 7.5)
    glow.Speed = NumberRange.new(0.06, 0.24)
    glow.Drag = 0.38
    glow.Acceleration = Vector3.new(0, 0.08, 0)
    glow.Size = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0),
        NumberSequenceKeypoint.new(0.22, 0.36),
        NumberSequenceKeypoint.new(0.72, 0.25),
        NumberSequenceKeypoint.new(1, 0),
    })
    glow.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.24, 0.46),
        NumberSequenceKeypoint.new(0.74, 0.62),
        NumberSequenceKeypoint.new(1, 1),
    })
end)

RuntimeEnvironment.uorkeeSetAmbientMode = function(enabled)
    local state = RuntimeEnvironment.uorkeeAmbientState
    if not state or not state.Alive then return end
    state.Enabled = enabled == true
    if state.ColorEffect then state.ColorEffect.Enabled = state.Enabled end
    if state.Emitter then
        state.Emitter.Enabled = state.Enabled
        if state.Enabled then pcall(function() state.Emitter:Emit(24) end) end
    end
    if state.GlowEmitter then
        state.GlowEmitter.Enabled = state.Enabled
        if state.Enabled then pcall(function() state.GlowEmitter:Emit(8) end) end
    end
end
RuntimeEnvironment.uorkeeAmbientState.SetEnabled = RuntimeEnvironment.uorkeeSetAmbientMode

RuntimeEnvironment.uorkeeUpdateAmbient = function(color)
    local state = RuntimeEnvironment.uorkeeAmbientState
    if not state or not state.Alive then return end
    color = color or themeColor()
    local strength = math.clamp(Settings.AmbientTintStrength, 0.05, 0.4)
    if state.ColorEffect then
        state.ColorEffect.TintColor = Color3.new(1, 1, 1):Lerp(color, strength)
        state.ColorEffect.Saturation = 0.045 + strength * 0.14
    end
    if state.Emitter then
        state.Emitter.Rate = Settings.AmbientParticleRate
        state.Emitter.Color = ColorSequence.new(
            color:Lerp(Color3.new(1, 1, 1), 0.52),
            color:Lerp(Color3.new(1, 1, 1), 0.04)
        )
    end
    if state.GlowEmitter then
        state.GlowEmitter.Rate = math.max(4, Settings.AmbientParticleRate * 0.24)
        state.GlowEmitter.Color = ColorSequence.new(
            color:Lerp(Color3.new(1, 1, 1), 0.7),
            color:Lerp(Color3.new(1, 1, 1), 0.16)
        )
    end
end
RuntimeEnvironment.uorkeeAmbientState.Update = RuntimeEnvironment.uorkeeUpdateAmbient
registerRefresh(RuntimeEnvironment.uorkeeUpdateAmbient)

RunService:UnbindFromRenderStep("uorkeeAmbientMode")
RunService:BindToRenderStep("uorkeeAmbientMode", Enum.RenderPriority.Camera.Value + 5, function()
    local state = RuntimeEnvironment.uorkeeAmbientState
    if not state or not state.Alive or not state.Enabled or not state.ParticlePart then return end
    local currentCamera = workspace.CurrentCamera
    if currentCamera then
        state.ParticlePart.CFrame = currentCamera.CFrame * CFrame.new(0, 0, -11)
    end
end)

RuntimeEnvironment.uorkeeAmbientModeCleanup = function()
    local state = RuntimeEnvironment.uorkeeAmbientState
    if not state then return end
    state.Alive = false
    pcall(function() RunService:UnbindFromRenderStep("uorkeeAmbientMode") end)
    if state.ColorEffect then pcall(function() state.ColorEffect:Destroy() end) end
    if state.ParticlePart then pcall(function() state.ParticlePart:Destroy() end) end
    if RuntimeEnvironment.uorkeeSetAmbientMode == state.SetEnabled then
        RuntimeEnvironment.uorkeeSetAmbientMode = nil
    end
    if RuntimeEnvironment.uorkeeUpdateAmbient == state.Update then
        RuntimeEnvironment.uorkeeUpdateAmbient = nil
    end
    if RuntimeEnvironment.uorkeeAmbientState == state then
        RuntimeEnvironment.uorkeeAmbientState = nil
        RuntimeEnvironment.uorkeeAmbientModeCleanup = nil
    end
end
RuntimeEnvironment.uorkeeSetAmbientMode(Settings.AmbientModeEnabled)

do
    RuntimeEnvironment.uorkeeBoundaryState = {
        Alive = true,
        Enabled = false,
        Refreshing = false,
        NextRefresh = 0,
        Markers = {},
        Approximate = {},
        Connections = {},
        DetectedParts = {},
        Bounds = nil,
        UsingApproximate = false,
        CollectionService = game:GetService("CollectionService"),
        Folder = create("Folder", workspace, {Name = "uorkeeBoundaryVisuals"}),
    }

    RuntimeEnvironment.uorkeeBoundaryState.MatchText = function(value)
        local text = string.lower(tostring(value or "")):gsub("[%s_%-%.%/]", "")
        for _, keyword in ipairs({
            "outofbound", "boundary", "killzone", "killpart", "killbrick",
            "killplane", "deathzone", "deadzone", "damagezone", "lethal",
            "mapedge", "worldedge", "void", "barrier", "borderwall",
        }) do
            if string.find(text, keyword, 1, true) then return true end
        end
        return false
    end

    RuntimeEnvironment.uorkeeBoundaryState.IsIgnored = function(part)
        local state = RuntimeEnvironment.uorkeeBoundaryState
        if not state or not part or not part:IsA("BasePart") then return true end
        if state.Folder and part:IsDescendantOf(state.Folder) then return true end

        local cursor = part
        while cursor and cursor ~= workspace do
            local name = string.lower(cursor.Name)
            if string.sub(name, 1, 6) == "uorkee"
                or name == "kesicihubv2"
                or name == "camera" then
                return true
            end
            cursor = cursor.Parent
        end

        local characterModel = part:FindFirstAncestorOfClass("Model")
        return characterModel and Players:GetPlayerFromCharacter(characterModel) ~= nil
    end

    RuntimeEnvironment.uorkeeBoundaryState.HasBoundarySignal = function(part)
        local state = RuntimeEnvironment.uorkeeBoundaryState
        if not state or state.IsIgnored(part) then return false end

        local cursor = part
        for _ = 1, 6 do
            if not cursor or cursor == workspace then break end
            if state.MatchText(cursor.Name) then return true end

            for attributeName, attributeValue in pairs(cursor:GetAttributes()) do
                if state.MatchText(attributeName)
                    and attributeValue ~= false
                    and attributeValue ~= 0
                    and attributeValue ~= "" then
                    return true
                end
                if type(attributeValue) == "string" and state.MatchText(attributeValue) then
                    return true
                end
            end

            local ok, tags = pcall(state.CollectionService.GetTags, state.CollectionService, cursor)
            if ok and type(tags) == "table" then
                for _, tag in ipairs(tags) do
                    if state.MatchText(tag) then return true end
                end
            end
            cursor = cursor.Parent
        end

        local size = part.Size
        local floorVolume = size.X >= 45 and size.Z >= 45 and size.Y <= 18
        local wallVolume = size.Y >= 18
            and math.max(size.X, size.Z) >= 28
            and math.min(size.X, size.Z) <= 12
        return part.Anchored
            and part.CanTouch
            and part.Transparency >= 0.92
            and (floorVolume or wallVolume)
    end

    RuntimeEnvironment.uorkeeBoundaryState.IsMapGeometry = function(part, root)
        local state = RuntimeEnvironment.uorkeeBoundaryState
        if not state or state.IsIgnored(part) or not root then return false end
        if not part.Anchored or not part.CanCollide or part.Transparency >= 0.98 then return false end
        if part.Size.X > 1200 or part.Size.Y > 500 or part.Size.Z > 1200 then return false end
        if math.abs(part.Position.Y - root.Position.Y) > 180 then return false end
        local horizontal = Vector2.new(
            part.Position.X - root.Position.X,
            part.Position.Z - root.Position.Z
        ).Magnitude
        return horizontal <= 620 + math.max(part.Size.X, part.Size.Z) * 0.5
    end

    RuntimeEnvironment.uorkeeBoundaryState.CreateMarker = function(part)
        local state = RuntimeEnvironment.uorkeeBoundaryState
        if not state or not state.Alive or not part or not part.Parent then return end
        local color = themeColor()
        local fill = create("BoxHandleAdornment", state.Folder, {
            Name = "DetectedBoundaryFill",
            Adornee = part,
            AlwaysOnTop = true,
            Size = part.Size + Vector3.new(0.12, 0.12, 0.12),
            Color3 = color,
            Transparency = 0.78,
            ZIndex = 8,
        })
        local outline = create("SelectionBox", state.Folder, {
            Name = "DetectedBoundaryOutline",
            Adornee = part,
            Color3 = color,
            SurfaceColor3 = color,
            SurfaceTransparency = 0.9,
            LineThickness = 0.055,
        })
        state.Markers[part] = {
            Fill = fill,
            Outline = outline,
        }
    end

    RuntimeEnvironment.uorkeeBoundaryState.ClearApproximate = function()
        local state = RuntimeEnvironment.uorkeeBoundaryState
        if not state then return end
        for _, data in ipairs(state.Approximate) do
            if data.Outline then pcall(function() data.Outline:Destroy() end) end
            if data.Part then pcall(function() data.Part:Destroy() end) end
        end
        table.clear(state.Approximate)
    end

    RuntimeEnvironment.uorkeeBoundaryState.CreateApproximateWall = function(name, size, position)
        local state = RuntimeEnvironment.uorkeeBoundaryState
        if not state or not state.Folder then return end
        local color = themeColor()
        local part = create("Part", state.Folder, {
            Name = name,
            Size = size,
            CFrame = CFrame.new(position),
            Anchored = true,
            CanCollide = false,
            CanTouch = false,
            CanQuery = false,
            CastShadow = false,
            Material = Enum.Material.Neon,
            Color = color:Lerp(Color3.new(0, 0, 0), 0.16),
            Transparency = 0.83,
        })
        local outline = create("SelectionBox", state.Folder, {
            Name = name .. "Outline",
            Adornee = part,
            Color3 = color,
            SurfaceColor3 = color,
            SurfaceTransparency = 0.94,
            LineThickness = 0.045,
        })
        table.insert(state.Approximate, {Part = part, Outline = outline})
    end

    RuntimeEnvironment.uorkeeBoundaryState.BuildApproximate = function(bounds)
        local state = RuntimeEnvironment.uorkeeBoundaryState
        if not state or not bounds then return end
        local width = bounds.MaxX - bounds.MinX
        local depth = bounds.MaxZ - bounds.MinZ
        if width < 24 or depth < 24 or width > 1400 or depth > 1400 then return end

        local margin = 4
        local height = math.clamp(bounds.MaxY - bounds.MinY + 34, 34, 190)
        local centreY = bounds.MinY + height * 0.5 - 5
        local centreX = (bounds.MinX + bounds.MaxX) * 0.5
        local centreZ = (bounds.MinZ + bounds.MaxZ) * 0.5
        state.CreateApproximateWall(
            "ApproxBoundaryWest",
            Vector3.new(0.65, height, depth + margin * 2),
            Vector3.new(bounds.MinX - margin, centreY, centreZ)
        )
        state.CreateApproximateWall(
            "ApproxBoundaryEast",
            Vector3.new(0.65, height, depth + margin * 2),
            Vector3.new(bounds.MaxX + margin, centreY, centreZ)
        )
        state.CreateApproximateWall(
            "ApproxBoundaryNorth",
            Vector3.new(width + margin * 2, height, 0.65),
            Vector3.new(centreX, centreY, bounds.MinZ - margin)
        )
        state.CreateApproximateWall(
            "ApproxBoundarySouth",
            Vector3.new(width + margin * 2, height, 0.65),
            Vector3.new(centreX, centreY, bounds.MaxZ + margin)
        )
    end

    RuntimeEnvironment.uorkeeBoundaryState.Refresh = function()
        local state = RuntimeEnvironment.uorkeeBoundaryState
        if not state or not state.Alive or not state.Enabled or state.Refreshing then return end
        state.Refreshing = true

        local character = LocalPlayer.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local seen = {}
        local detectedCount = 0
        local minX, maxX, minY, maxY, minZ, maxZ

        for _, object in ipairs(workspace:GetDescendants()) do
            if object:IsA("BasePart") and not state.IsIgnored(object) then
                local nearCurrentMap = not root
                    or (Vector2.new(
                        object.Position.X - root.Position.X,
                        object.Position.Z - root.Position.Z
                    ).Magnitude <= 760 + math.max(object.Size.X, object.Size.Z) * 0.5)

                if nearCurrentMap and state.HasBoundarySignal(object) then
                    seen[object] = true
                    detectedCount += 1
                    if not state.Markers[object] then state.CreateMarker(object) end
                end

                if state.IsMapGeometry(object, root) then
                    local half = object.Size * 0.5
                    local frame = object.CFrame
                    local extentX = math.abs(frame.RightVector.X) * half.X
                        + math.abs(frame.UpVector.X) * half.Y
                        + math.abs(frame.LookVector.X) * half.Z
                    local extentY = math.abs(frame.RightVector.Y) * half.X
                        + math.abs(frame.UpVector.Y) * half.Y
                        + math.abs(frame.LookVector.Y) * half.Z
                    local extentZ = math.abs(frame.RightVector.Z) * half.X
                        + math.abs(frame.UpVector.Z) * half.Y
                        + math.abs(frame.LookVector.Z) * half.Z
                    minX = math.min(minX or math.huge, object.Position.X - extentX)
                    maxX = math.max(maxX or -math.huge, object.Position.X + extentX)
                    minY = math.min(minY or math.huge, object.Position.Y - extentY)
                    maxY = math.max(maxY or -math.huge, object.Position.Y + extentY)
                    minZ = math.min(minZ or math.huge, object.Position.Z - extentZ)
                    maxZ = math.max(maxZ or -math.huge, object.Position.Z + extentZ)
                end
            end
        end

        for source, data in pairs(state.Markers) do
            if not seen[source] or not source.Parent then
                if data.Fill then pcall(function() data.Fill:Destroy() end) end
                if data.Outline then pcall(function() data.Outline:Destroy() end) end
                state.Markers[source] = nil
            elseif data.Fill then
                data.Fill.Size = source.Size + Vector3.new(0.12, 0.12, 0.12)
            end
        end

        state.ClearApproximate()
        state.DetectedParts = seen
        state.UsingApproximate = detectedCount == 0
        state.Bounds = minX and {
            MinX = minX, MaxX = maxX,
            MinY = minY, MaxY = maxY,
            MinZ = minZ, MaxZ = maxZ,
        } or nil
        if state.UsingApproximate then state.BuildApproximate(state.Bounds) end
        state.Refreshing = false
    end

    RuntimeEnvironment.uorkeeBoundaryState.UpdateColor = function(color)
        local state = RuntimeEnvironment.uorkeeBoundaryState
        if not state or not state.Alive then return end
        color = color or themeColor()
        for _, data in pairs(state.Markers) do
            if data.Fill then data.Fill.Color3 = color end
            if data.Outline then
                data.Outline.Color3 = color
                data.Outline.SurfaceColor3 = color
            end
        end
        for _, data in ipairs(state.Approximate) do
            if data.Part then data.Part.Color = color:Lerp(Color3.new(0, 0, 0), 0.16) end
            if data.Outline then
                data.Outline.Color3 = color
                data.Outline.SurfaceColor3 = color
            end
        end
    end

    RuntimeEnvironment.uorkeeSetBoundaryESP = function(enabled)
        local state = RuntimeEnvironment.uorkeeBoundaryState
        if not state or not state.Alive then return end
        state.Enabled = enabled == true
        if state.Enabled then
            state.NextRefresh = 0
            task.defer(state.Refresh)
        else
            for _, data in pairs(state.Markers) do
                if data.Fill then pcall(function() data.Fill:Destroy() end) end
                if data.Outline then pcall(function() data.Outline:Destroy() end) end
            end
            table.clear(state.Markers)
            table.clear(state.DetectedParts)
            state.ClearApproximate()
            state.Bounds = nil
            state.UsingApproximate = false
        end
    end
    RuntimeEnvironment.uorkeeBoundaryState.SetEnabled = RuntimeEnvironment.uorkeeSetBoundaryESP

    RuntimeEnvironment.uorkeeBoundaryState.Connections[1] = RunService.Heartbeat:Connect(function()
        local state = RuntimeEnvironment.uorkeeBoundaryState
        if not state or not state.Alive or not state.Enabled then return end
        local now = os.clock()
        local pulse = (math.sin(now * 3.2) + 1) * 0.5
        for _, data in pairs(state.Markers) do
            if data.Fill then data.Fill.Transparency = 0.72 + pulse * 0.1 end
            if data.Outline then data.Outline.SurfaceTransparency = 0.86 + pulse * 0.08 end
        end
        for _, data in ipairs(state.Approximate) do
            if data.Part then data.Part.Transparency = 0.78 + pulse * 0.1 end
            if data.Outline then data.Outline.SurfaceTransparency = 0.9 + pulse * 0.06 end
        end
        if now >= state.NextRefresh then
            state.NextRefresh = now + 4
            task.defer(state.Refresh)
        end
    end)
    RuntimeEnvironment.uorkeeBoundaryState.Connections[2] = workspace.DescendantRemoving:Connect(function(object)
        local state = RuntimeEnvironment.uorkeeBoundaryState
        local data = state and state.Markers[object]
        if not data then return end
        if data.Fill then pcall(function() data.Fill:Destroy() end) end
        if data.Outline then pcall(function() data.Outline:Destroy() end) end
        state.Markers[object] = nil
        state.DetectedParts[object] = nil
    end)
    RuntimeEnvironment.uorkeeBoundaryState.Connections[3] = workspace.ChildAdded:Connect(function()
        local state = RuntimeEnvironment.uorkeeBoundaryState
        if state and state.Alive and state.Enabled then state.NextRefresh = 0 end
    end)
    RuntimeEnvironment.uorkeeBoundaryState.Connections[4] = LocalPlayer.CharacterAdded:Connect(function()
        local state = RuntimeEnvironment.uorkeeBoundaryState
        if state and state.Alive and state.Enabled then state.NextRefresh = 0 end
    end)

    registerRefresh(function(color)
        local state = RuntimeEnvironment.uorkeeBoundaryState
        if state and state.UpdateColor then state.UpdateColor(color) end
    end)

    RuntimeEnvironment.uorkeeBoundaryCleanup = function()
        local state = RuntimeEnvironment.uorkeeBoundaryState
        if not state then return end
        state.Alive = false
        for _, connection in ipairs(state.Connections) do
            pcall(function() connection:Disconnect() end)
        end
        table.clear(state.Connections)
        if state.Folder then pcall(function() state.Folder:Destroy() end) end
        if RuntimeEnvironment.uorkeeSetBoundaryESP == state.SetEnabled then
            RuntimeEnvironment.uorkeeSetBoundaryESP = nil
        end
        if RuntimeEnvironment.uorkeeBoundaryState == state then
            RuntimeEnvironment.uorkeeBoundaryState = nil
            RuntimeEnvironment.uorkeeBoundaryCleanup = nil
        end
    end

    RuntimeEnvironment.uorkeeSetBoundaryESP(Settings.BoundaryESPEnabled)
end

local PlayerESP = {}
local stopped = false
local MainInputConnection
local MainInputEndedConnection

local CombatNotificationStack = create("Frame", ScreenGui, {
    Name = "CombatNotifications",
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -24, 0, 88),
    Size = UDim2.new(0, 356, 1, -112),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Active = false,
    ZIndex = 80,
})
create("UIListLayout", CombatNotificationStack, {
    Padding = UDim.new(0, 10),
    FillDirection = Enum.FillDirection.Vertical,
    HorizontalAlignment = Enum.HorizontalAlignment.Right,
    VerticalAlignment = Enum.VerticalAlignment.Top,
    SortOrder = Enum.SortOrder.LayoutOrder,
})

local CombatNotificationState = {
    Alive = true,
    Sequence = 0,
    Items = {},
    ByPlayer = setmetatable({}, {__mode = "k"}),
}
RuntimeEnvironment.uorkeeCombatNotificationsState = CombatNotificationState

local function notificationNumber(value)
    value = math.max(tonumber(value) or 0, 0)
    if math.abs(value - math.floor(value + 0.5)) < 0.05 then
        return tostring(math.floor(value + 0.5))
    end
    return string.format("%.1f", value)
end

local function notificationPlayerName(player)
    if not player then return "UNKNOWN" end
    local displayName = tostring(player.DisplayName or "")
    local userName = tostring(player.Name or "UNKNOWN")
    if displayName ~= "" and displayName ~= userName then
        return displayName .. "  @" .. userName
    end
    return userName
end

local function notificationAccent(kind)
    local color = themeColor()
    if kind == "kill" then
        return color:Lerp(Color3.new(1, 1, 1), 0.24)
    end
    return color
end

local function dismissCombatNotification(item, immediate)
    if not item or item.Dismissing then return end
    item.Dismissing = true
    if CombatNotificationState.ByPlayer[item.Player] == item then
        CombatNotificationState.ByPlayer[item.Player] = nil
    end

    local function destroyItem()
        CombatNotificationState.Items[item.Toast] = nil
        if item.Toast and item.Toast.Parent then
            pcall(function() item.Toast:Destroy() end)
        end
    end

    if immediate or not item.Toast or not item.Toast.Parent then
        destroyItem()
        return
    end

    pcall(function()
        TweenService:Create(
            item.Toast,
            TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.In),
            {
                GroupTransparency = 1,
                Size = UDim2.new(0, 0, 0, 76),
            }
        ):Play()
    end)
    task.delay(0.26, destroyItem)
end

local function updateCombatNotification(item, kind, damage, remainingHealth, maximumHealth)
    if not item or not item.Toast or not item.Toast.Parent then return end
    item.Kind = kind
    item.LastUpdate = os.clock()
    item.RemainingHealth = math.max(tonumber(remainingHealth) or 0, 0)
    item.MaximumHealth = math.max(tonumber(maximumHealth) or 0, 0)
    if kind == "hit" then
        item.AccumulatedDamage = (item.AccumulatedDamage or 0)
            + math.max(tonumber(damage) or 0, 0)
    end

    local accent = notificationAccent(kind)
    item.Accent.BackgroundColor3 = accent
    item.Stroke.Color = accent
    item.Icon.TextColor3 = accent:Lerp(Color3.new(0, 0, 0), 0.38)
    item.BarFill.BackgroundColor3 = accent
    item.Gradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255):Lerp(accent, 0.08)),
        ColorSequenceKeypoint.new(0.48, Color3.fromRGB(244, 247, 253):Lerp(accent, 0.11)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(224, 231, 243):Lerp(accent, 0.18)),
    })

    local targetName = notificationPlayerName(item.Player)
    if kind == "kill" then
        item.Title.Text = "ELIMINATED  " .. targetName
        item.Detail.Text = "0 HP LEFT  |  TARGET DOWN"
        item.Icon.Text = "KILL"
        item.BarFill.Size = UDim2.new(0, 0, 1, 0)
    else
        item.Title.Text = "HIT  " .. targetName
        item.Detail.Text = "-" .. notificationNumber(item.AccumulatedDamage)
            .. " DAMAGE  |  " .. notificationNumber(item.RemainingHealth) .. " HP LEFT"
        item.Icon.Text = "HIT"
        local ratio = item.MaximumHealth > 0
            and math.clamp(item.RemainingHealth / item.MaximumHealth, 0, 1)
            or 0
        item.BarFill.Size = UDim2.new(ratio, 0, 1, 0)
    end

    item.Stroke.Transparency = 0.08
    pcall(function()
        TweenService:Create(
            item.Stroke,
            TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
            {Transparency = 0.42}
        ):Play()
    end)

    item.ExpireToken = {}
    local expireToken = item.ExpireToken
    task.delay(kind == "kill" and 4.2 or 3.0, function()
        if CombatNotificationState.Alive and item.ExpireToken == expireToken then
            dismissCombatNotification(item, false)
        end
    end)
end

local function createCombatNotification(player)
    CombatNotificationState.Sequence += 1
    local sequence = CombatNotificationState.Sequence
    local toast = create("CanvasGroup", CombatNotificationStack, {
        Name = "CombatToast_" .. tostring(sequence),
        Size = UDim2.new(0, 0, 0, 76),
        BackgroundColor3 = Color3.fromRGB(242, 246, 253),
        BackgroundTransparency = 0.08,
        BorderSizePixel = 0,
        GroupTransparency = 1,
        LayoutOrder = -sequence,
        ZIndex = 81,
    })
    addCorner(toast, 15)
    local stroke = addStroke(toast, themeColor(), 1.2, 0.42)
    local gradient = addLiquidGradient(toast, 16)
    local accent = create("Frame", toast, {
        Name = "Accent",
        Size = UDim2.new(0, 4, 1, -14),
        Position = UDim2.new(0, 7, 0, 7),
        BackgroundColor3 = themeColor(),
        BorderSizePixel = 0,
        ZIndex = 82,
    })
    addCorner(accent, 8)
    local title = create("TextLabel", toast, {
        Name = "Title",
        Size = UDim2.new(1, -82, 0, 24),
        Position = UDim2.new(0, 22, 0, 11),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Text = "HIT",
        TextColor3 = Color3.fromRGB(15, 20, 31),
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Font = Enum.Font.GothamBold,
        ZIndex = 82,
    })
    local detail = create("TextLabel", toast, {
        Name = "Detail",
        Size = UDim2.new(1, -42, 0, 20),
        Position = UDim2.new(0, 22, 0, 34),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Text = "",
        TextColor3 = Color3.fromRGB(54, 63, 82),
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        Font = Enum.Font.GothamMedium,
        ZIndex = 82,
    })
    local icon = create("TextLabel", toast, {
        Name = "Type",
        AnchorPoint = Vector2.new(1, 0),
        Size = UDim2.new(0, 48, 0, 22),
        Position = UDim2.new(1, -13, 0, 12),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Text = "HIT",
        TextColor3 = themeColor(),
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Right,
        Font = Enum.Font.GothamBlack,
        ZIndex = 82,
    })
    local bar = create("Frame", toast, {
        Name = "HealthBar",
        Size = UDim2.new(1, -35, 0, 4),
        Position = UDim2.new(0, 22, 1, -13),
        BackgroundColor3 = Color3.fromRGB(159, 169, 188),
        BackgroundTransparency = 0.24,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 82,
    })
    addCorner(bar, 8)
    local barFill = create("Frame", bar, {
        Name = "Fill",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = themeColor(),
        BorderSizePixel = 0,
        ZIndex = 83,
    })
    addCorner(barFill, 8)

    local item = {
        Player = player,
        Toast = toast,
        Stroke = stroke,
        Gradient = gradient,
        Accent = accent,
        Title = title,
        Detail = detail,
        Icon = icon,
        BarFill = barFill,
        Sequence = sequence,
        LastUpdate = os.clock(),
        AccumulatedDamage = 0,
    }
    CombatNotificationState.Items[toast] = item
    CombatNotificationState.ByPlayer[player] = item

    local count = 0
    local oldest
    for _, other in pairs(CombatNotificationState.Items) do
        count += 1
        if other ~= item and (not oldest or other.Sequence < oldest.Sequence) then
            oldest = other
        end
    end
    if count > 5 and oldest then dismissCombatNotification(oldest, false) end

    pcall(function()
        TweenService:Create(
            toast,
            TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
            {
                Size = UDim2.new(0, 348, 0, 76),
                GroupTransparency = 0,
            }
        ):Play()
    end)
    return item
end

local function showCombatNotification(kind, player, damage, remainingHealth, maximumHealth)
    if stopped or not CombatNotificationState.Alive
        or not Settings.CombatNotificationsEnabled or not player then return end

    local now = os.clock()
    local item = CombatNotificationState.ByPlayer[player]
    local canReuse = item and not item.Dismissing and item.Toast and item.Toast.Parent
        and (kind == "kill" or (item.Kind == "hit" and now - item.LastUpdate <= 0.8))
    if not canReuse then
        item = createCombatNotification(player)
    end
    updateCombatNotification(item, kind, damage, remainingHealth, maximumHealth)
end

local function cleanupCombatNotifications()
    if not CombatNotificationState.Alive then return end
    CombatNotificationState.Alive = false
    for _, item in pairs(CombatNotificationState.Items) do
        dismissCombatNotification(item, true)
    end
    table.clear(CombatNotificationState.Items)
    table.clear(CombatNotificationState.ByPlayer)
    if CombatNotificationStack and CombatNotificationStack.Parent then
        CombatNotificationStack:Destroy()
    end
    if RuntimeEnvironment.uorkeeCombatNotificationsState == CombatNotificationState then
        RuntimeEnvironment.uorkeeCombatNotificationsState = nil
        RuntimeEnvironment.uorkeeCombatNotificationsCleanup = nil
    end
end
RuntimeEnvironment.uorkeeCombatNotificationsCleanup = cleanupCombatNotifications

registerRefresh(function(color)
    for toast, item in pairs(CombatNotificationState.Items) do
        if not toast.Parent then
            CombatNotificationState.Items[toast] = nil
        else
            local accent = item.Kind == "kill"
                and color:Lerp(Color3.new(1, 1, 1), 0.24)
                or color
            item.Accent.BackgroundColor3 = accent
            item.Stroke.Color = accent
            item.Icon.TextColor3 = accent
            item.BarFill.BackgroundColor3 = accent
            item.Gradient.Color = liquidColors(accent, item.Kind == "kill" and 0.64 or 0.72)
        end
    end
end)

local function createPlayerESP(player)
    if player == LocalPlayer or PlayerESP[player] then
        return
    end
    PlayerESP[player] = {}
end

local function hidePlayerESP(data)
    for _, object in ipairs({data.Highlight, data.HeadBillboard, data.NameBillboard}) do
        if object then
            pcall(function() object.Enabled = false end)
        end
    end
end

local function clearPlayerESP(data)
    for _, object in ipairs({data.Highlight, data.HeadBillboard, data.NameBillboard}) do
        if object then
            pcall(function() object:Destroy() end)
        end
    end
    data.Character = nil
    data.Highlight = nil
    data.HeadBillboard = nil
    data.HeadRingStroke = nil
    data.NameBillboard = nil
    data.NameLabel = nil
end

local function removePlayerESP(player)
    local data = PlayerESP[player]
    if not data then return end
    clearPlayerESP(data)
    PlayerESP[player] = nil
end

local function teamIDByte(player)
    if not player then return nil end
    local value = player:GetAttribute("TeamID")
    if type(value) == "string" and #value > 0 then
        return string.byte(value, 1)
    end
    if type(value) == "number" then
        return value
    end
    return nil
end

local function detectedSameTeam(player)
    if not player then
        return false
    end

    -- This game stores its actual side as a one-byte TeamID string. Compare
    -- against the local byte instead of hard-coding which byte is friendly,
    -- because the assigned side can change between rounds.
    local localTeamByte = teamIDByte(LocalPlayer)
    local otherTeamByte = teamIDByte(player)
    if localTeamByte ~= nil or otherTeamByte ~= nil then
        return localTeamByte ~= nil
            and otherTeamByte ~= nil
            and localTeamByte == otherTeamByte
    end

    -- Fallbacks used by games which implement teams without Player.Team.
    for _, key in ipairs({"Team", "TeamName", "Faction", "Squad", "Side"}) do
        local localValue = LocalPlayer:GetAttribute(key)
        local otherValue = player:GetAttribute(key)
        local valueType = type(localValue)
        local comparable = (valueType == "string" and localValue ~= "")
            or valueType == "number"
        if comparable and type(otherValue) == valueType and localValue == otherValue then
            return true
        end
    end

    -- Neutral players all report the same default white TeamColor, so it must
    -- never be treated as proof that they are allies.
    if LocalPlayer.Neutral or player.Neutral then
        return false
    end
    if LocalPlayer.Team ~= nil and player.Team ~= nil then
        return LocalPlayer.Team == player.Team
    end
    if LocalPlayer.TeamColor ~= nil and player.TeamColor ~= nil then
        return LocalPlayer.TeamColor == player.TeamColor
    end
    return false
end

local function sameTeam(player)
    return Settings.TeamCheck and detectedSameTeam(player) or false
end

local function characterInfo(player)
    local character = player.Character
    if not character then return end
    local root = character:FindFirstChild("HumanoidRootPart")
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not root or not humanoid or humanoid.Health <= 0 then return end
    return character, root, humanoid
end

-- Local hit feedback. The built-in electronic ping is pitched like an XP-orb
-- pickup, so it does not depend on a third-party Roblox audio asset being public.
local HitSoundAlive = true
local ActiveCombatSounds = {}
local LastAttackInputAt = -math.huge
local LastAttackTarget = nil
local HitSoundAttackHeld = false
local LastHitSoundAt = -math.huge
local DEFAULT_COMBAT_SOUND_ID = "rbxassetid://118671160608385"

local function selectedCombatSoundId(kind)
    local customEnabled
    if kind == "kill" then
        customEnabled = Settings.KillSoundUseCustom
    else
        customEnabled = Settings.HitSoundUseCustom
    end
    if not customEnabled then
        return DEFAULT_COMBAT_SOUND_ID
    end
    local customId = kind == "kill" and Settings.KillSoundCustomId or Settings.HitSoundCustomId
    local digits = tostring(customId or ""):match("%d+")
    if not digits or #digits > 20 then
        return DEFAULT_COMBAT_SOUND_ID
    end
    return "rbxassetid://" .. digits
end

local function noteLocalAttack(targetPlayer)
    LastAttackInputAt = os.clock()
    LastAttackTarget = targetPlayer
end

local function recentLocalAttackMatches(player)
    return player ~= nil
        and LastAttackTarget == player
        and os.clock() - LastAttackInputAt <= 1.25
end

local function destroyCombatSound(sound)
    if not sound then return end
    ActiveCombatSounds[sound] = nil
    pcall(function() sound:Destroy() end)
end

local function playCombatSound(kind, preview)
    if kind ~= "hit" and kind ~= "kill" then return end
    if not HitSoundAlive or stopped then return end
    local enabled
    if kind == "kill" then
        enabled = Settings.KillSoundEnabled
    else
        enabled = Settings.HitSoundEnabled
    end
    local volume = kind == "kill" and Settings.KillSoundVolume or Settings.HitSoundVolume
    local pitch = kind == "kill" and Settings.KillSoundPitch or Settings.HitSoundPitch
    if not preview and not enabled then return end
    if volume <= 0 then return end

    local now = os.clock()
    -- Shotguns and multi-part damage can replicate several health changes in
    -- one frame; keep those as one clean confirmation sound.
    if kind == "hit" and not preview then
        if now - LastHitSoundAt < 0.035 then return end
        LastHitSoundAt = now
    end

    local sound = create("Sound", SoundService, {
        Name = kind == "kill" and "uorkeeKillSound" or "uorkeeXPOrbHit",
        SoundId = selectedCombatSoundId(kind),
        Volume = math.clamp(volume, 0, 1),
        PlaybackSpeed = math.clamp(
            pitch + math.random(-5, 5) / 100,
            0.5,
            2
        ),
    })
    ActiveCombatSounds[sound] = true

    local endedConnection
    endedConnection = sound.Ended:Connect(function()
        if endedConnection then endedConnection:Disconnect() end
        destroyCombatSound(sound)
    end)
    local played = pcall(function() sound:Play() end)
    if not played then
        if endedConnection then endedConnection:Disconnect() end
        destroyCombatSound(sound)
        return
    end
    task.delay(kind == "kill" and 10 or 2, function()
        if endedConnection then pcall(function() endedConnection:Disconnect() end) end
        destroyCombatSound(sound)
    end)
end

RuntimeEnvironment.uorkeePreviewCombatSound = function(kind)
    playCombatSound(kind, true)
end

local function damageCreatorIsLocal(humanoid)
    for _, name in ipairs({"creator", "Creator", "attacker", "Attacker", "damager", "Damager"}) do
        local tag = humanoid:FindFirstChild(name)
        if tag and tag:IsA("ObjectValue") then
            local value = tag.Value
            if value == LocalPlayer or value == LocalPlayer.Character then
                return true
            elseif value ~= nil then
                return false
            end
        end
    end
    return nil
end

local function inferredMaximumHealth(player, source, previousHealth)
    if source and source:IsA("Humanoid") then
        return math.max(tonumber(source.MaxHealth) or 0, tonumber(previousHealth) or 0)
    end

    if source and source.Parent then
        for _, name in ipairs({"MaxHealth", "MaxHP", "MaximumHealth", "MaximumHP"}) do
            local maximum = source.Parent:FindFirstChild(name)
            if maximum and maximum:IsA("ValueBase") then
                local value = tonumber(maximum.Value)
                if value and value > 0 then return value end
            end
        end
    end

    local character = player and player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if humanoid and humanoid.MaxHealth > 0 then
        return humanoid.MaxHealth
    end
    return math.max(tonumber(previousHealth) or 0, 1)
end

local function confirmLocalDamage(player, record, source, previousHealth, currentHealth)
    local now = os.clock()
    local numericCurrent = tonumber(currentHealth) or 0
    record.lastLocalHitAt = now

    local duplicate = record.lastHitNoticeHealth ~= nil
        and math.abs(record.lastHitNoticeHealth - numericCurrent) < 0.01
        and now - (record.lastHitNoticeAt or -math.huge) <= 0.18
    if duplicate then return end

    record.lastHitNoticeAt = now
    record.lastHitNoticeHealth = numericCurrent
    -- Death confirmation plays its own sound; do not stack a hit sound on top.
    if numericCurrent > 0 then playCombatSound("hit") end
    showCombatNotification(
        "hit",
        player,
        math.max((tonumber(previousHealth) or numericCurrent) - numericCurrent, 0),
        numericCurrent,
        inferredMaximumHealth(player, source, previousHealth)
    )
end

local function observeHumanoidHealth(player, record, humanoid, health)
    local numericHealth = tonumber(health)
    if not numericHealth then return end
    local previousHealth = record.hitHealth[humanoid]
    record.hitHealth[humanoid] = numericHealth
    if previousHealth == nil or numericHealth >= previousHealth - 0.01 then return end
    if player == LocalPlayer or sameTeam(player) then return end

    local creatorIsLocal = damageCreatorIsLocal(humanoid)
    local recentLocalAttack = recentLocalAttackMatches(player)
    if creatorIsLocal == true or (creatorIsLocal == nil and recentLocalAttack) then
        confirmLocalDamage(player, record, humanoid, previousHealth, numericHealth)
    end
end

local function cleanupHitSound()
    if not HitSoundAlive then return end
    HitSoundAlive = false
    HitSoundAttackHeld = false
    LastAttackTarget = nil
    for sound in pairs(ActiveCombatSounds) do
        destroyCombatSound(sound)
    end
    table.clear(ActiveCombatSounds)
    RuntimeEnvironment.uorkeePreviewCombatSound = nil
end

RuntimeEnvironment.uorkeeHitSoundCleanup = cleanupHitSound

-- Neon death statues. Humanoid death is the primary signal, while custom
-- replicated health/state values and character removal cover games which keep
-- Humanoid.Health above zero and implement elimination themselves.
local oldStatueFolder = workspace:FindFirstChild("uorkeeDeathStatues")
if oldStatueFolder then pcall(function() oldStatueFolder:Destroy() end) end
local DeathStatueFolder = create("Folder", workspace, {Name = "uorkeeDeathStatues"})
local ActiveStatues = {}
local DeathTrackers = {}
local DeathGlobalConnections = {}
local RecentCharacterRemovals = {}
local DeathStatuesAlive = true
local VictoryMusicState = {
    Alive = true,
    Triggered = false,
}

updateVictoryMusicVolume = function(value)
    local volume = math.clamp(tonumber(value) or 0, 0, 1)
    if VictoryMusicState.Sound then
        VictoryMusicState.Sound.Volume = volume
    end
    if VictoryMusicState.PreviewSound then
        VictoryMusicState.PreviewSound.Volume = volume
    end
end

VictoryMusicState.ApplyOffset = function(sound, value)
    if not sound then return end
    local offset = math.max(tonumber(value) or 0, 0)
    local duration = tonumber(sound.TimeLength) or 0
    if duration > 0 then offset = offset % duration end
    pcall(function() sound.TimePosition = offset end)
end

updateVictoryMusicOffset = function(slot, value)
    if VictoryMusicState.Slot == slot then
        VictoryMusicState.ApplyOffset(VictoryMusicState.Sound, value)
    end
    if VictoryMusicState.PreviewSlot == slot then
        VictoryMusicState.ApplyOffset(VictoryMusicState.PreviewSound, value)
    end
end

local function normalizedAudioAssetId(value)
    local digits = tostring(value or ""):match("%d+")
    if not digits or #digits > 20 then return nil end
    return "rbxassetid://" .. digits
end

local function configuredVictoryMusicIds()
    local ids = {}
    local seen = {}
    for slot = 1, 5 do
        local id = normalizedAudioAssetId(Settings["VictoryMusicId" .. tostring(slot)])
        if id and not seen[id] then
            seen[id] = true
            ids[#ids + 1] = {Id = id, Slot = slot}
        end
    end
    return ids
end

VictoryMusicState.StopPreview = function()
    if VictoryMusicState.PreviewLoadedConnection then
        pcall(function() VictoryMusicState.PreviewLoadedConnection:Disconnect() end)
        VictoryMusicState.PreviewLoadedConnection = nil
    end
    if VictoryMusicState.PreviewEndedConnection then
        pcall(function() VictoryMusicState.PreviewEndedConnection:Disconnect() end)
        VictoryMusicState.PreviewEndedConnection = nil
    end
    if VictoryMusicState.PreviewSound then
        pcall(function() VictoryMusicState.PreviewSound:Stop() end)
        pcall(function() VictoryMusicState.PreviewSound:Destroy() end)
        VictoryMusicState.PreviewSound = nil
    end
    VictoryMusicState.PreviewSlot = nil
end

stopVictoryMusic = function(resetTrigger)
    VictoryMusicState.StopPreview()
    if VictoryMusicState.LoadedConnection then
        pcall(function() VictoryMusicState.LoadedConnection:Disconnect() end)
        VictoryMusicState.LoadedConnection = nil
    end
    if VictoryMusicState.Sound then
        pcall(function() VictoryMusicState.Sound:Stop() end)
        pcall(function() VictoryMusicState.Sound:Destroy() end)
        VictoryMusicState.Sound = nil
    end
    VictoryMusicState.Slot = nil
    if resetTrigger ~= false then
        VictoryMusicState.Triggered = false
    end
end

VictoryMusicState.Preview = function(slot)
    slot = math.floor(tonumber(slot) or 0)
    if slot < 1 or slot > 5 then return false end
    if VictoryMusicState.PreviewSound and VictoryMusicState.PreviewSlot == slot then
        VictoryMusicState.StopPreview()
        return false
    end

    stopVictoryMusic(true)
    local id = normalizedAudioAssetId(Settings["VictoryMusicId" .. tostring(slot)])
    if not id then return false end

    local sound = create("Sound", SoundService, {
        Name = "uorkeeVictoryMusicPreview",
        SoundId = id,
        Volume = math.clamp(Settings.VictoryMusicVolume, 0, 1),
        Looped = false,
    })
    VictoryMusicState.PreviewSound = sound
    VictoryMusicState.PreviewSlot = slot
    VictoryMusicState.PreviewLoadedConnection = sound.Loaded:Connect(function()
        if VictoryMusicState.PreviewSound == sound then
            VictoryMusicState.ApplyOffset(sound, Settings["VictoryMusicStartOffset" .. tostring(slot)])
        end
    end)
    VictoryMusicState.PreviewEndedConnection = sound.Ended:Connect(function()
        if VictoryMusicState.PreviewSound == sound then
            VictoryMusicState.StopPreview()
        end
    end)
    local played = pcall(function()
        sound:Play()
        VictoryMusicState.ApplyOffset(sound, Settings["VictoryMusicStartOffset" .. tostring(slot)])
    end)
    if not played then VictoryMusicState.StopPreview() end
    return played
end

RuntimeEnvironment.uorkeePreviewVictoryMusic = VictoryMusicState.Preview

local function playVictoryMusic()
    if not VictoryMusicState.Alive or stopped or VictoryMusicState.Triggered
        or not Settings.VictoryMusicEnabled then return end

    local ids = configuredVictoryMusicIds()
    if #ids == 0 then return end
    local selectedIndex = math.random(1, #ids)
    if #ids > 1 and ids[selectedIndex].Id == VictoryMusicState.LastId then
        selectedIndex = selectedIndex % #ids + 1
    end
    local selected = ids[selectedIndex]

    stopVictoryMusic(false)
    local sound = create("Sound", SoundService, {
        Name = "uorkeeRoundVictoryMusic",
        SoundId = selected.Id,
        Volume = math.clamp(Settings.VictoryMusicVolume, 0, 1),
        Looped = true,
    })
    VictoryMusicState.Sound = sound
    VictoryMusicState.Slot = selected.Slot
    VictoryMusicState.Triggered = true
    VictoryMusicState.LastId = selected.Id
    VictoryMusicState.LoadedConnection = sound.Loaded:Connect(function()
        if VictoryMusicState.Sound == sound then
            VictoryMusicState.ApplyOffset(sound, Settings["VictoryMusicStartOffset" .. tostring(selected.Slot)])
        end
    end)
    local played = pcall(function()
        sound:Play()
        VictoryMusicState.ApplyOffset(sound, Settings["VictoryMusicStartOffset" .. tostring(selected.Slot)])
    end)
    if not played then
        stopVictoryMusic(false)
    end
end

local function allTrackedEnemiesDead()
    local enemyCount = 0
    for player, tracker in pairs(DeathTrackers) do
        if player.Parent == Players and not detectedSameTeam(player) then
            local record = tracker.current
            if record and record.character and (record.character.Parent or record.dead) then
                enemyCount = enemyCount + 1
                if not record.dead then return false end
            end
        end
    end
    return enemyCount > 0
end

-- Keep replay buffers in their own function scope to stay below Luau's register limit.
(function()
    local replay = {frames = {}, alive = true, partCache = {}}
    RuntimeEnvironment.uorkeeKillReplay = replay
    local function destroyScene(scene)
        if scene then scene.folder:Destroy() end
    end
    replay.Stop = function()
        replay.Playing = false
        RunService:UnbindFromRenderStep("uorkeeFinalKillcamBegin")
        RunService:UnbindFromRenderStep("uorkeeFinalKillcam")
        for _, connection in ipairs(replay.cameraConnections or {}) do connection:Disconnect() end
        replay.cameraConnections=nil
        for object, saved in pairs(replay.hidden or {}) do
            if object.Parent then object[saved.key]=saved.value end
        end
        replay.hidden=nil
        if replay.overlay then replay.overlay:Destroy() replay.overlay = nil end
        destroyScene(replay.scene)
        replay.scene = nil
        local saved=replay.camera
        replay.camera=nil
        if saved and saved.view.Parent and workspace.CurrentCamera==saved.view then
            saved.view.CameraType=saved.kind
            if saved.subject and saved.subject.Parent then saved.view.CameraSubject=saved.subject end
            saved.view.CFrame=saved.frame
            saved.view.Focus=saved.focus
            saved.view.FieldOfView=saved.fov
            local third=RuntimeEnvironment.uorkeeThirdPersonState
            if third and third.Alive then
                if third.Active() then
                    third.EnforceProperties()
                    third.PositionCamera(saved.view)
                elseif third.Applied then third.Restore() end
            end
        end
    end
    replay.Reset = function()
        replay.Stop()
        destroyScene(replay.pending)
        replay.pending, replay.played = nil, false
        table.clear(replay.frames)
        for _, entry in pairs(replay.partCache) do
            entry.added:Disconnect()
            entry.removing:Disconnect()
        end
        table.clear(replay.partCache)
    end
    local function visualPart(part)
        local name = part.Name:lower()
        return part:IsA("BasePart") and name ~= "humanoidrootpart"
            and name ~= "fakemass" and not name:find("hitbox",1,true)
    end
    replay.Parts = function(character)
        local entry=replay.partCache[character]
        if not entry then
            entry={dirty=true,used=os.clock()}
            local function changed() entry.dirty=true end
            entry.added=character.DescendantAdded:Connect(changed)
            entry.removing=character.DescendantRemoving:Connect(changed)
            replay.partCache[character]=entry
        end
        entry.used=os.clock()
        if entry.dirty then
            entry.parts={}
            for _, part in ipairs(character:GetDescendants()) do
                if visualPart(part) then entry.parts[#entry.parts+1]=part end
            end
            entry.dirty=false
        end
        return entry.parts
    end
    local elapsed = 0
    DeathGlobalConnections[#DeathGlobalConnections+1] = RunService.Heartbeat:Connect(function(dt)
        elapsed += dt
        if elapsed < 0.05 then return end
        elapsed = 0
        if not replay.alive or not Settings.FinalKillcamEnabled or replay.Playing then return end
        local camera = workspace.CurrentCamera
        if not camera then return end
        local frame = {time = os.clock(), actors = {}, camera = camera.CFrame, fov = camera.FieldOfView}
        for _, player in ipairs(Players:GetPlayers()) do
            local character, root = characterInfo(player)
            if character then
                local third=RuntimeEnvironment.uorkeeThirdPersonState
                if player==LocalPlayer and third and third.Avatar and third.Avatar.Parent then
                    character=third.Avatar
                end
                local actor = {root = root.CFrame, parts = {}, appearance=character}
                for _, part in ipairs(replay.Parts(character)) do
                    if part.Parent then actor.parts[part] = part.CFrame end
                end
                frame.actors[player] = actor
            end
        end
        table.insert(replay.frames, frame)
        while replay.frames[2] and frame.time-replay.frames[2].time > 3.5 do
            table.remove(replay.frames,1)
        end
        for character, entry in pairs(replay.partCache) do
            if frame.time-entry.used>4 then
                entry.added:Disconnect()
                entry.removing:Disconnect()
                replay.partCache[character]=nil
            end
        end
    end)
    replay.Capture = function(victim)
        if not Settings.FinalKillcamEnabled or replay.Playing then return end
        destroyScene(replay.pending)
        replay.pending = nil
        local frames = {}
        for _, frame in ipairs(replay.frames) do
            if frame.actors[LocalPlayer] and frame.actors[victim] then frames[#frames+1] = frame end
        end
        if #frames < 2 then return end
        local deathTime = os.clock()
        local previous = frames[#frames]
        local camera = workspace.CurrentCamera
        local deathFrame = {
            time=deathTime, actors={}, camera=camera and camera.CFrame or previous.camera,
            fov=camera and camera.FieldOfView or previous.fov,
        }
        for _, player in ipairs({LocalPlayer,victim}) do
            local actor = {root=previous.actors[player].root,parts={},appearance=previous.actors[player].appearance}
            local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
            if root then actor.root=root.CFrame end
            for part, frame in pairs(previous.actors[player].parts) do
                actor.parts[part] = part.Parent and part.CFrame or frame
            end
            deathFrame.actors[player] = actor
        end
        frames[#frames+1] = deathFrame
        local scene = {folder = Instance.new("Folder"), actors = {}, frames = frames,
            victim = victim.Name, victimPlayer=victim, deathTime=deathTime}
        scene.folder.Name = "uorkeeFinalKillReplay"
        for _, player in ipairs({LocalPlayer,victim}) do
            local sample=frames[#frames].actors[player]
            local source=sample.appearance or player.Character
            if not source or not source.Parent then
                destroyScene(scene)
                return
            end
            local archived={}
            local function archive(item)
                archived[item]=item.Archivable
                item.Archivable=true
            end
            archive(source)
            for _, item in ipairs(source:GetDescendants()) do archive(item) end
            local ok, model=pcall(source.Clone,source)
            for item, value in pairs(archived) do item.Archivable=value end
            if not ok or not model then destroyScene(scene) return end
            local actor={player=player,parts={},model=model}
            local function match(original,copy)
                if sample.parts[original] then actor.parts[original]=copy end
                local used={}
                local children=copy:GetChildren()
                for _, child in ipairs(original:GetChildren()) do
                    for i, candidate in ipairs(children) do
                        if not used[i] and child.Name==candidate.Name and child.ClassName==candidate.ClassName then
                            used[i]=true
                            match(child,candidate)
                            break
                        end
                    end
                end
            end
            match(source,model)
            for _, item in ipairs(model:GetDescendants()) do
                if item:IsA("BaseScript") or item:IsA("ModuleScript") or item:IsA("Animator")
                    or item:IsA("JointInstance") or item:IsA("Constraint") or item:IsA("Sound")
                    or item:IsA("ParticleEmitter") or item:IsA("Trail") then
                    item:Destroy()
                elseif item:IsA("Humanoid") then
                    item.RequiresNeck=false
                    item.EvaluateStateMachine=false
                    item.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
                elseif item:IsA("BasePart") then
                    item.Anchored=true
                    item.CanCollide=false
                    item.CanTouch=false
                    item.CanQuery=false
                    item.LocalTransparencyModifier=0
                    if item.Parent==model and visualPart(item) then item.Transparency=0 end
                end
            end
            model.Parent=scene.folder
            scene.actors[#scene.actors+1]=actor
        end
        replay.pending = scene
    end
    replay.SetStatue = function(player, statue)
        local scene = replay.pending
        if not scene or scene.victimPlayer ~= player then return end
        local ok, copy = pcall(statue.Clone,statue)
        if ok and copy then
            if scene.statue then scene.statue:Destroy() end
            scene.statue=copy
            copy.Parent=scene.folder
            scene.statueEffects={}
            for _, part in ipairs(copy:GetDescendants()) do
                if part:IsA("BasePart") then part.LocalTransparencyModifier=1 end
                if part:IsA("Beam") or part:IsA("ParticleEmitter") or part:IsA("Fire")
                    or part:IsA("Light") or part:IsA("BillboardGui") or part:IsA("Highlight") then
                    scene.statueEffects[part]=part.Enabled
                    part.Enabled=false
                end
            end
        end
    end
    replay.ChooseAngle = function(scene, world, aspect)
        local frames = scene.frames
        local enemy = scene.actors[2].player
        local samples = {}
        local separation = 0
        for i = 0, 5 do
            local frame = frames[1+math.floor((#frames-1)*i/5)]
            local shooter = frame.actors[LocalPlayer].root.Position
            local target = frame.actors[enemy].root.Position
            separation = math.max(separation,(shooter-target).Magnitude)
            samples[#samples+1] = {shooter=shooter,target=target,focus=(shooter+target)*.5+Vector3.new(0,1.2,0)}
        end
        local final = samples[#samples]
        local forward = (final.target-final.shooter)*Vector3.new(1,0,1)
        if forward.Magnitude < .1 then forward=Vector3.new(0,0,-1) end
        forward=forward.Unit
        local side = forward:Cross(Vector3.yAxis)
        local tangent = math.tan(math.rad(29))
        local radius = math.max(9,(separation*.5+2.5)/(tangent*math.min(aspect,1)) + 2)
        local parameters = RaycastParams.new()
        parameters.FilterType=Enum.RaycastFilterType.Exclude
        parameters.FilterDescendantsInstances=scene.excluded
        local overlap = OverlapParams.new()
        overlap.FilterType=Enum.RaycastFilterType.Exclude
        overlap.FilterDescendantsInstances=scene.excluded
        overlap.MaxParts=1
        local best, bestScore = nil,-math.huge
        for ring = 1, 2 do
            for _, height in ipairs({3.5,7,11}) do
                for angle = 0, 11 do
                    local radians=angle*math.pi/6
                    local offset=(side*math.cos(radians)+forward*math.sin(radians))
                        *radius*(ring==1 and 1 or 1.35)+Vector3.new(0,height,0)
                    local score=12*math.abs(math.cos(radians))-height*.15-(ring-1)*2
                    for _, sample in ipairs(samples) do
                        local origin=sample.focus+offset
                        if #world:GetPartBoundsInBox(CFrame.new(origin),Vector3.new(1.6,1.6,1.6),overlap)>0 then
                            score-=100
                        end
                        local camera=CFrame.lookAt(origin,sample.focus)
                        for _, point in ipairs({sample.shooter,sample.target}) do
                            local head=point+Vector3.new(0,2.2,0)
                            if world:Raycast(origin,head-origin,parameters) then score-=35 else score+=10 end
                            for _, y in ipairs({-1,2.8}) do
                                local projected=camera:PointToObjectSpace(point+Vector3.new(0,y,0))
                                local depth=-projected.Z
                                if depth <= .1 then
                                    score-=100
                                else
                                    local border=math.max(math.abs(projected.X)/(depth*tangent*aspect),
                                        math.abs(projected.Y)/(depth*tangent))
                                    if border>.85 then score-=(border-.85)*60 end
                                end
                            end
                        end
                    end
                    if score>bestScore then best,bestScore=offset,score end
                end
            end
        end
        return best
    end
    replay.Play = function()
        if replay.Playing or replay.played or not replay.pending or not Settings.FinalKillcamEnabled then return end
        local view=workspace.CurrentCamera
        if not view then return end
        local scene = replay.pending
        replay.pending, replay.scene, replay.Playing, replay.played = nil,scene,true,true
        replay.camera={view=view,kind=view.CameraType,subject=view.CameraSubject,
            frame=view.CFrame,focus=view.Focus,fov=view.FieldOfView}
        local third = RuntimeEnvironment.uorkeeThirdPersonState
        if third and third.CloseWheel then third.CloseWheel(false) end
        local hiddenModels={DeathStatueFolder}
        local excluded={scene.folder,DeathStatueFolder,view}
        local models=workspace:FindFirstChild("ViewModels")
        if models then
            excluded[#excluded+1]=models
            hiddenModels[#hiddenModels+1]=models:FindFirstChild("FirstPerson")
        end
        if third then
            for _, model in pairs({third.Avatar,third.DisplayWeapon}) do
                hiddenModels[#hiddenModels+1]=model
                excluded[#excluded+1]=model
            end
        end
        for _, player in ipairs(Players:GetPlayers()) do
            if player.Character then
                excluded[#excluded+1]=player.Character
                hiddenModels[#hiddenModels+1]=player.Character
            end
        end
        scene.excluded=excluded
        replay.hidden={}
        local function suppressLiveModels()
            for _, model in ipairs(hiddenModels) do
                if model.Parent then
                    for _, item in ipairs(model:GetDescendants()) do
                        local key
                        if item:IsA("BasePart") or item:IsA("Decal") then key="LocalTransparencyModifier"
                        elseif item:IsA("Trail") or item:IsA("ParticleEmitter") or item:IsA("Beam")
                            or item:IsA("BillboardGui") or item:IsA("Highlight") then key="Enabled" end
                        if key then
                            if not replay.hidden[item] then replay.hidden[item]={key=key,value=item[key]} end
                            if key=="Enabled" then item[key]=false else item[key]=1 end
                        end
                    end
                end
            end
        end
        local desiredFrame,desiredFocus,desiredFov=view.CFrame,view.Focus,view.FieldOfView
        local enforcing=false
        local function enforceCamera()
            if enforcing or not replay.Playing or workspace.CurrentCamera~=view then return end
            enforcing=true
            if view.CameraType~=Enum.CameraType.Scriptable then view.CameraType=Enum.CameraType.Scriptable end
            if view.CFrame~=desiredFrame then view.CFrame=desiredFrame end
            if view.Focus~=desiredFocus then view.Focus=desiredFocus end
            if math.abs(view.FieldOfView-desiredFov)>.001 then view.FieldOfView=desiredFov end
            enforcing=false
        end
        replay.cameraConnections={}
        for _, property in ipairs({"CameraType","CFrame","FieldOfView","Focus"}) do
            replay.cameraConnections[#replay.cameraConnections+1]=view:GetPropertyChangedSignal(property):Connect(enforceCamera)
        end
        local overlay = create("Frame",ScreenGui,{
            Size=UDim2.fromScale(1,1), BackgroundTransparency=1,
            BorderSizePixel=0, ZIndex=300,
        })
        replay.overlay = overlay
        scene.folder.Parent = workspace
        local size = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280,720)
        local aspect = math.max(.4,size.X/math.max(1,size.Y))
        local ok, offset = pcall(replay.ChooseAngle,scene,workspace,aspect)
        if not ok then offset=nil end
        for _, y in ipairs({0,0.9}) do
            create("Frame",overlay,{Position=UDim2.fromScale(0,y),Size=UDim2.fromScale(1,.1),
                BackgroundColor3=Color3.new(0,0,0),BorderSizePixel=0,ZIndex=2})
        end
        create("TextLabel",overlay,{Position=UDim2.fromScale(.05,.025),Size=UDim2.fromScale(.9,.05),
            BackgroundTransparency=1,Text="FINAL KILL  /  "..LocalPlayer.Name.."  →  "..scene.victim,
            Font=Enum.Font.GothamBold,TextSize=18,TextColor3=themeColor(),ZIndex=3})
        local started = os.clock()
        local cursor = 1
        local statueShown = false
        local smoothFocus
        local function render(dt)
            local elapsed = os.clock()-started
            if elapsed >= 4.5 or stopped or workspace.CurrentCamera~=view then replay.Stop() return end
            suppressLiveModels()
            local progress = math.min(elapsed/3.5,1)
            local frames = scene.frames
            local time = math.clamp(scene.deathTime-3.5+elapsed,frames[1].time,scene.deathTime)
            while cursor < #frames-1 and frames[cursor+1].time < time do cursor += 1 end
            local a,b = frames[cursor],frames[cursor+1]
            local alpha = math.clamp((time-a.time)/math.max(.001,b.time-a.time),0,1)
            for _, actor in ipairs(scene.actors) do
                for source, copy in pairs(actor.parts) do
                    local first,second = a.actors[actor.player].parts[source], b.actors[actor.player].parts[source]
                    if first and second then copy.CFrame = first:Lerp(second,alpha) end
                end
            end
            if offset then
                local shooter=a.actors[LocalPlayer].root:Lerp(b.actors[LocalPlayer].root,alpha).Position
                local victim=a.actors[scene.actors[2].player].root:Lerp(b.actors[scene.actors[2].player].root,alpha).Position
                local focus=(shooter+victim)*.5+Vector3.new(0,1.2,0)
                smoothFocus=smoothFocus and smoothFocus:Lerp(focus,1-math.exp(-10*(dt or 1/60))) or focus
                desiredFrame=CFrame.lookAt(smoothFocus+offset,smoothFocus)
                desiredFocus=CFrame.new(smoothFocus)
                desiredFov=62-4*progress
            else
                desiredFrame = a.camera:Lerp(b.camera,alpha)
                desiredFocus=desiredFrame*CFrame.new(0,0,-12)
                desiredFov = math.clamp(a.fov+(b.fov-a.fov)*alpha-4*progress,20,110)
            end
            enforceCamera()
            if elapsed >= 3.5 and not statueShown then
                statueShown=true
                if scene.statue then
                    for effect, enabled in pairs(scene.statueEffects or {}) do effect.Enabled=enabled end
                    for _, part in ipairs(scene.statue:GetDescendants()) do
                        if part:IsA("BasePart") then part.LocalTransparencyModifier=0 end
                    end
                    for _, part in pairs(scene.actors[2].parts) do part.LocalTransparencyModifier=1 end
                else
                    for _, part in pairs(scene.actors[2].parts) do
                        part.Material=Enum.Material.Neon
                        part.Color=themeColor()
                    end
                end
            end
        end
        local function safeRender(dt)
            local ok, message=pcall(render,dt)
            if not ok then
                replay.Stop()
                warn("uorkee killcam render failed",message)
            end
        end
        safeRender()
        if not replay.Playing then return end
        RunService:BindToRenderStep("uorkeeFinalKillcamBegin",Enum.RenderPriority.Camera.Value-2,enforceCamera)
        RunService:BindToRenderStep("uorkeeFinalKillcam",Enum.RenderPriority.Last.Value+30,safeRender)
    end
end)()

local function evaluateVictoryMusic()
    if allTrackedEnemiesDead() then
        RuntimeEnvironment.uorkeeKillReplay.Play()
        if not VictoryMusicState.Triggered and Settings.VictoryMusicEnabled then playVictoryMusic() end
    end
end

requestVictoryMusicEvaluation = evaluateVictoryMusic

local function cleanupVictoryMusic()
    if not VictoryMusicState.Alive then return end
    VictoryMusicState.Alive = false
    stopVictoryMusic(false)
    if RuntimeEnvironment.uorkeePreviewVictoryMusic == VictoryMusicState.Preview then
        RuntimeEnvironment.uorkeePreviewVictoryMusic = nil
    end
end

RuntimeEnvironment.uorkeeVictoryMusicCleanup = cleanupVictoryMusic

local function disconnectAll(connections)
    for _, connection in ipairs(connections or {}) do
        pcall(function() connection:Disconnect() end)
    end
    table.clear(connections or {})
end

local function prepareNeonStatue(character)
    if not character then return nil end

    local archivable = {}
    local function makeArchivable(instance)
        local ok, value = pcall(function() return instance.Archivable end)
        if ok then
            archivable[instance] = value
            pcall(function() instance.Archivable = true end)
        end
    end
    makeArchivable(character)
    for _, instance in ipairs(character:GetDescendants()) do
        makeArchivable(instance)
    end
    local cloned, statue = pcall(function() return character:Clone() end)
    for instance, value in pairs(archivable) do
        pcall(function() instance.Archivable = value end)
    end
    if not cloned or not statue then return nil end

    statue.Name = "uorkeeDeathStatue"
    local color = themeColor()
    local partCount = 0
    for _, instance in ipairs(statue:GetDescendants()) do
        if instance:IsA("BasePart") then
            partCount = partCount + 1
            local lowerName = string.lower(instance.Name)
            local helperPart = lowerName == "humanoidrootpart"
                or string.find(lowerName, "hitbox", 1, true) ~= nil
                or lowerName == "fakemass"
            local wasVisible = instance.Transparency < 0.95 and not helperPart
            instance.Anchored = true
            instance.CanCollide = false
            instance.CanTouch = false
            instance.CanQuery = false
            instance.CastShadow = false
            instance.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
            instance.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
            instance.Material = Enum.Material.Neon
            instance.Color = color
            instance.Transparency = wasVisible and 0.08 or 1
            pcall(function() instance.LocalTransparencyModifier = 0 end)
            if instance:IsA("MeshPart") then
                pcall(function() instance.TextureID = "" end)
            end
        elseif instance:IsA("SpecialMesh") then
            pcall(function() instance.TextureId = "" end)
        elseif instance:IsA("Script") or instance:IsA("LocalScript")
            or instance:IsA("ModuleScript") or instance:IsA("Humanoid")
            or instance:IsA("Animator") or instance:IsA("AnimationController")
            or instance:IsA("Decal") or instance:IsA("Texture")
            or instance:IsA("SurfaceAppearance") or instance:IsA("ParticleEmitter")
            or instance:IsA("Trail") or instance:IsA("Beam")
            or instance:IsA("Smoke") or instance:IsA("Fire")
            or instance:IsA("Sparkles") or instance:IsA("Sound")
            or instance:IsA("Highlight") or instance:IsA("BillboardGui")
            or instance:IsA("ForceField") or instance:IsA("ProximityPrompt")
            or instance:IsA("ClickDetector") then
            pcall(function() instance:Destroy() end)
        end
    end

    if partCount == 0 then
        statue:Destroy()
        return nil
    end
    return statue
end

local function statueTextFor(player)
    local displayName = player.DisplayName
    if type(displayName) ~= "string" or displayName == "" then displayName = player.Name end
    local text = tostring(Settings.DeathStatueText or "")
    text = text:gsub("{player}", function() return displayName end)
    if text == "" then text = displayName end
    return text
end

do
    local recent = setmetatable({}, {__mode = "k"})
    local function restore(body)
        for object, saved in pairs(body.items) do
            if object.Parent then object[saved.key] = saved.value end
        end
        table.clear(body.items)
    end
    local function hide(body, object)
        local key
        if object:IsA("BasePart") or object:IsA("Decal") then
            key = "LocalTransparencyModifier"
        elseif object:IsA("Highlight") or object:IsA("BillboardGui") then
            key = "Enabled"
        else
            return
        end
        if not body.items[object] then
            body.items[object] = {key = key, value = object[key]}
        end
        object[key] = key == "LocalTransparencyModifier" and 1 or false
    end
    local function match(data, model)
        if not model.Parent or model:IsDescendantOf(DeathStatueFolder)
            or model:FindFirstAncestor("uorkeeFinalKillReplay")
            or Players:GetPlayerFromCharacter(model) or model.Name == "uorkeeLocalAvatar" then return false end
        local torso = model:FindFirstChild("UpperTorso") or model:FindFirstChild("Torso")
        if not torso or not torso:IsA("BasePart") or not model:FindFirstChild("Head")
            or (torso.Position - data.origin).Magnitude > 7 then return false end
        local owner = model:GetAttribute("UserId") or model:GetAttribute("OwnerUserId")
        if owner and tostring(owner) ~= tostring(data.player.UserId) then return false end
        local name = model.Name:lower()
        local marked = name:find("ragdoll",1,true) or name:find("corpse",1,true)
            or model.Parent.Name:lower():find("ragdoll",1,true)
        local hum = model:FindFirstChildOfClass("Humanoid")
        local named = name == data.player.Name:lower()
        if not marked and not (hum and hum.Health <= 0) then return false end
        return named or owner ~= nil or name:find(data.player.Name:lower(),1,true) ~= nil
            or (marked and (torso.Position - data.origin).Magnitude <= 3 and not (hum and hum.Health > 0))
    end
    local function conceal(data, model)
        if data.bodies[model] then return end
        local body = {items = {}}
        data.bodies[model] = body
        for _, object in ipairs(model:GetDescendants()) do hide(body, object) end
    end
    DeathGlobalConnections[#DeathGlobalConnections+1] = workspace.DescendantAdded:Connect(function(object)
        if object:IsA("Model") and not object:IsDescendantOf(DeathStatueFolder) then
            recent[object] = os.clock()
        elseif object:IsA("BasePart") and (object.Name == "UpperTorso" or object.Name == "Torso") then
            if object.Parent then recent[object.Parent] = os.clock() end
        end
    end)
    local elapsed = 0
    DeathGlobalConnections[#DeathGlobalConnections+1] = RunService.Heartbeat:Connect(function(dt)
        elapsed += dt
        if elapsed < 0.1 then return end
        elapsed = 0
        local now = os.clock()
        for model, time in pairs(recent) do
            if now-time > 2 or not model.Parent then recent[model] = nil end
        end
        for statue, data in pairs(ActiveStatues) do
            if not statue.Parent then
                data.releaseBodies()
                continue
            end
            if now-data.createdAt < 2 then
                for model in pairs(recent) do
                    if match(data, model) then conceal(data, model) end
                end
            end
            for model, body in pairs(data.bodies) do
                local tracker = DeathTrackers[data.player]
                local aliveAgain = tracker and tracker.current
                    and tracker.current.character == model and not tracker.current.dead
                if not model.Parent or (Players:GetPlayerFromCharacter(model) and
                    (model ~= data.character or aliveAgain)) then
                    restore(body)
                    data.bodies[model] = nil
                else
                    for object, saved in pairs(body.items) do
                        if not object:IsDescendantOf(model) then
                            if object.Parent then object[saved.key] = saved.value end
                            body.items[object] = nil
                        end
                    end
                    for _, object in ipairs(model:GetDescendants()) do hide(body, object) end
                end
            end
        end
    end)
    RuntimeEnvironment.uorkeeConcealBody = function(data, character)
        data.character, data.createdAt, data.bodies = character, os.clock(), {}
        data.releaseBodies = function()
            for _, body in pairs(data.bodies) do restore(body) end
            table.clear(data.bodies)
        end
        if character and character.Parent then conceal(data, character) end
        for model in pairs(recent) do
            if match(data, model) then conceal(data, model) end
        end
    end
end

local function showNeonStatue(player, statue, reason, character)
    if not statue or stopped or not DeathStatuesAlive then
        if statue then pcall(function() statue:Destroy() end) end
        return
    end

    statue.Name = "uorkeeDeathStatue_" .. tostring(player.UserId)
    statue.Parent = DeathStatueFolder
    local statueColor = themeColor()
    local outlineColor = statueColor:Lerp(Color3.new(0, 0, 0), 0.34)
    local outline = create("Highlight", statue, {
        Name = "uorkeeDeathOutline",
        Adornee = statue,
        DepthMode = Enum.HighlightDepthMode.Occluded,
        FillColor = statueColor,
        FillTransparency = 1,
        OutlineColor = outlineColor,
        OutlineTransparency = 0.08,
    })
    local adornee = statue:FindFirstChild("Head", true)
        or statue:FindFirstChildWhichIsA("BasePart", true)
    if not adornee then
        statue:Destroy()
        return
    end

    local billboard = create("BillboardGui", adornee, {
        Name = "uorkeeDeathText",
        Adornee = adornee,
        AlwaysOnTop = true,
        LightInfluence = 0,
        MaxDistance = 10000,
        Size = UDim2.new(0, 214, 0, 38),
        StudsOffset = Vector3.new(0, 2.65, 0),
    })
    local label = create("TextLabel", billboard, {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Color3.fromRGB(8, 11, 18),
        BackgroundTransparency = 0.22,
        BorderSizePixel = 0,
        Text = statueTextFor(player),
        TextColor3 = statueColor:Lerp(Color3.new(1,1,1), 0.85),
        TextSize = 14,
        TextScaled = false,
        TextWrapped = true,
        TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
        TextStrokeTransparency = 0.08,
        Font = Enum.Font.GothamBlack,
    })
    addCorner(label, 12)
    local stroke = addStroke(label, statueColor, 1, 0.36)
    create("UIGradient", label, {
        Rotation = 90,
        Transparency = NumberSequence.new(0, 0.12),
    })
    local accent = create("Frame", label, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 1),
        Size = UDim2.fromOffset(0, 2),
        BackgroundColor3 = statueColor,
        BorderSizePixel = 0,
    })
    TweenService:Create(accent, TweenInfo.new(0.42, Enum.EasingStyle.Quart),
        {Size = UDim2.fromOffset(72, 2)}):Play()
    local center, bounds = statue:GetBoundingBox()
    local shades = {}

    local parts = {}
    local wisps = {}
    local function tintFlames(color)
        local dark = color:Lerp(Color3.new(0,0,0), 0.55)
        local edge = ColorSequence.new(dark, color)
        local core = ColorSequence.new({
            ColorSequenceKeypoint.new(0, color),
            ColorSequenceKeypoint.new(0.38, color:Lerp(Color3.new(1,1,1), 0.64)),
            ColorSequenceKeypoint.new(1, color),
        })
        for _, w in ipairs(wisps) do
            w.halo.Color = edge
            w.core.Color = core
        end
    end
    local function ribbon(a, b, halo)
        return create("Beam", a.Parent, {
            Name = halo and "AuroraVeil" or "AuroraFilament",
            Attachment0 = a, Attachment1 = b,
            FaceCamera = true, Segments = 12,
            LightInfluence = 0, LightEmission = halo and 0.48 or 0.95,
            Width0 = halo and 0.55 or 0.17, Width1 = 0,
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(0.23, halo and 0.62 or 0.16),
                NumberSequenceKeypoint.new(0.66, halo and 0.78 or 0.4),
                NumberSequenceKeypoint.new(1, 1),
            }),
        })
    end
    local fireColor = statueColor:Lerp(Color3.new(0, 0, 0), 0.2)
    local fireSecondaryColor = statueColor:Lerp(Color3.new(0, 0, 0), 0.42)
    for _, descendant in ipairs(statue:GetDescendants()) do
        if descendant:IsA("BasePart") and descendant.Transparency < 0.95 then
            parts[#parts + 1] = descendant
            local height = math.clamp(0.5 + (descendant.Position.Y - center.Position.Y)
                / math.max(bounds.Y, 0.1), 0, 1)
            local shade = 0.62 * (1 - height)
            shades[descendant] = shade
            descendant.Color = statueColor:Lerp(Color3.new(0,0,0), shade)
            local name = descendant.Name:lower()
            local torso = name == "torso" or name == "uppertorso"
            local head = name == "head"
            local limb = name:match("upperarm$") or name:match("upperleg$")
                or name:match(" arm$") or name:match(" leg$")
            if torso or head or limb then
                local count = torso and 5 or 2
                local size = descendant.Size
                for index = 1, count do
                    local angle = math.pi * 2 * (index - 1) / count + (limb and 0.72 or 0)
                    local offset = Vector3.new(math.cos(angle)*size.X*0.49,
                        -size.Y*0.22, math.sin(angle)*size.Z*0.49)
                    local base = descendant.CFrame:PointToWorldSpace(offset)
                    local phase = #wisps * 2.4 + math.random()
                    local length = (head and 1.6 or torso and 2.45 or 1.85) * (0.85 + math.random()*0.32)
                    local frame = descendant.CFrame:ToObjectSpace(CFrame.new(base))
                    local a = create("Attachment", descendant, {
                        CFrame = frame * CFrame.Angles(0, angle, 0.9),
                    })
                    local b = create("Attachment", descendant, {CFrame = frame * CFrame.new(0,length,0)})
                    wisps[#wisps+1] = {
                        tip = b, frame = frame, phase = phase, length = length,
                        halo = ribbon(a,b,true), core = ribbon(a,b,false),
                    }
                end
            end
        end
    end

    tintFlames(statueColor)
    local glowParent = statue:FindFirstChild("UpperTorso", true)
        or statue:FindFirstChild("Torso", true)
        or statue:FindFirstChild("LowerTorso", true)
        or adornee
    local glowLight
    local emberEmitter
    if glowParent and glowParent:IsA("BasePart") then
        pcall(function()
            glowLight = create("PointLight", glowParent, {
                Name = "uorkeeNeonFireGlow",
                Color = fireColor,
                Brightness = 3,
                Range = 8,
                Shadows = false,
            })
            TweenService:Create(glowLight, TweenInfo.new(0.65), {Brightness = 0.85}):Play()
        end)
        pcall(function()
            emberEmitter = create("ParticleEmitter", glowParent, {
                Name = "uorkeeNeonEmbers",
                Texture = "rbxasset://textures/particles/sparkles_main.dds",
                Enabled = true,
                Rate = 12,
                Color = ColorSequence.new(fireColor, fireSecondaryColor),
                LightEmission = 1,
                LightInfluence = 0,
                Lifetime = NumberRange.new(0.55, 1.35),
                Speed = NumberRange.new(1.1, 2.8),
                Drag = 0.65,
                Acceleration = Vector3.new(0, 3.2, 0),
                EmissionDirection = Enum.NormalId.Top,
                SpreadAngle = Vector2.new(32, 32),
                Rotation = NumberRange.new(0, 360),
                RotSpeed = NumberRange.new(-75, 75),
                Size = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 0.08),
                    NumberSequenceKeypoint.new(0.3, 0.2),
                    NumberSequenceKeypoint.new(1, 0),
                }),
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 0.12),
                    NumberSequenceKeypoint.new(0.72, 0.3),
                    NumberSequenceKeypoint.new(1, 1),
                }),
            })
        end)
    end
    if emberEmitter then emberEmitter:Emit(24) end
    ActiveStatues[statue] = {
        shades = shades,
        accent = accent,
        player = player,
        parts = parts,
        wisps = wisps,
        tintFlames = tintFlames,
        origin = glowParent.Position,
        glowLight = glowLight,
        emberEmitter = emberEmitter,
        label = label,
        stroke = stroke,
        outline = outline,
        reason = reason,
    }
    RuntimeEnvironment.uorkeeConcealBody(ActiveStatues[statue], character)
    RuntimeEnvironment.uorkeeKillReplay.SetStatue(player,statue)

end

local function clearActiveDeathStatues()
    for statue, data in pairs(ActiveStatues) do
        data.releaseBodies()
        pcall(function() statue:Destroy() end)
    end
    table.clear(ActiveStatues)
end

registerRefresh(function(color)
    color = color or themeColor()
    local fireColor = color:Lerp(Color3.new(0, 0, 0), 0.2)
    local fireSecondaryColor = color:Lerp(Color3.new(0, 0, 0), 0.42)
    for statue, data in pairs(ActiveStatues) do
        if not statue.Parent then
            data.releaseBodies()
            ActiveStatues[statue] = nil
        else
            for _, part in ipairs(data.parts) do
                if part.Parent then part.Color = color:Lerp(Color3.new(0,0,0), data.shades[part]) end
            end
            data.tintFlames(color)
            if data.glowLight and data.glowLight.Parent then
                data.glowLight.Color = fireColor
            end
            if data.emberEmitter and data.emberEmitter.Parent then
                data.emberEmitter.Color = ColorSequence.new(fireColor, fireSecondaryColor)
            end
            if data.label and data.label.Parent then
                data.label.TextColor3 = color:Lerp(Color3.new(1,1,1), 0.85)
                data.accent.BackgroundColor3 = color
            end
            if data.stroke and data.stroke.Parent then data.stroke.Color = color end
            if data.outline and data.outline.Parent then
                data.outline.FillColor = color
                data.outline.OutlineColor = color:Lerp(Color3.new(0, 0, 0), 0.34)
            end
        end
    end
end)

do
    local elapsed = 0
    DeathGlobalConnections[#DeathGlobalConnections+1] = RunService.Heartbeat:Connect(function(dt)
        elapsed += dt
        if elapsed < 1/30 or not next(ActiveStatues) then return end
        elapsed = 0
        local camera = workspace.CurrentCamera
        if not camera then return end
        local now = os.clock()
        for statue, data in pairs(ActiveStatues) do
            if not statue.Parent then
                data.releaseBodies()
                ActiveStatues[statue] = nil
                continue
            end
            if (camera.CFrame.Position - data.origin).Magnitude > 135 then continue end
            for _, w in ipairs(data.wisps) do
                local t = now * 4.1 + w.phase
                local sway = math.sin(t)*0.32 + math.sin(now*2)*0.18
                local height = w.length*(1 + 0.17*math.sin(t*1.65) + 0.07*math.cos(t*3))
                w.tip.CFrame = w.frame * CFrame.new(sway, height, math.cos(t)*0.24)
                    * CFrame.Angles(0, t*0.8, 0.75)
                local curl = 0.58 + math.sin(t+1.3)*0.26
                local tail = 0.64 + math.cos(t*1.2)*0.31
                w.core.CurveSize0, w.core.CurveSize1 = curl, tail
                w.halo.CurveSize0, w.halo.CurveSize1 = curl*1.2, tail*1.15
                w.halo.Width0 = 0.54 + 0.14*math.cos(t*1.65)
            end
        end
    end)
end

local function normalizedStateName(name)
    return string.lower(tostring(name or "")):gsub("[%s_%-]", "")
end

local function indicatesCustomDeath(name, value)
    local key = normalizedStateName(name)
    if (key == "health" or key == "hp" or key == "currenthealth"
        or key == "currenthp" or key == "healthpoints") and type(value) == "number" then
        return value <= 0
    end
    if key == "dead" or key == "isdead" or key == "eliminated"
        or key == "iseliminated" or key == "knockedout" then
        return value == true or value == 1
    end
    if key == "alive" or key == "isalive" then
        return value == false or value == 0
    end
    if key == "state" or key == "status" or key == "lifestate" then
        local state = string.lower(tostring(value or ""))
        return state == "dead" or state == "death" or state == "killed"
            or state == "eliminated" or state == "knockedout"
    end
    return false
end

local function isCustomHealthName(name)
    local key = normalizedStateName(name)
    return key == "health" or key == "hp" or key == "currenthealth"
        or key == "currenthp" or key == "healthpoints"
end

local function observeCustomHealth(player, record, source, name, value)
    if not isCustomHealthName(name) or type(value) ~= "number" then return end
    local previousHealth = record.hitHealth[source]
    record.hitHealth[source] = value
    if previousHealth == nil or value >= previousHealth - 0.01 then return end
    if player == LocalPlayer or sameTeam(player) then return end
    if recentLocalAttackMatches(player) then
        confirmLocalDamage(player, record, source, previousHealth, value)
    end
end

local function markDeath(player, character, record, reason, preparedStatue)
    if not DeathStatuesAlive or not record or record.dead then
        if preparedStatue then preparedStatue:Destroy() end
        return
    end
    record.dead = true
    local localKillConfirmed = false
    if player ~= LocalPlayer and not sameTeam(player) then
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local creatorIsLocal = humanoid and damageCreatorIsLocal(humanoid)
        local recentlyHitByLocal = record.lastLocalHitAt
            and os.clock() - record.lastLocalHitAt <= 2.5
        localKillConfirmed = creatorIsLocal == true
            or (creatorIsLocal == nil and recentlyHitByLocal == true)
        if localKillConfirmed then
            RuntimeEnvironment.uorkeeKillReplay.Capture(player)
            playCombatSound("kill")
            showCombatNotification(
                "kill",
                player,
                0,
                0,
                inferredMaximumHealth(player, humanoid, 0)
            )
        end
    end
    if player ~= LocalPlayer and not detectedSameTeam(player) then
        task.defer(evaluateVictoryMusic)
    end
    if not Settings.DeathStatueEnabled or player == LocalPlayer or sameTeam(player)
        or not localKillConfirmed then
        if preparedStatue then preparedStatue:Destroy() end
        return
    end
    local statue = preparedStatue or prepareNeonStatue(character)
    showNeonStatue(player, statue, reason, character)
end

local function hookCustomValue(player, character, record, valueObject)
    if not valueObject:IsA("ValueBase") or record.values[valueObject] then return end
    local key = normalizedStateName(valueObject.Name)
    local relevant = key == "health" or key == "hp" or key == "currenthealth"
        or key == "currenthp" or key == "healthpoints" or key == "dead"
        or key == "isdead" or key == "alive" or key == "isalive"
        or key == "eliminated" or key == "iseliminated" or key == "knockedout"
        or key == "state" or key == "status" or key == "lifestate"
    if not relevant then return end
    record.values[valueObject] = true
    observeCustomHealth(player, record, valueObject, valueObject.Name, valueObject.Value)
    record.connections[#record.connections + 1] = valueObject.Changed:Connect(function(value)
        observeCustomHealth(player, record, valueObject, valueObject.Name, value)
        if indicatesCustomDeath(valueObject.Name, value) then
            markDeath(player, character, record, "custom_value:" .. valueObject.Name)
        end
    end)
end

local function hookDeathAttributes(player, character, record, instance)
    local attributeHealth = {}
    record.hitAttributes[instance] = attributeHealth
    local gotAttributes, attributes = pcall(function() return instance:GetAttributes() end)
    if gotAttributes and type(attributes) == "table" then
        for name, value in pairs(attributes) do
            if isCustomHealthName(name) and type(value) == "number" then
                attributeHealth[normalizedStateName(name)] = value
            end
        end
    end
    record.connections[#record.connections + 1] = instance.AttributeChanged:Connect(function(name)
        local ok, value = pcall(function() return instance:GetAttribute(name) end)
        if ok then
            local key = normalizedStateName(name)
            if isCustomHealthName(name) and type(value) == "number" then
                local previousHealth = attributeHealth[key]
                attributeHealth[key] = value
                if previousHealth ~= nil and value < previousHealth - 0.01
                    and player ~= LocalPlayer and not sameTeam(player)
                    and recentLocalAttackMatches(player) then
                    confirmLocalDamage(player, record, instance, previousHealth, value)
                end
            end
            if indicatesCustomDeath(name, value) then
                markDeath(player, character, record, "attribute:" .. tostring(name))
            end
        end
    end)
end

local function massRemovalNear(time)
    local count = 0
    for index = #RecentCharacterRemovals, 1, -1 do
        local record = RecentCharacterRemovals[index]
        if time - record.time > 0.8 then
            table.remove(RecentCharacterRemovals, index)
        elseif math.abs(time - record.time) <= 0.28 then
            count = count + 1
        end
    end
    local playerCount = #Players:GetPlayers()
    return count >= math.max(2, math.ceil(playerCount * 0.55))
end

local function noteCharacterRemoval(player)
    local removal = {time = os.clock(), player = player}
    RecentCharacterRemovals[#RecentCharacterRemovals + 1] = removal
    task.delay(0.3, function()
        if DeathStatuesAlive and massRemovalNear(removal.time) then
            clearActiveDeathStatues()
        end
    end)
    return removal
end

local function attachCharacterDeathTracker(player, tracker, character)
    RuntimeEnvironment.uorkeeKillReplay.Reset()
    if VictoryMusicState.Triggered and not detectedSameTeam(player) then
        stopVictoryMusic(true)
    end
    if tracker.current then disconnectAll(tracker.current.connections) end
    local record = {
        character = character,
        connections = {},
        values = setmetatable({}, {__mode = "k"}),
        hitHealth = setmetatable({}, {__mode = "k"}),
        hitAttributes = setmetatable({}, {__mode = "k"}),
        dead = false,
        startedAt = os.clock(),
    }
    tracker.current = record

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        record.hitHealth[humanoid] = humanoid.Health
        record.connections[#record.connections + 1] = humanoid.Died:Connect(function()
            markDeath(player, character, record, "humanoid_died")
        end)
        record.connections[#record.connections + 1] = humanoid.HealthChanged:Connect(function(health)
            observeHumanoidHealth(player, record, humanoid, health)
            if health <= 0 then markDeath(player, character, record, "humanoid_health") end
        end)
        hookDeathAttributes(player, character, record, humanoid)
    end
    hookDeathAttributes(player, character, record, character)
    for _, descendant in ipairs(character:GetDescendants()) do
        hookCustomValue(player, character, record, descendant)
    end
    for _, descendant in ipairs(player:GetDescendants()) do
        hookCustomValue(player, character, record, descendant)
    end
    record.connections[#record.connections + 1] = character.DescendantAdded:Connect(function(descendant)
        hookCustomValue(player, character, record, descendant)
        if descendant:IsA("Humanoid") and descendant ~= humanoid then
            record.hitHealth[descendant] = descendant.Health
            record.connections[#record.connections + 1] = descendant.Died:Connect(function()
                markDeath(player, character, record, "late_humanoid_died")
            end)
            record.connections[#record.connections + 1] = descendant.HealthChanged:Connect(function(health)
                observeHumanoidHealth(player, record, descendant, health)
                if health <= 0 then markDeath(player, character, record, "late_humanoid_health") end
            end)
            hookDeathAttributes(player, character, record, descendant)
        end
    end)
end

local function trackPlayerDeath(player)
    if player == LocalPlayer or DeathTrackers[player] then return end
    local tracker = {connections = {}, current = nil}
    DeathTrackers[player] = tracker

    tracker.connections[#tracker.connections + 1] = player.CharacterAdded:Connect(function(character)
        attachCharacterDeathTracker(player, tracker, character)
    end)
    tracker.connections[#tracker.connections + 1] = player.CharacterRemoving:Connect(function(character)
        local record = tracker.current
        if not record or record.character ~= character or record.dead
            or os.clock() - record.startedAt < 0.6 then return end

        local removal = noteCharacterRemoval(player)
        if not Settings.DeathStatueEnabled or sameTeam(player) then return end

        local prepared = prepareNeonStatue(character)
        if not prepared then return end
        task.delay(0.3, function()
            if not DeathStatuesAlive or record.dead then
                prepared:Destroy()
                return
            end
            local characterGone = player.Character ~= character or character.Parent == nil
            local roundReset = massRemovalNear(removal.time)
            if roundReset then clearActiveDeathStatues() end
            if player.Parent == Players and characterGone and not roundReset then
                markDeath(player, character, record, "character_removed", prepared)
            else
                prepared:Destroy()
            end
        end)
    end)
    tracker.connections[#tracker.connections + 1] = player.AttributeChanged:Connect(function(name)
        local record = tracker.current
        if not record then return end
        local ok, value = pcall(function() return player:GetAttribute(name) end)
        if ok and indicatesCustomDeath(name, value) then
            markDeath(player, record.character, record, "player_attribute:" .. tostring(name))
        end
    end)
    tracker.connections[#tracker.connections + 1] = player.DescendantAdded:Connect(function(descendant)
        local record = tracker.current
        if record then hookCustomValue(player, record.character, record, descendant) end
    end)
    if player.Character then attachCharacterDeathTracker(player, tracker, player.Character) end
end

local function untrackPlayerDeath(player)
    local tracker = DeathTrackers[player]
    if not tracker then return end
    disconnectAll(tracker.connections)
    if tracker.current then disconnectAll(tracker.current.connections) end
    DeathTrackers[player] = nil
end

local function cleanupDeathStatues()
    if not DeathStatuesAlive then return end
    DeathStatuesAlive = false
    RuntimeEnvironment.uorkeeKillReplay.alive = false
    RuntimeEnvironment.uorkeeKillReplay.Reset()
    disconnectAll(DeathGlobalConnections)
    RuntimeEnvironment.uorkeeConcealBody = nil
    for player in pairs(DeathTrackers) do untrackPlayerDeath(player) end
    clearActiveDeathStatues()
    if DeathStatueFolder and DeathStatueFolder.Parent then DeathStatueFolder:Destroy() end
end

RuntimeEnvironment.uorkeeDeathStatueCleanup = cleanupDeathStatues
for _, player in ipairs(Players:GetPlayers()) do trackPlayerDeath(player) end
DeathGlobalConnections[#DeathGlobalConnections + 1] = Players.PlayerAdded:Connect(trackPlayerDeath)
DeathGlobalConnections[#DeathGlobalConnections + 1] = Players.PlayerRemoving:Connect(untrackPlayerDeath)
local LocalCharacterWasRemoved = false
DeathGlobalConnections[#DeathGlobalConnections + 1] = LocalPlayer.CharacterRemoving:Connect(function()
    LocalCharacterWasRemoved = true
    noteCharacterRemoval(LocalPlayer)
end)
DeathGlobalConnections[#DeathGlobalConnections + 1] = LocalPlayer.CharacterAdded:Connect(function()
    stopVictoryMusic(true)
    if LocalCharacterWasRemoved then clearActiveDeathStatues() end
    LocalCharacterWasRemoved = false
end)
for _, attributeName in ipairs({"TeamID", "EnvironmentID"}) do
    DeathGlobalConnections[#DeathGlobalConnections + 1] =
        LocalPlayer:GetAttributeChangedSignal(attributeName):Connect(function()
            stopVictoryMusic(true)
            clearActiveDeathStatues()
        end)
end

local function isTeleportWhitelisted(player)
    for key, value in pairs(Settings.TeleportWhitelist) do
        -- Поддерживаются обе формы: {"Name", 123} и {Name = true, [123] = true}.
        local entry = value == true and key or value
        if type(entry) == "number" and player.UserId == entry then
            return true
        end
        if type(entry) == "string" then
            if string.lower(entry) == string.lower(player.Name) then
                return true
            end
            local numericId = tonumber(entry)
            if numericId and player.UserId == numericId then
                return true
            end
        end
    end
    return false
end

local function teleportToNearestPlayer()
    local localCharacter, localRoot = characterInfo(LocalPlayer)
    if not localCharacter or not localRoot then return false end

    local nearestRoot
    local nearestDistance = math.huge
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer
            and not sameTeam(player)
            and not isTeleportWhitelisted(player) then
            local _, root = characterInfo(player)
            if root then
                local distance = (root.Position - localRoot.Position).Magnitude
                if distance < nearestDistance then
                    nearestDistance = distance
                    nearestRoot = root
                end
            end
        end
    end

    if not nearestRoot then return false end
    localCharacter:PivotTo(nearestRoot.CFrame * CFrame.new(0, 0, Settings.TeleportOffset))
    return true
end

local function updatePlayerESP(player, data, color)
    if not Settings.ESPEnabled or sameTeam(player) then
        hidePlayerESP(data)
        return
    end

    local character = characterInfo(player)
    if not character then
        clearPlayerESP(data)
        return
    end

    local head = character:FindFirstChild("Head")
    if not head then
        clearPlayerESP(data)
        return
    end

    if data.Character ~= character or not data.Highlight then
        clearPlayerESP(data)
        data.Character = character

        data.Highlight = create("Highlight", ScreenGui, {
            Name = "uorkeePlayerHighlight",
            Adornee = character,
            DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
            FillTransparency = 0.5,
            OutlineTransparency = 0,
            Enabled = false,
        })

        data.HeadBillboard = create("BillboardGui", ScreenGui, {
            Name = "uorkeeHeadCircle",
            Adornee = head,
            AlwaysOnTop = true,
            LightInfluence = 0,
            MaxDistance = 10000,
            Size = UDim2.new(2.4, 0, 2.4, 0),
            Enabled = false,
        })
        local headRing = create("Frame", data.HeadBillboard, {
            Name = "Ring",
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
        })
        addCorner(headRing, 999)
        data.HeadRingStroke = addStroke(headRing, color, 2, 0)

        data.NameBillboard = create("BillboardGui", ScreenGui, {
            Name = "uorkeePlayerName",
            Adornee = head,
            AlwaysOnTop = true,
            LightInfluence = 0,
            MaxDistance = 10000,
            Size = UDim2.new(0, 180, 0, 24),
            StudsOffset = Vector3.new(0, 1.85, 0),
            Enabled = false,
        })
        data.NameLabel = create("TextLabel", data.NameBillboard, {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Font = Enum.Font.GothamBold,
            TextSize = 13,
            TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
            TextStrokeTransparency = 0.15,
        })
    end

    local displayName = player.DisplayName
    if type(displayName) ~= "string" or displayName == "" then
        displayName = player.Name
    end
    data.Highlight.FillColor = color
    data.Highlight.OutlineColor = color
    data.HeadRingStroke.Color = color
    data.NameLabel.Text = displayName
    data.NameLabel.TextColor3 = color
    data.Highlight.Enabled = true
    data.HeadBillboard.Enabled = true
    data.NameBillboard.Enabled = Settings.NamesESP
end

for _, player in ipairs(Players:GetPlayers()) do
    createPlayerESP(player)
end
Players.PlayerAdded:Connect(createPlayerESP)
Players.PlayerRemoving:Connect(removePlayerESP)

local function isVisible(character, targetPart)
    if not Settings.WallCheck then
        return true
    end
    local ignore = {LocalPlayer.Character, character}
    local ok, obscuring = pcall(function()
        return Camera:GetPartsObscuringTarget({targetPart.Position}, ignore)
    end)
    return ok and obscuring and #obscuring == 0
end

local function closestTarget()
    local closestPart
    local bestAlignment = -math.huge
    local cameraPosition = Camera.CFrame.Position
    local cameraDirection = Camera.CFrame.LookVector

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and not sameTeam(player) then
            local character = characterInfo(player)
            local head = character and (
                character:FindFirstChild("HitboxHead")
                or character:FindFirstChild("PhysicalHitboxHead")
                or character:FindFirstChild("Head")
            )
            if head and isVisible(character, head) then
                -- World-space scoring deliberately has no on-screen gate.
                -- A target behind the camera is therefore still a valid target.
                local offset = head.Position - cameraPosition
                local distance = offset.Magnitude
                if distance > 0 then
                    local alignment = cameraDirection:Dot(offset / distance)
                    if alignment > bestAlignment then
                        bestAlignment = alignment
                        closestPart = head
                    end
                end
            end
        end
    end
    return closestPart
end

local function aimbotBindActive()
    if Settings.AimbotBindMode == "Hold" then
        return AimbotBindHeld
    end
    return Settings.AimbotEnabled
end

local function triggerbotBindActive()
    if Settings.TriggerbotBindMode == "Hold" then
        return TriggerbotBindHeld
    end
    return Settings.TriggerbotEnabled
end

local updateFeatureHUD
local FeatureHUDDragMoveConnection
local FeatureHUDDragEndConnection
do
    -- Keep the status panel visible even when the settings menu is closed.
    local state = {}
    state.Hud = create("Frame", ScreenGui, {
        Name = "FeatureHUD",
        Position = UDim2.fromOffset(Settings.FeatureHUDX, Settings.FeatureHUDY),
        Size = UDim2.new(0, 190, 0, 90),
        BackgroundColor3 = Color3.fromRGB(18, 21, 31),
        BackgroundTransparency = glassTransparency(),
        BorderSizePixel = 0,
        ZIndex = 8,
    })
    addCorner(state.Hud, 14)
    state.Stroke = addStroke(state.Hud, themeColor(), 1, 0.4)
    state.Gradient = addLiquidGradient(state.Hud, 25)
    state.Title = create("TextLabel", state.Hud, {
        Name = "Title",
        Position = UDim2.new(0, 14, 0, 8),
        Size = UDim2.new(1, -28, 0, 20),
        BackgroundTransparency = 1,
        Text = "uorkee hub",
        TextSize = 11,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 9,
    })
    state.AimLabel = create("TextLabel", state.Hud, {
        Name = "AimbotStatus",
        Position = UDim2.new(0, 14, 0, 30),
        Size = UDim2.new(1, -28, 0, 24),
        BackgroundTransparency = 1,
        Text = "",
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 9,
    })
    state.TriggerLabel = create("TextLabel", state.Hud, {
        Name = "TriggerbotStatus",
        Position = UDim2.new(0, 14, 0, 54),
        Size = UDim2.new(1, -28, 0, 24),
        BackgroundTransparency = 1,
        Text = "",
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 9,
    })
    state.DragHandle = create("TextButton", state.Hud, {
        Name = "DragHandle",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        Active = true,
        Visible = false,
        ZIndex = 10,
    })
    state.OnColor = Color3.fromRGB(127, 235, 170)
    state.OffColor = Color3.fromRGB(232, 154, 154)

    local function setHUDPosition(x, y)
        local currentCamera = workspace.CurrentCamera or Camera
        local viewport = currentCamera and currentCamera.ViewportSize or Vector2.new(1920, 1080)
        if viewport.X <= 0 or viewport.Y <= 0 then
            viewport = Vector2.new(1920, 1080)
        end
        local hudSize = state.Hud.AbsoluteSize
        local width = hudSize.X > 0 and hudSize.X or 190
        local height = hudSize.Y > 0 and hudSize.Y or 90
        x = math.floor(math.clamp(tonumber(x) or 82, 0, math.max(0, viewport.X - width)) + 0.5)
        y = math.floor(math.clamp(tonumber(y) or 18, 0, math.max(0, viewport.Y - height)) + 0.5)
        state.Hud.Position = UDim2.fromOffset(x, y)
        Settings.FeatureHUDX = x
        Settings.FeatureHUDY = y
    end

    local function finishHUDDrag()
        if not state.Dragging then return end
        state.Dragging = false
        state.TouchInput = nil
        if Settings.FeatureHUDX ~= state.StartX or Settings.FeatureHUDY ~= state.StartY then
            queueAutoSave()
        end
    end

    state.DragHandle.InputBegan:Connect(function(input)
        if not MenuUI.Open or waitingForBindingSetting then return end
        if input.UserInputType ~= Enum.UserInputType.MouseButton1
            and input.UserInputType ~= Enum.UserInputType.Touch then return end
        state.Dragging = true
        state.StartPointer = input.Position
        state.StartX = Settings.FeatureHUDX
        state.StartY = Settings.FeatureHUDY
        state.TouchInput = input.UserInputType == Enum.UserInputType.Touch and input or nil
    end)

    FeatureHUDDragMoveConnection = UserInputService.InputChanged:Connect(function(input)
        if not state.Dragging or not MenuUI.Open then return end
        if state.TouchInput then
            if input ~= state.TouchInput then return end
        elseif input.UserInputType ~= Enum.UserInputType.MouseMovement then
            return
        end
        local delta = input.Position - state.StartPointer
        setHUDPosition(state.StartX + delta.X, state.StartY + delta.Y)
    end)

    FeatureHUDDragEndConnection = UserInputService.InputEnded:Connect(function(input)
        if not state.Dragging then return end
        if (state.TouchInput and input == state.TouchInput)
            or (not state.TouchInput and input.UserInputType == Enum.UserInputType.MouseButton1) then
            finishHUDDrag()
        end
    end)
    RuntimeEnvironment.uorkeeInputConnections = {
        FeatureHUDDragMoveConnection, FeatureHUDDragEndConnection,
    }

    setFeatureHUDInteractive = function(open)
        state.DragHandle.Visible = open
        state.Hud.ZIndex = open and 30 or 8
        state.Title.ZIndex = open and 31 or 9
        state.AimLabel.ZIndex = open and 31 or 9
        state.TriggerLabel.ZIndex = open and 31 or 9
        state.DragHandle.ZIndex = open and 32 or 10
        state.Title.Text = open and "uorkee hub  [drag]" or "uorkee hub"
        if not open then finishHUDDrag() end
    end

    ConfigControls.FeatureHUDX = function()
        setHUDPosition(Settings.FeatureHUDX, Settings.FeatureHUDY)
    end
    ConfigControls.FeatureHUDY = ConfigControls.FeatureHUDX
    setHUDPosition(Settings.FeatureHUDX, Settings.FeatureHUDY)

    updateFeatureHUD = function()
        local currentCamera = workspace.CurrentCamera or Camera
        local viewport = currentCamera and currentCamera.ViewportSize
        if viewport and viewport.X > 0 and viewport.Y > 0
            and (viewport.X ~= state.ViewportX or viewport.Y ~= state.ViewportY) then
            state.ViewportX, state.ViewportY = viewport.X, viewport.Y
            local oldX, oldY = Settings.FeatureHUDX, Settings.FeatureHUDY
            setHUDPosition(oldX, oldY)
            if not state.Dragging
                and (Settings.FeatureHUDX ~= oldX or Settings.FeatureHUDY ~= oldY) then
                queueAutoSave()
            end
        end
        -- Use the same activation checks as the features, including held binds.
        local aimActive = aimbotBindActive()
        local triggerActive = triggerbotBindActive()
        if aimActive ~= state.PreviousAim then
            state.AimLabel.Text = "Aimbot: " .. (aimActive and "ON" or "OFF")
            state.AimLabel.TextColor3 = aimActive and state.OnColor or state.OffColor
            state.PreviousAim = aimActive
        end
        if triggerActive ~= state.PreviousTrigger then
            state.TriggerLabel.Text = "Triggerbot: " .. (triggerActive and "ON" or "OFF")
            state.TriggerLabel.TextColor3 = triggerActive and state.OnColor or state.OffColor
            state.PreviousTrigger = triggerActive
        end
    end
    registerRefresh(function(color)
        color = color or themeColor()
        state.Title.TextColor3 = color
        state.Stroke.Color = color
        state.Gradient.Color = liquidColors(color, 0.76)
        state.Hud.BackgroundTransparency = glassTransparency()
        updateFeatureHUD()
    end)
end

local function hoveredPlayer(target)
    target = target or Mouse.Target
    local current = target

    while current and current ~= workspace do
        if current:IsA("Model") then
            local player = Players:GetPlayerFromCharacter(current)
            if player then
                return player
            end
        end
        current = current.Parent
    end
end

RuntimeEnvironment.uorkeeBackstabState.Active = function()
    local state = RuntimeEnvironment.uorkeeBackstabState
    if Settings.BackstabTeleportBindMode == "Hold" then
        return state.Held
    end
    return state.Toggled
end

RuntimeEnvironment.uorkeeBackstabState.EligibleRoot = function(player)
    if not player or player == LocalPlayer or player.Parent ~= Players
        or sameTeam(player) or isTeleportWhitelisted(player) then
        return nil
    end
    local _, root = characterInfo(player)
    return root
end

RuntimeEnvironment.uorkeeBackstabState.ChooseTarget = function(localRoot)
    local state = RuntimeEnvironment.uorkeeBackstabState
    local hovered = hoveredPlayer()
    if state.EligibleRoot(hovered) then return hovered end

    local nearest, nearestDistance
    for _, player in ipairs(Players:GetPlayers()) do
        local root = state.EligibleRoot(player)
        if root then
            local distance = (root.Position - localRoot.Position).Magnitude
            if not nearest or distance < nearestDistance then
                nearest, nearestDistance = player, distance
            end
        end
    end
    return nearest
end

RuntimeEnvironment.uorkeeBackstabState.Follow = function()
    local state = RuntimeEnvironment.uorkeeBackstabState
    if not state.Active() then
        state.Target = nil
        return
    end

    local localCharacter, localRoot = characterInfo(LocalPlayer)
    if not localCharacter or not localRoot then return end
    local targetRoot = state.EligibleRoot(state.Target)
    if not targetRoot then
        state.Target = state.ChooseTarget(localRoot)
        targetRoot = state.EligibleRoot(state.Target)
    end
    if not targetRoot then return end

    -- +Z is behind a Roblox character; keep our own rotation so the camera
    -- does not snap whenever the target turns.
    local distance = math.max(2, tonumber(Settings.TeleportOffset) or 3)
    local behind = targetRoot.CFrame * CFrame.new(0, 0, distance)
    localCharacter:PivotTo(CFrame.new(behind.Position) * localRoot.CFrame.Rotation)
end

RuntimeEnvironment.uorkeeIsKnifeHeld = function()
    local character = LocalPlayer.Character
    local equippedTool = character and character:FindFirstChildOfClass("Tool")
    if equippedTool then
        return equippedTool.Name == "Knife"
    end

    -- This game also uses custom item interfaces instead of ordinary Tools.
    local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    local mainGui = playerGui and playerGui:FindFirstChild("MainGui")
    local mainFrame = mainGui and mainGui:FindFirstChild("MainFrame")
    local itemInterfaces = mainFrame and mainFrame:FindFirstChild("ItemInterfaces")
    if not itemInterfaces then return false end

    local localKnifeName = LocalPlayer.Name .. " - Knife"
    for _, itemInterface in ipairs(itemInterfaces:GetChildren()) do
        if itemInterface:IsA("GuiObject") and itemInterface.Visible
            and (itemInterface.Name == localKnifeName or itemInterface.Name == "Knife") then
            return true
        end
    end
    return false
end

local function clickTriggerMouse(targetPlayer, rightButton)
    local environment = _G
    pcall(function()
        if getgenv then
            environment = getgenv()
        end
    end)

    local activeCheck = rawget(environment, "isrbxactive") or rawget(_G, "isrbxactive")
    if type(activeCheck) == "function" and not activeCheck() then
        return false
    end

    local buttonName = rightButton and "mouse2" or "mouse1"
    local click = rawget(environment, buttonName .. "click")
        or rawget(_G, buttonName .. "click")
    if type(click) == "function" then
        noteLocalAttack(targetPlayer or hoveredPlayer())
        click()
        return true
    end

    local press = rawget(environment, buttonName .. "press")
        or rawget(_G, buttonName .. "press")
    local release = rawget(environment, buttonName .. "release")
        or rawget(_G, buttonName .. "release")
    if type(press) == "function" and type(release) == "function" then
        noteLocalAttack(targetPlayer or hoveredPlayer())
        press()
        task.delay(0.015, release)
        return true
    end

    -- Fallback for executors which expose Roblox's virtual input service.
    local point = UserInputService:GetMouseLocation()
    local buttonIndex = rightButton and 1 or 0
    local ok = pcall(function()
        local virtualInput = game:GetService("VirtualInputManager")
        virtualInput:SendMouseButtonEvent(point.X, point.Y, buttonIndex, true, game, 0)
        task.delay(0.015, function()
            virtualInput:SendMouseButtonEvent(point.X, point.Y, buttonIndex, false, game, 0)
        end)
    end)
    if ok then noteLocalAttack(targetPlayer or hoveredPlayer()) end
    return ok
end

RunService:BindToRenderStep("uorkeeESP", Enum.RenderPriority.Camera.Value, function()
    updateFeatureHUD()
    Camera = workspace.CurrentCamera
    if HitSoundAttackHeld then
        local attackTarget = hoveredPlayer()
        if attackTarget and attackTarget ~= LocalPlayer and not sameTeam(attackTarget) then
            noteLocalAttack(attackTarget)
        end
    end
    local color = themeColor()

    for player, data in pairs(PlayerESP) do
        updatePlayerESP(player, data, color)
    end
end)

-- Third person places the camera at Last + 5. Use that frame's final origin.
RunService:BindToRenderStep("uorkeeAimlock", Enum.RenderPriority.Last.Value + 6, function()
    if RuntimeEnvironment.uorkeeKillReplay.Playing then return end
    if not aimbotBindActive() then
        RuntimeEnvironment.uorkeeAimTargetPart = nil
        return
    end
    Camera = workspace.CurrentCamera
    if not Camera then
        RuntimeEnvironment.uorkeeAimTargetPart = nil
        return
    end
    local target = closestTarget()
    RuntimeEnvironment.uorkeeAimTargetPart = target
    if not target then return end
    local frame = Camera.CFrame
    if (target.Position - frame.Position).Magnitude < 0.001 then
        RuntimeEnvironment.uorkeeAimTargetPart = nil
        return
    end
    local goal = CFrame.lookAt(frame.Position, target.Position)
    Camera.CFrame = frame:Lerp(goal, math.clamp(Settings.AimSpeed / 10, 0, 1))
end)

local lastTrigger = -math.huge
RunService:BindToRenderStep("uorkeeTriggerbot", Enum.RenderPriority.Last.Value + 8, function()
    if RuntimeEnvironment.uorkeeKillReplay.Playing then return end
    if not triggerbotBindActive() then return end

    Camera = workspace.CurrentCamera
    if not Camera then return end

    local assisted = aimbotBindActive()
    local aimedHead = assisted and RuntimeEnvironment.uorkeeAimTargetPart or nil
    local raycastParameters = RaycastParams.new()
    raycastParameters.FilterType = Enum.RaycastFilterType.Exclude
    local excluded = {Camera}
    if LocalPlayer.Character then table.insert(excluded, LocalPlayer.Character) end
    local models = workspace:FindFirstChild("ViewModels")
    local firstPerson = models and models:FindFirstChild("FirstPerson")
    if firstPerson then table.insert(excluded, firstPerson) end
    raycastParameters.FilterDescendantsInstances = excluded
    raycastParameters.IgnoreWater = true
    local player
    if assisted then
        if not aimedHead or not aimedHead.Parent then return end
        player = Players:GetPlayerFromCharacter(aimedHead.Parent)
    else
        -- The first object on the crosshair ray must itself be a head.
        local centre = viewportCenter()
        local ray = Camera:ViewportPointToRay(centre.X, centre.Y)
        local hit = workspace:Raycast(ray.Origin, ray.Direction * 10000, raycastParameters)
        local part = hit and hit.Instance
        if not part or (part.Name ~= "Head" and part.Name ~= "HitboxHead"
            and part.Name ~= "PhysicalHitboxHead" and part.Name ~= "HitboxHeadSmall") then return end
        player = hoveredPlayer(part)
    end
    if not player or player == LocalPlayer or sameTeam(player) then return end

    local character, targetRoot = characterInfo(player)
    if not character then return end

    local knifeEquipped = RuntimeEnvironment.uorkeeIsKnifeHeld()
    if knifeEquipped then
        local _, localRoot = characterInfo(LocalPlayer)
        if not localRoot or not targetRoot
            or (targetRoot.Position - localRoot.Position).Magnitude > 5 then
            return
        end
    end

    local now = os.clock()
    if now - lastTrigger < Settings.TriggerDelay then return end
    if not assisted then
        lastTrigger = now
        clickTriggerMouse(player, knifeEquipped)
        return
    end
    local head = aimedHead
    if not head or not head:IsDescendantOf(character) then return end

    -- Check the rendered aim without applying a second camera rotation.
    local origin = Camera.CFrame.Position
    local aimPosition = head.Position

    local projected, onScreen = Camera:WorldToViewportPoint(aimPosition)
    if not onScreen or projected.Z <= 0 then return end
    local centre = viewportCenter()
    local aimError = (Vector2.new(projected.X, projected.Y) - centre).Magnitude
    if aimError > 0.85 then return end

    -- Always perform this obstruction check for trigger shots, independently
    -- of the optional aimbot wall-check setting.
    local hit = workspace:Raycast(origin, aimPosition - origin, raycastParameters)
    if not hit or not hit.Instance or not hit.Instance:IsDescendantOf(character) then return end

    lastTrigger = now
    clickTriggerMouse(player, knifeEquipped)
end)

RunService:BindToRenderStep("uorkeeTeleportBind", Enum.RenderPriority.Camera.Value + 3, function()
    if RuntimeEnvironment.uorkeeBackstabState.Active() then return end
    local active
    if Settings.TeleportBindMode == "Hold" then
        active = TeleportBindHeld
    else
        active = TeleportBindToggled
    end
    if not active then return end

    local now = os.clock()
    if now < nextTeleportBindAt then return end
    nextTeleportBindAt = now + 0.18
    teleportToNearestPlayer()
end)

RunService:BindToRenderStep("uorkeeBackstabTeleport", Enum.RenderPriority.Camera.Value - 1, function()
    if stopped then return end
    RuntimeEnvironment.uorkeeBackstabState.Follow()
end)

local InfiniteJumpConnection = UserInputService.JumpRequest:Connect(function()
    if not Settings.InfiniteJumpEnabled then return end
    local movementState = RuntimeEnvironment.uorkeeMovementState
    if movementState and movementState.FlyActive and movementState.FlyActive() then return end
    local character = LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if humanoid and humanoid.Health > 0 then
        humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)
RuntimeEnvironment.uorkeeInfiniteJumpConnection = InfiniteJumpConnection

do
    local state = {
        Alive = true,
        NoclipHeld = false,
        FlyHeld = false,
        NoclipCharacter = nil,
        OriginalCollisions = setmetatable({}, {__mode = "k"}),
        Connection = nil,
        FlyConnection = nil,
        FlyRoot = nil,
        FlyHumanoid = nil,
        FlyAttachment = nil,
        FlyVelocity = nil,
        FlyOriginalPlatformStand = nil,
    }
    RuntimeEnvironment.uorkeeMovementState = state

    state.NoclipActive = function()
        if Settings.NoclipBindMode == "Hold" then
            return state.NoclipHeld
        end
        return Settings.NoclipEnabled
    end

    state.FlyActive = function()
        if Settings.FlyBindMode == "Hold" then
            return state.FlyHeld
        end
        return Settings.FlyEnabled
    end

    state.RestoreFly = function()
        if state.FlyVelocity then
            pcall(function() state.FlyVelocity:Destroy() end)
            state.FlyVelocity = nil
        end
        if state.FlyAttachment then
            pcall(function() state.FlyAttachment:Destroy() end)
            state.FlyAttachment = nil
        end
        if state.FlyHumanoid and state.FlyHumanoid.Parent then
            pcall(function()
                state.FlyHumanoid.PlatformStand = state.FlyOriginalPlatformStand == true
            end)
        end
        if state.FlyRoot and state.FlyRoot.Parent then
            pcall(function()
                state.FlyRoot.AssemblyLinearVelocity = Vector3.zero
            end)
        end
        state.FlyRoot = nil
        state.FlyHumanoid = nil
        state.FlyOriginalPlatformStand = nil
    end

    state.EnsureFly = function(root, humanoid)
        if state.FlyRoot == root and state.FlyHumanoid == humanoid
            and state.FlyVelocity and state.FlyVelocity.Parent then
            return
        end
        state.RestoreFly()
        state.FlyRoot = root
        state.FlyHumanoid = humanoid
        state.FlyOriginalPlatformStand = humanoid.PlatformStand
        state.FlyAttachment = create("Attachment", root, {Name = "uorkeeFlyAttachment"})
        state.FlyVelocity = create("LinearVelocity", root, {
            Name = "uorkeeFlyVelocity",
            Attachment0 = state.FlyAttachment,
            RelativeTo = Enum.ActuatorRelativeTo.World,
            VelocityConstraintMode = Enum.VelocityConstraintMode.Vector,
            ForceLimitsEnabled = false,
            VectorVelocity = Vector3.zero,
        })
    end

    state.RestoreNoclip = function()
        for part, originalCanCollide in pairs(state.OriginalCollisions) do
            pcall(function()
                if part.Parent then
                    part.CanCollide = originalCanCollide
                end
            end)
        end
        table.clear(state.OriginalCollisions)
        state.NoclipCharacter = nil
    end

    state.Cleanup = function()
        if not state.Alive then return end
        state.Alive = false
        if state.Connection then
            pcall(function() state.Connection:Disconnect() end)
            state.Connection = nil
        end
        if state.FlyConnection then
            pcall(function() state.FlyConnection:Disconnect() end)
            state.FlyConnection = nil
        end
        state.RestoreFly()
        state.RestoreNoclip()
        if RuntimeEnvironment.uorkeeMovementState == state then
            RuntimeEnvironment.uorkeeMovementState = nil
            RuntimeEnvironment.uorkeeMovementCleanup = nil
        end
    end
    RuntimeEnvironment.uorkeeMovementCleanup = state.Cleanup

    state.Connection = RunService.Stepped:Connect(function()
        if not state.Alive or stopped then return end

        local character = LocalPlayer.Character
        if state.NoclipActive() and character then
            if state.NoclipCharacter ~= character then
                state.RestoreNoclip()
                state.NoclipCharacter = character
            end
            for _, descendant in ipairs(character:GetDescendants()) do
                if descendant:IsA("BasePart") then
                    if state.OriginalCollisions[descendant] == nil then
                        state.OriginalCollisions[descendant] = descendant.CanCollide
                    end
                    descendant.CanCollide = false
                end
            end
        elseif state.NoclipCharacter then
            state.RestoreNoclip()
        end
    end)

    state.FlyConnection = RunService.PreSimulation:Connect(function()
        if not state.Alive or stopped then return end

        local character = LocalPlayer.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not state.FlyActive() or not root or root.Anchored
            or not humanoid or humanoid.Health <= 0 then
            if state.FlyRoot then state.RestoreFly() end
            return
        end

        state.EnsureFly(root, humanoid)
        local currentCamera = workspace.CurrentCamera
        local look = currentCamera and currentCamera.CFrame.LookVector or root.CFrame.LookVector
        local forward = Vector3.new(look.X, 0, look.Z)
        if forward.Magnitude < 0.001 then
            local fallback = root.CFrame.LookVector
            forward = Vector3.new(fallback.X, 0, fallback.Z)
        end
        if forward.Magnitude < 0.001 then forward = Vector3.new(0, 0, -1) end
        forward = forward.Unit
        local right = Vector3.new(-forward.Z, 0, forward.X)

        local direction = Vector3.zero
        if not UserInputService:GetFocusedTextBox() then
            local horizontal = (UserInputService:IsKeyDown(Enum.KeyCode.D) and 1 or 0)
                - (UserInputService:IsKeyDown(Enum.KeyCode.A) and 1 or 0)
            local depth = (UserInputService:IsKeyDown(Enum.KeyCode.W) and 1 or 0)
                - (UserInputService:IsKeyDown(Enum.KeyCode.S) and 1 or 0)
            local vertical = (UserInputService:IsKeyDown(Enum.KeyCode.Space) and 1 or 0)
                - ((UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
                    or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)) and 1 or 0)
            direction = forward * depth + right * horizontal + Vector3.yAxis * vertical
        end
        if direction.Magnitude > 1 then direction = direction.Unit end

        humanoid.PlatformStand = true
        state.FlyVelocity.VectorVelocity = direction
            * math.clamp(tonumber(Settings.FlySpeed) or 90, 10, 300)
    end)
end

do
    local state = {
        Alive = true,
        Held = false,
        Applied = false,
        Enforcing = false,
        Original = nil,
        Camera = nil,
        Connections = {},
        VisibilityCharacter = nil,
        OriginalLocalTransparency = setmetatable({}, {__mode = "k"}),
    }
    RuntimeEnvironment.uorkeeThirdPersonState = state

    state.Active = function()
        if Settings.ThirdPersonBindMode == "Hold" then
            return state.Held
        end
        return Settings.ForceThirdPersonEnabled
    end

    state.Capture = function(currentCamera)
        if state.Original then return end
        state.FixedFov = state.IdleFov or currentCamera.FieldOfView
        state.Original = {
            MinZoom = LocalPlayer.CameraMinZoomDistance,
            MaxZoom = LocalPlayer.CameraMaxZoomDistance,
            CameraMode = LocalPlayer.CameraMode,
            OcclusionMode = LocalPlayer.DevCameraOcclusionMode,
            Camera = currentCamera,
            CameraType = currentCamera and currentCamera.CameraType,
            CameraSubject = currentCamera and currentCamera.CameraSubject,
            MouseBehavior = UserInputService.MouseBehavior,
            MouseIconEnabled = UserInputService.MouseIconEnabled,
        }
        RuntimeEnvironment.uorkeeOriginalCameraSettings = state.Original
    end

    state.Trails = {}
    state.RefreshTrails = function(color)
        local model = state.Avatar
        if not model or not model.Parent then return end
        color = color or themeColor()
        local gradient = ColorSequence.new({
            ColorSequenceKeypoint.new(0, color:Lerp(Color3.new(1,1,1), 0.62)),
            ColorSequenceKeypoint.new(0.24, color),
            ColorSequenceKeypoint.new(1, color:Lerp(Color3.new(0,0,0), 0.38)),
        })
        for _, slot in ipairs(MenuUI.TrailSlots) do
            local key = "Trail" .. slot[1]
            local effect = state.Trails[key]
            if not Settings[key] then
                if effect then
                    effect.ribbon:Destroy()
                    effect.a:Destroy()
                    effect.b:Destroy()
                    state.Trails[key] = nil
                end
                continue
            end
            if effect then
                effect.ribbon.Color = gradient
                continue
            end
            local part = model:FindFirstChild(slot[1])
            if not part and slot[3] then
                part = model:FindFirstChild(slot[3]) or model:FindFirstChild(slot[4])
            end
            if not part or not part:IsA("BasePart") then continue end
            local head = slot[1] == "Head"
            local y = head and part.Size.Y*0.25 or (part.Name == slot[1] and 0 or -part.Size.Y*0.36)
            local z = head and part.Size.Z*0.46 or 0
            local half = head and 0.19 or 0.14
            local a = create("Attachment", part, {Name=key.."A", Position=Vector3.new(-half,y,z)})
            local b = create("Attachment", part, {Name=key.."B", Position=Vector3.new(half,y,z)})
            local ribbon = create("Trail", part, {
                Name = "uorkee" .. key, Attachment0 = a, Attachment1 = b,
                FaceCamera = true, Color = gradient, LightEmission = 0.85, LightInfluence = 0,
                Lifetime = 0.42, MinLength = 0.025, MaxLength = 10,
                WidthScale = NumberSequence.new(1, 0),
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 0.05),
                    NumberSequenceKeypoint.new(0.45, 0.32),
                    NumberSequenceKeypoint.new(1, 1),
                }),
            })
            state.Trails[key] = {ribbon=ribbon, a=a, b=b}
        end
    end
    registerRefresh(state.RefreshTrails)

    state.RestoreVisibility = function()
        table.clear(state.Trails)
        if state.CloseWheel then state.CloseWheel(false) end
        state.Dance = nil
        state.AvatarRequest = nil
        if state.Avatar then state.Avatar:Destroy() end
        state.Avatar, state.Hidden, state.VisualParts = nil, nil, nil
        state.ResetArms()
        if state.AppearanceAdded then state.AppearanceAdded:Disconnect() end
        state.AppearanceAdded = nil
        for object, originalTransparency in pairs(state.OriginalLocalTransparency) do
            pcall(function()
                if object.Parent then
                    object.LocalTransparencyModifier = originalTransparency
                end
            end)
        end
        table.clear(state.OriginalLocalTransparency)
        state.VisibilityCharacter = nil
    end

    state.Emotes = {
        {"Rampage", 92849748107049}, {"Griddy", 94390673851036},
        {"Gangnam Style", 116999664042964}, {"Floss", 5917570207},
        {"Wednesday", 111307624328140}, {"Caramelldansen", 130815097772428},
        {"Take the L", 122624487269599},
    }
    state.PlayDance = function(model)
        if model ~= state.Avatar or not model.Parent then return end
        local index = state.Emotes[Settings.DanceIndex] and Settings.DanceIndex or 1
        local emote = state.Emotes[index]
        local previous = state.Dance
        if previous then
            if previous.track then previous.track:Stop(0.1) end
            if previous.clip then previous.clip:Destroy() end
            for _, link in pairs(previous.joints) do link.motor.C0 = link.rest end
        end
        local dancer = model:FindFirstChildOfClass("Humanoid")
        if not dancer then return end
        local dance = {joints = {}, start = os.clock(), index = index}
        state.Dance = dance
        for _, joint in ipairs(model:GetDescendants()) do
            if joint:IsA("Motor6D") then
                dance.joints[joint.Name:gsub(" ", "")] = {motor = joint, rest = joint.C0}
            end
        end
        if dancer.RigType ~= Enum.HumanoidRigType.R15 then return end
        local animator = dancer:FindFirstChildOfClass("Animator") or Instance.new("Animator", dancer)
        local function current()
            return state.Dance == dance and state.Avatar == model and model.Parent ~= nil
        end
        local function verify(track)
            dance.track = track
            track.Looped = true
            track.Priority = Enum.AnimationPriority.Action
            local deadline = os.clock() + 4
            repeat
                task.wait(0.1)
                if not current() then return false end
                if track.IsPlaying and track.Length > 0 and track.TimePosition > 0 then
                    dance.track = track
                    for _, link in pairs(dance.joints) do link.motor.C0 = link.rest end
                    return true
                end
            until os.clock() >= deadline
            track:Stop(0)
            return false
        end
        -- Catalog emotes wrap an Animation with its own playback ID.
        local direct, result = pcall(function()
            local objects = game:GetObjects("rbxassetid://" .. tostring(emote[2]))
            local id
            for _, object in ipairs(objects) do
                local clip = object:IsA("Animation") and object or object:FindFirstChildWhichIsA("Animation", true)
                if clip then id = clip.AnimationId end
                object:Destroy()
            end
            if not current() or not id or id == "" then return false end
            local clip = Instance.new("Animation")
            clip.AnimationId = id
            dance.clip = clip
            clip.Parent = model
            local track = animator:LoadAnimation(clip)
            track:Play(0.15)
            return verify(track)
        end)
        if (direct and result) or not current() then return end
        local before = {}
        for _, track in ipairs(animator:GetPlayingAnimationTracks()) do before[track] = true end
        local ok, played = pcall(function()
            return dancer:PlayEmoteAsync("UorkeeDance" .. index)
        end)
        if not current() then
            if model.Parent then
                for _, t in ipairs(animator:GetPlayingAnimationTracks()) do
                    if not before[t] and t ~= (state.Dance and state.Dance.track) then t:Stop(0) end
                end
            end
            return
        end
        if ok and played then
            for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
                if not before[track] and (verify(track) or not current()) then return end
            end
        end
        warn("uorkee: using local dance", result, played)
    end

    state.BuildWheel = function()
        local wheel = create("Frame", ScreenGui, {
            Name="EmoteWheel", Size=UDim2.fromOffset(420,420), AnchorPoint=Vector2.new(.5,.5),
            Position=UDim2.fromScale(.5,.5), BackgroundColor3=Color3.fromRGB(9,12,22),
            BackgroundTransparency=.17, BorderSizePixel=0, Visible=false, ZIndex=200,
        })
        addCorner(wheel,210)
        local edge = addStroke(wheel,themeColor(),2,.22)
        local scale = create("UIScale",wheel,{Scale=1})
        local function label(parent,text,x,y,w,h,size)
            return create("TextLabel",parent,{
                Text=text, AnchorPoint=Vector2.new(.5,.5), Position=UDim2.fromOffset(x,y),
                Size=UDim2.fromOffset(w,h), Font=Enum.Font.GothamBold, TextSize=size,
                BackgroundTransparency=1, TextColor3=Color3.new(1,1,1), BorderSizePixel=0,
            })
        end
        local hub=label(wheel,"",210,210,158,158,16)
        hub.BackgroundColor3=Color3.fromRGB(17,21,34)
        hub.BackgroundTransparency=.05
        addCorner(hub,79)
        local ring=addStroke(hub,themeColor(),2,.25)
        ring.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
        label(hub,"EMOTES",79,46,120,18,10).TextTransparency=.3
        local hint=label(hub,"",79,111,135,18,10)
        local items={}
        local step=math.pi*2/#state.Emotes
        for i,emote in ipairs(state.Emotes) do
            local angle=(i-1)*step
            local x,y=210+math.sin(angle)*142,210-math.cos(angle)*142
            local title=label(wheel,emote[1],x,y+12,104,30,12)
            addCorner(title,14)
            items[i]={title=title,number=label(wheel,string.format("%02d",i),x,y-15,80,18,12)}
            create("Frame",wheel,{AnchorPoint=Vector2.new(.5,.5),
                Position=UDim2.fromOffset(210+math.sin(angle+step/2)*145,210-math.cos(angle+step/2)*145),
                Size=UDim2.fromOffset(1,104),Rotation=math.deg(angle+step/2),
                BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=.8,BorderSizePixel=0})
        end
        local dot=create("Frame",wheel,{Size=UDim2.fromOffset(9,9),AnchorPoint=Vector2.new(.5,.5),
            BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,ZIndex=3})
        addCorner(dot,5)
        local offset,selected
        local function update()
            local pos=offset/scale.Scale
            local nextIndex=pos.Magnitude>45 and math.floor(math.atan2(pos.X,-pos.Y)/step+.5)%#items+1 or 0
            dot.Visible=nextIndex~=0
            if dot.Visible then
                local pointer=pos.Unit*92
                dot.Position=UDim2.fromOffset(210+pointer.X,210+pointer.Y)
            end
            if selected==nextIndex then return end
            selected=nextIndex
            local tint=themeColor():Lerp(Color3.new(1,1,1),.35)
            edge.Color,ring.Color=tint,tint
            hub.Text=selected==0 and "Cancel" or state.Emotes[selected][1]
            hint.Text=selected==0 and "MOVE MOUSE" or "RELEASE TO PLAY"
            for i,item in ipairs(items) do
                item.title.BackgroundColor3=tint
                item.title.BackgroundTransparency=i==selected and .02 or 1
                item.title.TextColor3=i==selected and Color3.new(0,0,0) or Color3.new(1,1,1)
                item.number.TextColor3=tint
                item.number.Text=i==Settings.DanceIndex and "ACTIVE" or string.format("%02d",i)
            end
        end
        state.OpenWheel=function()
            if wheel.Visible or MenuUI.Open or not state.Active() or not workspace.CurrentCamera then return end
            local size=workspace.CurrentCamera.ViewportSize
            scale.Scale=math.clamp(math.min(size.X,size.Y)/520,.35,1)
            selected,offset=nil,Vector2.zero
            state.WheelBinding=Settings.EmoteKey
            wheel.Visible=true
            update()
        end
        state.CloseWheel=function(commit)
            if not wheel.Visible then return end
            wheel.Visible=false
            state.WheelBinding=nil
            if commit and selected and selected>0 then
                Settings.DanceIndex=selected
                queueAutoSave()
                if state.Avatar and state.Avatar.Parent then task.spawn(state.PlayDance,state.Avatar) end
            end
        end
        state.Connections[#state.Connections+1]=UserInputService.InputChanged:Connect(function(input)
            if not wheel.Visible or input.UserInputType~=Enum.UserInputType.MouseMovement then return end
            if UserInputService.MouseBehavior==Enum.MouseBehavior.Default then
                offset=UserInputService:GetMouseLocation()-wheel.AbsolutePosition-wheel.AbsoluteSize/2
            else
                offset+=Vector2.new(input.Delta.X,input.Delta.Y)
                if offset.Magnitude>150*scale.Scale then offset=offset.Unit*150*scale.Scale end
            end
            update()
        end)
        state.Connections[#state.Connections+1]=UserInputService.WindowFocusReleased:Connect(function()
            state.CloseWheel(false)
        end)
        ConfigControls.DanceIndex=function(value)
            Settings.DanceIndex=state.Emotes[value] and value or 1
            if state.Avatar and state.Avatar.Parent then task.spawn(state.PlayDance,state.Avatar) end
        end
    end

    state.BuildWheel()
    state.UpdateDance = function()
        local dance = state.Dance
        if not dance or (dance.track and dance.track.IsPlaying) then return end
        local phase = (os.clock() - dance.start) * math.pi * ({2.1,1.8,2.2,2.6,1.55,2.4,2.25})[dance.index]
        local swing, bounce = math.sin(phase), math.cos(2 * phase)
        local function pose(name, x, y, z, drop)
            local link = dance.joints[name]
            if link then
                link.motor.C0 = CFrame.new(0, drop or 0, 0) * link.rest * CFrame.Angles(x,y,z)
            end
        end
        if dance.index == 7 then
            local hop = math.abs(swing)
            pose("Root", -0.08, 0.18*swing, -0.12*swing, 0.32*hop-0.09)
            pose("Waist", -0.15, -0.2*swing, 0.17*swing)
            pose("Neck", 0.1*bounce, 0, -0.12*swing)
            pose("RightShoulder", 1.36, 0.35, 0.45)
            pose("RightElbow", 1.78, 0.12, -0.78)
            pose("LeftShoulder", -0.35, 0, -0.65)
            pose("LeftElbow", 0.85, 0, 0.95)
            for _, side in ipairs({-1,1}) do
                local limb = side == -1 and "Left" or "Right"
                local kick = math.max(0,side*swing)
                pose(limb.."Hip", 0.14+1.14*kick, -0.18*side, side*(0.1+0.38*kick))
                pose(limb.."Knee", -0.12-0.65*(1-hop), 0, 0)
            end
            return
        end
        pose("Root", 0.06, swing*0.25, -swing*0.1, -0.12*(1-bounce))
        pose("Waist", -0.12+0.12*bounce, -0.5*swing, swing*0.22)
        pose("Neck", 0.14*bounce, swing*0.2, -swing*0.15)
        for _, side in ipairs({-1,1}) do
            local limb = side == -1 and "Left" or "Right"
            local beat = side*swing
            pose(limb.."Shoulder", 1.15+beat*0.95, -0.4*side, side*(0.65+0.3*bounce))
            pose(limb.."Elbow", 0.85-0.55*beat, 0, 0)
            pose(limb.."Hip", 0.4*math.max(0,beat), 0.16*side, 0.11*side)
            pose(limb.."Knee", -0.55*math.max(0,beat), 0, 0)
            if dance.index == 2 then
                pose(limb.."Shoulder", 0.65+beat, 0, side*0.2)
                pose(limb.."Hip", 0.85*math.max(0,beat), 0, side*0.12)
            elseif dance.index == 3 then
                pose(limb.."Shoulder", 1.25+0.18*bounce, side*0.42, -side*0.28)
                pose(limb.."Hip", 0.48*math.max(0,beat),0,side*0.42)
            elseif dance.index == 4 then
                pose(limb.."Shoulder", side*bounce*0.44, 0, swing*1.1)
                pose(limb.."Elbow",0.08,0,0)
            elseif dance.index == 5 then
                pose(limb.."Shoulder", 1.3+beat*1.25, 0, side*0.8)
                pose(limb.."Elbow",1.4*math.max(0,beat),0,0)
            elseif dance.index == 6 then
                pose(limb.."Shoulder", 2.55,0,side*0.65)
                pose(limb.."Elbow",0.6+0.45*bounce,0,0)
            end
        end
    end

    state.LoadAvatar = function(character, humanoid)
        local request = {}
        state.AvatarRequest = request
        state.VisibilityCharacter = character
        task.spawn(function()
            local function current()
                return state.Alive and state.Active() and state.AvatarRequest == request
                    and LocalPlayer.Character == character and humanoid.Health > 0
            end
            local rig = humanoid.RigType
            local function build(description)
                if rig == Enum.HumanoidRigType.R15 then
                    pcall(function()
                        for i, emote in ipairs(state.Emotes) do
                            description:AddEmote("UorkeeDance" .. i, emote[2])
                        end
                    end)
                end
                return Players:CreateHumanoidModelFromDescriptionAsync(description, rig)
            end
            local ok, model = pcall(function()
                local description = Players:GetHumanoidDescriptionFromUserIdAsync(LocalPlayer.UserId)
                return build(description)
            end)
            if not ok and current() then
                ok, model = pcall(function()
                    return build(humanoid:GetAppliedDescription())
                end)
            end
            if not ok then
                if current() then warn("uorkee avatar unavailable", model) end
                return
            end
            if not current() then
                model:Destroy()
                if state.AvatarRequest == request then state.RestoreVisibility() end
                return
            end
            local body, visualParts = {}, {}
            model.Name = "uorkeeLocalAvatar"
            for _, item in ipairs(model:GetDescendants()) do
                if item:IsA("BaseScript") or item:IsA("ModuleScript") then
                    item:Destroy()
                elseif item:IsA("Humanoid") then
                    item.RequiresNeck = false
                    item.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
                    item.EvaluateStateMachine = false
                    item.BreakJointsOnDeath = false
                elseif item:IsA("BasePart") then
                    item.CanCollide = false
                    item.CanTouch = false
                    item.CanQuery = false
                    visualParts[#visualParts+1] = item
                    item.Massless = true
                    item.LocalTransparencyModifier = 0
                    item.Anchored = item == model:FindFirstChild("HumanoidRootPart")
                    if item.Parent == model then
                        body[item.Name] = true
                    end
                elseif item:IsA("Motor6D") and item.Part1 then
                    item.Enabled = true
                    item.Transform = CFrame.identity
                end
            end
            -- Only the root follows world space. Keep the avatar's own joint offsets.
            if not body.Head or not body.HumanoidRootPart or not current() then
                model:Destroy()
                return
            end
            local hidden = setmetatable({}, {__mode = "k"})
            local function track(item)
                if not item:IsA("BasePart") then return end
                if (item.Parent == character and body[item.Name])
                    or item:FindFirstAncestorOfClass("Accessory") then
                    hidden[item] = true
                end
            end
            for _, item in ipairs(character:GetDescendants()) do track(item) end
            state.AppearanceAdded = character.DescendantAdded:Connect(track)
            state.VisualParts = visualParts
            state.Avatar, state.Hidden = model, hidden
        end)
    end

    state.Restore = function()
        state.RestoreVisibility()
        state.FixedFov = nil
        if not state.Original then
            state.Applied = false
            return
        end
        local original = state.Original
        local currentCamera = workspace.CurrentCamera or state.Camera or Camera
        state.Enforcing = true
        pcall(function()
            LocalPlayer.CameraMinZoomDistance = 0.5
            LocalPlayer.CameraMaxZoomDistance = math.max(
                tonumber(original.MaxZoom) or 128,
                tonumber(original.MinZoom) or 0.5
            )
            LocalPlayer.CameraMinZoomDistance = tonumber(original.MinZoom) or 0.5
            LocalPlayer.CameraMode = original.CameraMode or Enum.CameraMode.Classic
            if original.OcclusionMode then
                LocalPlayer.DevCameraOcclusionMode = original.OcclusionMode
            end
            if currentCamera then
                currentCamera.CameraType = original.CameraType or Enum.CameraType.Custom
                if original.CameraSubject and original.CameraSubject.Parent then
                    currentCamera.CameraSubject = original.CameraSubject
                end
            end
        end)
        state.Enforcing = false
        state.Applied = false
        state.Original = nil
        if RuntimeEnvironment.uorkeeOriginalCameraSettings == original then
            RuntimeEnvironment.uorkeeOriginalCameraSettings = nil
        end
    end

    state.EnforceProperties = function()
        if RuntimeEnvironment.uorkeeKillReplay.Playing then return end
        if state.Enforcing or not state.Active() then return end
        local currentCamera = workspace.CurrentCamera or Camera
        if not currentCamera then return end
        Camera = currentCamera
        state.Camera = currentCamera
        state.Capture(currentCamera)
        local distance = math.clamp(tonumber(Settings.ThirdPersonDistance) or 8, 4, 20)
        state.Enforcing = true
        pcall(function()
            LocalPlayer.CameraMinZoomDistance = 0.5
            LocalPlayer.CameraMaxZoomDistance = distance
            LocalPlayer.CameraMinZoomDistance = distance
            LocalPlayer.CameraMaxZoomDistance = distance
            LocalPlayer.CameraMode = Enum.CameraMode.Classic
            LocalPlayer.DevCameraOcclusionMode = Enum.DevCameraOcclusionMode.Invisicam
        end)
        state.Enforcing = false
        state.Applied = true
    end

    for _, propertyName in ipairs({
        "CameraMode", "CameraMinZoomDistance", "CameraMaxZoomDistance", "DevCameraOcclusionMode",
    }) do
        state.Connections[#state.Connections + 1] =
            LocalPlayer:GetPropertyChangedSignal(propertyName):Connect(function()
                if state.Alive and state.Active() and not state.Enforcing then
                    state.EnforceProperties()
                end
            end)
    end
    state.Connections[#state.Connections + 1] =
        workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
            local currentCamera = workspace.CurrentCamera
            if currentCamera then
                Camera = currentCamera
                state.Camera = currentCamera
                if state.Alive and state.Active() then state.EnforceProperties() end
            end
        end)

    state.Cleanup = function()
        if not state.Alive then return end
        state.Alive = false
        pcall(function() RunService:UnbindFromRenderStep("uorkeeForceThirdPerson") end)
        for _, connection in ipairs(state.Connections) do
            pcall(function() connection:Disconnect() end)
        end
        table.clear(state.Connections)
        state.Restore()
        if RuntimeEnvironment.uorkeeThirdPersonState == state then
            RuntimeEnvironment.uorkeeThirdPersonState = nil
            RuntimeEnvironment.uorkeeThirdPersonCleanup = nil
        end
    end
    RuntimeEnvironment.uorkeeThirdPersonCleanup = state.Cleanup

    state.ArmParts = {}
    state.ViewCache = {}
    state.ViewParts = function(model)
        local entry=state.ViewCache[model]
        if not entry then
            entry={dirty=true}
            local function changed() entry.dirty=true end
            entry.added=model.DescendantAdded:Connect(changed)
            entry.removing=model.DescendantRemoving:Connect(changed)
            state.ViewCache[model]=entry
        end
        if entry.dirty then
            entry.parts=model:GetDescendants()
            entry.visual=model:FindFirstChild("ItemVisual")
            entry.count=0
            if entry.visual then
                for _, part in ipairs(entry.parts) do
                    if part:IsA("BasePart") and part:IsDescendantOf(entry.visual) then entry.count+=1 end
                end
            end
            entry.dirty=false
        end
        return entry
    end
    state.ClearDisplayWeapon = function()
        if state.DisplayWeapon then state.DisplayWeapon:Destroy() end
        state.DisplayWeapon, state.WeaponSource, state.WeaponCount = nil, nil, nil
        state.WeaponRetry = 0
    end

    state.BuildDisplayWeapon = function(source)
        local display = Instance.new("Model")
        display.Name = "uorkeeFloatingWeapon"
        local function original(item, key)
            local saved = state.ArmParts[item]
            if saved and saved.key == key then return saved.original end
            return item[key]
        end
        local function copy(item)
            local archived = item.Archivable
            item.Archivable = true
            local ok, clone = pcall(item.Clone, item)
            item.Archivable = archived
            if ok then return clone end
        end
        -- Copy visible geometry only. Joints and scripts belong to the live viewmodel.
        local function addPart(part)
            if not part:IsA("BasePart") or original(part,"Transparency") >= 1 then return end
            local clone = copy(part)
            if not clone then return end
            clone:ClearAllChildren()
            clone.Anchored = true
            clone.CanCollide = false
            clone.CanTouch = false
            clone.CanQuery = false
            clone.CastShadow = false
            clone.LocalTransparencyModifier = 0
            clone.Transparency = original(part,"Transparency")
            for _, item in ipairs(part:GetChildren()) do
                if item:IsA("DataModelMesh") or item:IsA("Decal") or item:IsA("SurfaceAppearance") then
                    local detail = copy(item)
                    if detail then
                        detail:ClearAllChildren()
                        if item:IsA("SpecialMesh") then detail.Scale = original(item,"Scale") end
                        if item:IsA("Decal") then detail.Transparency = original(item,"Transparency") end
                        detail.Parent = clone
                    end
                end
            end
            clone.Parent = display
        end
        addPart(source)
        for _, part in ipairs(source:GetDescendants()) do addPart(part) end
        if not display:FindFirstChildWhichIsA("BasePart") then display:Destroy() return end
        local center, size = display:GetBoundingBox()
        display.WorldPivot = center
        display:ScaleTo(math.min(1, 3.2 / math.max(size.X, size.Y, size.Z, 0.01)))
        return display
    end

    state.PlaceWeapon = function(source, count, root, view)
        if state.WeaponSource ~= source or state.WeaponCount ~= count then
            state.ClearDisplayWeapon()
            state.WeaponSource, state.WeaponCount = source, count
        end
        if not source then return end
        local now = os.clock()
        if not state.DisplayWeapon and now >= state.WeaponRetry then
            state.WeaponRetry = now + 0.75
            local ok, display = pcall(state.BuildDisplayWeapon, source)
            if not ok or not display then return end
            state.DisplayWeapon = display
            state.WeaponRotation = view.CFrame.Rotation:Inverse() * display:GetPivot().Rotation
        end
        local display = state.DisplayWeapon
        if not display then return end
        local pivot = root.CFrame * CFrame.new(2.6, 1.65 + 0.13*math.sin(now*2.3), 0.25)
            * CFrame.Angles(0.1, -0.48, 0.08*math.sin(now*1.6)) * state.WeaponRotation
        display:PivotTo(pivot)
        if not display.Parent then display.Parent = workspace end
    end

    state.ReleaseArm = function(object, saved)
        state.ArmParts[object] = nil
        if object.Parent then
            object[saved.key] = saved.original
            if saved.modifier ~= nil then object.LocalTransparencyModifier = saved.modifier end
        end
    end

    state.ResetArms = function()
        for _, entry in pairs(state.ViewCache) do
            entry.added:Disconnect()
            entry.removing:Disconnect()
        end
        table.clear(state.ViewCache)
        state.ClearDisplayWeapon()
        for object, saved in pairs(state.ArmParts) do
            state.ReleaseArm(object, saved)
        end
    end

    state.HideArms = function(view, root)
        local now=os.clock()
        local models = workspace:FindFirstChild("ViewModels")
        local folder = models and models:FindFirstChild("FirstPerson")
        local prefix = LocalPlayer.Name:lower() .. " - "
        local function hide(object)
            local mesh = object:IsA("SpecialMesh")
            local key
            if mesh then
                key = "Scale"
            elseif object:IsA("BasePart") or object:IsA("Decal") then
                key = "Transparency"
            elseif object:IsA("Beam") or object:IsA("Trail") or object:IsA("ParticleEmitter")
                or object:IsA("Light") or object:IsA("SurfaceGui") or object:IsA("BillboardGui")
                or object:IsA("Highlight") then
                key = "Enabled"
            else
                return
            end
            local saved = state.ArmParts[object]
            if not saved then
                saved = {key = key, original = object[key]}
                if object:IsA("BasePart") then saved.modifier = object.LocalTransparencyModifier end
                state.ArmParts[object] = saved
            end
            saved.visibleThisFrame = true
            local value = mesh and Vector3.zero or 1
            if key == "Enabled" then value = false end
            if object[key] ~= value then object[key] = value end
            if saved.modifier ~= nil and object.LocalTransparencyModifier ~= 1 then
                object.LocalTransparencyModifier = 1
            end
        end
        local source, count
        local function scan(container)
            for _, model in ipairs(container:GetChildren()) do
                if model.Name:lower():sub(1, #prefix) == prefix then
                    local entry=state.ViewParts(model)
                    entry.seen=now
                    if entry.visual then source,count=entry.visual,entry.count end
                    for _, child in ipairs(entry.parts) do
                        if child.Parent then hide(child) end
                    end
                end
            end
        end
        if folder then scan(folder) end
        scan(view)
        for model, entry in pairs(state.ViewCache) do
            if entry.seen~=now then
                entry.added:Disconnect()
                entry.removing:Disconnect()
                state.ViewCache[model]=nil
            end
        end
        state.PlaceWeapon(source, count, root, view)
        for object, saved in pairs(state.ArmParts) do
            if saved.visibleThisFrame then
                saved.visibleThisFrame = false
            else
                state.ReleaseArm(object, saved)
            end
        end
    end

    state.PositionCamera = function(view)
        local character = LocalPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local focus = character and (character:FindFirstChild("Head") or root)
        if not humanoid or humanoid.Health <= 0 or not root or not focus then return end
        local frame = view.CFrame
        local distance = math.clamp(tonumber(Settings.ThirdPersonDistance) or 8,4,20)
        local position = focus.Position + root.CFrame:VectorToWorldSpace(humanoid.CameraOffset)
        view.CameraType = Enum.CameraType.Custom
        view.CameraSubject = humanoid
        view.CFrame = CFrame.lookAt(position-frame.LookVector*distance,position,frame.UpVector)
        view.Focus = CFrame.new(position)
    end
    state.Connections[#state.Connections+1] = RunService.PreSimulation:Connect(function()
        if RuntimeEnvironment.uorkeeKillReplay.Playing then return end
        if not state.VisualParts then return end
        state.UpdateDance()
        for _, part in ipairs(state.VisualParts) do
            if part.CanCollide then part.CanCollide = false end
            if part.CanTouch then part.CanTouch = false end
            if part.CanQuery then part.CanQuery = false end
        end
    end)

    RunService:BindToRenderStep(
        "uorkeeForceThirdPerson",
        Enum.RenderPriority.Last.Value + 5,
        function()
            if not state.Alive or stopped then return end
            if RuntimeEnvironment.uorkeeKillReplay.Playing then return end
            if not state.Active() then
                if state.Applied then state.Restore() end
                local view = workspace.CurrentCamera
                if view and not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
                    state.IdleFov = view.FieldOfView
                end
                return
            end

            state.EnforceProperties()
            local currentCamera = workspace.CurrentCamera or Camera
            if currentCamera and state.FixedFov
                and math.abs(currentCamera.FieldOfView - state.FixedFov) > 0.001 then
                currentCamera.FieldOfView = state.FixedFov
            end
            local character = LocalPlayer.Character
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            local root = character and character:FindFirstChild("HumanoidRootPart")
            local focusPart = character and (character:FindFirstChild("Head") or root)
            if not currentCamera or not humanoid or humanoid.Health <= 0
                or not root or not focusPart then
                if state.VisibilityCharacter then state.RestoreVisibility() end
                return
            end

            if state.VisibilityCharacter ~= character then
                state.RestoreVisibility()
                state.LoadAvatar(character, humanoid)
            end
            state.HideArms(currentCamera, root)
            if state.Avatar then
                state.Avatar.HumanoidRootPart.CFrame = root.CFrame
                if state.Avatar.Parent ~= workspace then
                    state.Avatar.Parent = workspace
                    task.defer(state.PlayDance, state.Avatar)
                    state.RefreshTrails()
                    for _, part in ipairs(state.VisualParts) do
                        part.CanCollide = false
                        part.CanTouch = false
                        part.CanQuery = false
                    end
                end
                for part in pairs(state.Hidden) do
                    if part:IsDescendantOf(character) then
                        if state.OriginalLocalTransparency[part] == nil then
                            state.OriginalLocalTransparency[part] = part.LocalTransparencyModifier
                        end
                        part.LocalTransparencyModifier = 1
                    else
                        local previous = state.OriginalLocalTransparency[part]
                        if previous ~= nil then part.LocalTransparencyModifier = previous end
                        state.OriginalLocalTransparency[part] = nil
                        state.Hidden[part] = nil
                    end
                end
            else
                for _, part in ipairs(character:GetChildren()) do
                    if part:IsA("BasePart") then
                        if state.OriginalLocalTransparency[part] == nil then
                            state.OriginalLocalTransparency[part] = part.LocalTransparencyModifier
                        end
                        part.LocalTransparencyModifier = 0
                    end
                end
            end

            state.PositionCamera(currentCamera)
        end
    )
end

do
    local state = {
        Alive = true,
        CurrentInterface = nil,
        CurrentScope = nil,
        HiddenImages = setmetatable({}, {__mode = "k"}),
    }
    RuntimeEnvironment.uorkeeCustomScopeState = state

    state.RestoreImages = function()
        for image, original in pairs(state.HiddenImages) do
            if image and image.Parent then
                pcall(function()
                    image.Visible = original.Visible
                    image.ImageTransparency = original.ImageTransparency
                end)
            end
        end
        table.clear(state.HiddenImages)
        state.CurrentInterface = nil
        state.CurrentScope = nil
        if CustomScopeOverlay and CustomScopeOverlay.Parent then
            CustomScopeOverlay.Visible = false
        end
    end

    state.HideImage = function(image)
        if not image or not image.Parent then return end
        if not (image:IsA("ImageLabel") or image:IsA("ImageButton")) then return end
        if not state.HiddenImages[image] then
            state.HiddenImages[image] = {
                Visible = image.Visible,
                ImageTransparency = image.ImageTransparency,
            }
        end
        image.Visible = false
        image.ImageTransparency = 1
    end

    state.FindEquippedScope = function()
        local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
        local mainGui = playerGui and playerGui:FindFirstChild("MainGui")
        local mainFrame = mainGui and mainGui:FindFirstChild("MainFrame")
        local itemInterfaces = mainFrame and mainFrame:FindFirstChild("ItemInterfaces")
        if not itemInterfaces then return nil, nil end

        local playerPrefix = LocalPlayer.Name .. " - "
        local fallbackInterface
        local fallbackScope
        for _, itemInterface in ipairs(itemInterfaces:GetChildren()) do
            if itemInterface:IsA("GuiObject") and itemInterface.Visible then
                local mouseInterface = itemInterface:FindFirstChild("Mouse")
                local scope = mouseInterface and mouseInterface:FindFirstChild("Scope")
                if scope and scope:IsA("GuiObject") then
                    if itemInterface.Name:sub(1, #playerPrefix) == playerPrefix then
                        return itemInterface, scope
                    end
                    fallbackInterface = fallbackInterface or itemInterface
                    fallbackScope = fallbackScope or scope
                end
            end
        end
        return fallbackInterface, fallbackScope
    end

    state.Cleanup = function()
        if not state.Alive then return end
        state.Alive = false
        pcall(function() RunService:UnbindFromRenderStep("uorkeeCustomScope") end)
        state.RestoreImages()
        if RuntimeEnvironment.uorkeeCustomScopeState == state then
            RuntimeEnvironment.uorkeeCustomScopeState = nil
            RuntimeEnvironment.uorkeeCustomScopeCleanup = nil
        end
    end
    RuntimeEnvironment.uorkeeCustomScopeCleanup = state.Cleanup

    RunService:BindToRenderStep(
        "uorkeeCustomScope",
        Enum.RenderPriority.Last.Value + 7,
        function()
            if not state.Alive or stopped then return end
            if RuntimeEnvironment.uorkeeKillReplay.Playing then
                state.RestoreImages()
                return
            end
            if not Settings.CustomScopeEnabled then
                if state.CurrentScope or CustomScopeOverlay.Visible then
                    state.RestoreImages()
                end
                return
            end

            local itemInterface, scope = state.FindEquippedScope()
            local rmbHeld = UserInputService:IsMouseButtonPressed(
                Enum.UserInputType.MouseButton2
            )
            local scopeActive = scope and (scope.Visible or rmbHeld)

            if not scopeActive then
                if state.CurrentScope or CustomScopeOverlay.Visible then
                    state.RestoreImages()
                end
                return
            end

            if state.CurrentScope ~= scope then
                state.RestoreImages()
                state.CurrentInterface = itemInterface
                state.CurrentScope = scope
            end

            for _, descendant in ipairs(scope:GetDescendants()) do
                if descendant:IsA("ImageLabel") or descendant:IsA("ImageButton") then
                    state.HideImage(descendant)
                end
            end

            local aimingVignette = itemInterface:FindFirstChild("AimingVignette")
            if aimingVignette then
                state.HideImage(aimingVignette)
            end

            CustomScopeHorizontal.BackgroundColor3 = themeColor()
            CustomScopeVertical.BackgroundColor3 = themeColor()
            CustomScopeOverlay.Visible = true
        end
    )
end

local FakeLag = {
    Sleeping = false,
    NextSwitch = 0,
    WarningShown = false,
}

function FakeLag.Warn(message)
    if FakeLag.WarningShown then return end
    FakeLag.WarningShown = true
    warn("[uorkee hub] Fake Lag: " .. message)
end

function FakeLag.Restore()
    local root = FakeLag.Root or RuntimeEnvironment.uorkeeFakeLagRoot
    local setter = SetHiddenProperty or RuntimeEnvironment.uorkeeFakeLagSetter
    if root and type(setter) == "function" then
        pcall(setter, root, "NetworkIsSleeping", false)
    end
    FakeLag.Root = nil
    FakeLag.Sleeping = false
    FakeLag.NextSwitch = 0
    RuntimeEnvironment.uorkeeFakeLagRoot = nil
    RuntimeEnvironment.uorkeeFakeLagSetter = nil
end

RunService:BindToRenderStep("uorkeeFakeLag", Enum.RenderPriority.Last.Value + 1, function()
    if not Settings.FakeLagEnabled then
        if FakeLag.Root or FakeLag.Sleeping then
            FakeLag.Restore()
        end
        return
    end

    if type(SetHiddenProperty) ~= "function" then
        FakeLag.Warn("sethiddenproperty is not available in this executor build")
        return
    end

    local _, root = characterInfo(LocalPlayer)
    if not root then
        FakeLag.Restore()
        return
    end

    if FakeLag.Root ~= root then
        FakeLag.Restore()
        FakeLag.Root = root
        RuntimeEnvironment.uorkeeFakeLagRoot = root
        RuntimeEnvironment.uorkeeFakeLagSetter = SetHiddenProperty
    end

    local now = os.clock()
    if now < FakeLag.NextSwitch then return end

    local sleeping = not FakeLag.Sleeping
    local success = pcall(SetHiddenProperty, root, "NetworkIsSleeping", sleeping)
    if not success then
        FakeLag.Warn("this executor cannot change NetworkIsSleeping")
        FakeLag.Restore()
        return
    end

    FakeLag.Sleeping = sleeping
    FakeLag.NextSwitch = now + (sleeping and Settings.FakeLagHold or Settings.FakeLagRelease)
end)

MenuUI.terminate = function()
    MenuUI.Alive = false
    for _, tween in ipairs(MenuUI.Tweens) do tween:Cancel() end
    if MenuUI.PageTween then MenuUI.PageTween:Cancel() end
    pcall(function() RunService:UnbindFromRenderStep("uorkeeMenuFX") end)
    if stopped then return end
    stopped = true
    if ConfigState.AutoSave then
        pcall(function() saveConfig("default") end)
    end
    pcall(saveConfigState)
    if RuntimeEnvironment.uorkeeConfigSessionToken == ConfigSessionToken then
        RuntimeEnvironment.uorkeeConfigSessionToken = nil
    end
    pcall(function() RunService:UnbindFromRenderStep("uorkeeAimlock") end)
    pcall(function() RunService:UnbindFromRenderStep("uorkeeESP") end)
    pcall(function() RunService:UnbindFromRenderStep("uorkeeTriggerbot") end)
    pcall(function() RunService:UnbindFromRenderStep("uorkeeTeleportBind") end)
    pcall(function() RunService:UnbindFromRenderStep("uorkeeBackstabTeleport") end)
    pcall(function() RunService:UnbindFromRenderStep("uorkeeForceThirdPerson") end)
    pcall(function() RunService:UnbindFromRenderStep("uorkeeCustomScope") end)
    pcall(function() RunService:UnbindFromRenderStep("uorkeeFakeLag") end)
    FakeLag.Restore()
    if MainInputConnection then
        pcall(function() MainInputConnection:Disconnect() end)
        MainInputConnection = nil
    end
    if MainInputEndedConnection then
        pcall(function() MainInputEndedConnection:Disconnect() end)
        MainInputEndedConnection = nil
    end
    if FeatureHUDDragMoveConnection then
        pcall(function() FeatureHUDDragMoveConnection:Disconnect() end)
        FeatureHUDDragMoveConnection = nil
    end
    if FeatureHUDDragEndConnection then
        pcall(function() FeatureHUDDragEndConnection:Disconnect() end)
        FeatureHUDDragEndConnection = nil
    end
    RuntimeEnvironment.uorkeeInputConnections = nil
    pcall(function() InfiniteJumpConnection:Disconnect() end)
    if RuntimeEnvironment.uorkeeInfiniteJumpConnection == InfiniteJumpConnection then
        RuntimeEnvironment.uorkeeInfiniteJumpConnection = nil
    end
    cleanupDeathStatues()
    if RuntimeEnvironment.uorkeeDeathStatueCleanup == cleanupDeathStatues then
        RuntimeEnvironment.uorkeeDeathStatueCleanup = nil
    end
    cleanupHitSound()
    if RuntimeEnvironment.uorkeeHitSoundCleanup == cleanupHitSound then
        RuntimeEnvironment.uorkeeHitSoundCleanup = nil
    end
    cleanupCombatNotifications()
    if RuntimeEnvironment.uorkeeCombatNotificationsCleanup == cleanupCombatNotifications then
        RuntimeEnvironment.uorkeeCombatNotificationsCleanup = nil
    end
    cleanupVictoryMusic()
    if RuntimeEnvironment.uorkeeVictoryMusicCleanup == cleanupVictoryMusic then
        RuntimeEnvironment.uorkeeVictoryMusicCleanup = nil
    end
    local ambientCleanup = RuntimeEnvironment.uorkeeAmbientModeCleanup
    if type(ambientCleanup) == "function" then pcall(ambientCleanup) end
    local boundaryCleanup = RuntimeEnvironment.uorkeeBoundaryCleanup
    if type(boundaryCleanup) == "function" then pcall(boundaryCleanup) end
    if type(RuntimeEnvironment.uorkeeMovementCleanup) == "function" then
        pcall(RuntimeEnvironment.uorkeeMovementCleanup)
    end
    if type(RuntimeEnvironment.uorkeeThirdPersonCleanup) == "function" then
        pcall(RuntimeEnvironment.uorkeeThirdPersonCleanup)
    end
    if type(RuntimeEnvironment.uorkeeCustomScopeCleanup) == "function" then
        pcall(RuntimeEnvironment.uorkeeCustomScopeCleanup)
    end
    for player in pairs(PlayerESP) do
        removePlayerESP(player)
    end
    ScreenGui:Destroy()
end

addAction("Terminate uorkee hub", MenuUI.terminate)

MenuButton.MouseButton1Click:Connect(function()
    MenuUI.setOpen(not MenuUI.Open)
end)

local InputHelpers = {}

function InputHelpers.FromInput(input)
    if input.KeyCode and input.KeyCode ~= Enum.KeyCode.Unknown then
        return input.KeyCode
    end
    local inputType = input.UserInputType
    if inputType == Enum.UserInputType.MouseButton1
        or inputType == Enum.UserInputType.MouseButton2
        or inputType == Enum.UserInputType.MouseButton3 then
        return inputType
    end
end

function InputHelpers.Matches(input, binding)
    return binding ~= nil
        and (input.KeyCode == binding or input.UserInputType == binding)
end

function InputHelpers.ToggleSetting(settingKey)
    local value = not Settings[settingKey]
    local setter = ConfigControls[settingKey]
    if setter then
        setter(value)
    else
        Settings[settingKey] = value
        queueAutoSave()
    end
end

MainInputConnection = UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if stopped then return end

    -- Binding capture must run before the Roblox/UI processed-input guard.
    -- Mouse clicks made while the menu is open are otherwise discarded.
    if waitingForBindingSetting then
        local capturedSetting = waitingForBindingSetting
        local binding = InputHelpers.FromInput(input)
        if binding then
            Settings[capturedSetting] = binding
            waitingForBindingSetting = nil
            if capturedSetting == "BackstabTeleportKey" then
                local state = RuntimeEnvironment.uorkeeBackstabState
                state.Held, state.Toggled, state.Target = false, false, nil
            end
            refreshKeyButtons()
            queueAutoSave()
        end
        return
    end

    local third = RuntimeEnvironment.uorkeeThirdPersonState
    if third and third.WheelBinding and input.KeyCode == Enum.KeyCode.Escape then
        third.CloseWheel(false)
        return
    end
    if third and not gameProcessed and not UserInputService:GetFocusedTextBox()
        and InputHelpers.Matches(input, Settings.EmoteKey) then
        third.OpenWheel()
        if third.WheelBinding then return end
    end
    if input.UserInputType == Enum.UserInputType.MouseButton1 and not gameProcessed then
        HitSoundAttackHeld = true
        noteLocalAttack(hoveredPlayer())
    end
    if gameProcessed then return end

    local backstabState = RuntimeEnvironment.uorkeeBackstabState
    local pressedBackstabKey = InputHelpers.Matches(input, Settings.BackstabTeleportKey)
    if pressedBackstabKey then
        local wasActive = backstabState.Active()
        if Settings.BackstabTeleportBindMode == "Hold" then
            backstabState.Held = true
        else
            backstabState.Toggled = not backstabState.Toggled
        end
        if backstabState.Active() then
            if not wasActive then backstabState.Target = nil end
            backstabState.Follow()
        else
            backstabState.Target = nil
        end
    end

    if not pressedBackstabKey and not backstabState.Active()
        and InputHelpers.Matches(input, Settings.TeleportKey) then
        if Settings.TeleportBindMode == "Hold" then
            TeleportBindHeld = true
        else
            TeleportBindToggled = not TeleportBindToggled
        end
        nextTeleportBindAt = os.clock() + 0.18
        teleportToNearestPlayer()
    end

    if InputHelpers.Matches(input, Settings.AimbotKey) then
        if Settings.AimbotBindMode == "Hold" then
            AimbotBindHeld = true
        else
            InputHelpers.ToggleSetting("AimbotEnabled")
        end
    end

    if InputHelpers.Matches(input, Settings.TriggerbotKey) then
        if Settings.TriggerbotBindMode == "Hold" then
            TriggerbotBindHeld = true
        else
            InputHelpers.ToggleSetting("TriggerbotEnabled")
        end
    end

    if InputHelpers.Matches(input, Settings.NoclipKey) then
        local state = RuntimeEnvironment.uorkeeMovementState
        if state then
            if Settings.NoclipBindMode == "Hold" then
                state.NoclipHeld = true
            else
                InputHelpers.ToggleSetting("NoclipEnabled")
            end
        end
    end

    if InputHelpers.Matches(input, Settings.FlyKey) then
        local state = RuntimeEnvironment.uorkeeMovementState
        if state then
            if Settings.FlyBindMode == "Hold" then
                state.FlyHeld = true
            else
                InputHelpers.ToggleSetting("FlyEnabled")
            end
        end
    end

    if InputHelpers.Matches(input, Settings.ThirdPersonKey) then
        local state = RuntimeEnvironment.uorkeeThirdPersonState
        if state then
            if Settings.ThirdPersonBindMode == "Hold" then
                state.Held = true
            else
                InputHelpers.ToggleSetting("ForceThirdPersonEnabled")
            end
        end
    end

    if InputHelpers.Matches(input, Settings.MenuKey) then
        MenuUI.setOpen(not MenuUI.Open)
    end
end)

MainInputEndedConnection = UserInputService.InputEnded:Connect(function(input)
    local third = RuntimeEnvironment.uorkeeThirdPersonState
    if third and third.WheelBinding and InputHelpers.Matches(input, third.WheelBinding) then
        third.CloseWheel(third.Active() and not MenuUI.Open)
    end
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        HitSoundAttackHeld = false
    end
    if stopped then return end
    if InputHelpers.Matches(input, Settings.TeleportKey) then
        TeleportBindHeld = false
    end
    if InputHelpers.Matches(input, Settings.BackstabTeleportKey) then
        local state = RuntimeEnvironment.uorkeeBackstabState
        state.Held = false
        if Settings.BackstabTeleportBindMode == "Hold" then
            state.Target = nil
        end
    end
    if InputHelpers.Matches(input, Settings.AimbotKey) then
        AimbotBindHeld = false
    end
    if InputHelpers.Matches(input, Settings.TriggerbotKey) then
        TriggerbotBindHeld = false
    end
    if InputHelpers.Matches(input, Settings.NoclipKey) then
        local state = RuntimeEnvironment.uorkeeMovementState
        if state then state.NoclipHeld = false end
    end
    if InputHelpers.Matches(input, Settings.FlyKey) then
        local state = RuntimeEnvironment.uorkeeMovementState
        if state then state.FlyHeld = false end
    end
    if InputHelpers.Matches(input, Settings.ThirdPersonKey) then
        local state = RuntimeEnvironment.uorkeeThirdPersonState
        if state then state.Held = false end
    end
end)
RuntimeEnvironment.uorkeeInputConnections = {
    MainInputConnection, MainInputEndedConnection,
    FeatureHUDDragMoveConnection, FeatureHUDDragEndConnection,
}

refreshTheme()

task.defer(function()
    if RuntimeEnvironment.uorkeeConfigSessionToken ~= ConfigSessionToken then return end
    if ConfigState.AutoSave then
        ConfigState.ActiveConfig = "default"
        local success, saveError = saveConfig("default")
        if success then
            saveConfigState()
            setConfigStatus("Auto Save active: default", true)
        else
            setConfigStatus("Config unavailable: " .. tostring(saveError), false)
        end
    else
        saveConfigState()
        setConfigStatus("Auto Save disabled", true)
    end
end)
