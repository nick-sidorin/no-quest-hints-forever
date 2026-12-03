-- View-only quest title filtering. Forever's Camelot prefix ignores the native
-- showQuestLevel CVar, so changing that CVar alone cannot remove [level].
-- Never replace return-value functions, alter quest data or hook all FontStrings.
local api = NoQuestHintsForeverAPI
if not api then return end
local records = setmetatable({}, { __mode = "k" })
local hooked, queued = {}, false
local journalScripts = setmetatable({}, { __mode = "k" })
local queue, refreshJournalRow
local installTracker, installMapTooltips, refreshActiveMapTooltip

local function inCombat()
    return type(InCombatLockdown) == "function" and InCombatLockdown()
end

local function call(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, value = pcall(fn, ...)
    if ok then return value end
end

local function questID(owner)
    return owner and (owner.questID or owner.id)
end

local function metadata(owner)
    return api.GetQuestTitleMetadata(owner)
end

local function color(font)
    if type(font.GetTextColor) ~= "function" then return end
    local ok, r, g, b, a = pcall(font.GetTextColor, font)
    if ok then return {r,g,b,a or 1} end
end

local function sameColor(a, b)
    if not a or not b then return false end
    for i=1,4 do if a[i] ~= b[i] then return false end end
    return true
end

local function writable(object)
    if not object then return false end
    -- A synchronous post-hook is only for ordinary presentation regions.
    for _, method in ipairs({"IsForbidden", "IsProtected"}) do
        if type(object[method]) == "function" then
            local ok, value = pcall(object[method], object)
            if not ok or value then return false end
        end
    end
    return true
end

local function restore(scope)
    for font, record in pairs(records) do
        if scope and record.scope ~= scope then
            -- Journal callbacks must never synchronously touch tracker regions.
        elseif (record.context and not record.context()) or questID(record.owner) ~= record.id then
            records[font] = nil -- pooled region belongs to a different quest now
        elseif writable(record.owner) and writable(font) then
            local done = true
            if call(font.GetText, font) == record.lastText and type(font.SetText) == "function" then
                done = pcall(font.SetText, font, record.originalText)
            end
            if record.originalColor and sameColor(color(font), record.lastColor)
                and type(font.SetTextColor) == "function" then
                local ok = pcall(font.SetTextColor, font, unpack(record.originalColor))
                done = done and ok
            end
            if done then records[font] = nil end
        end
    end
end

local function apply(font, owner, hideLevels, hideDifficulty, scope)
    if not font or type(font.SetText) ~= "function" then return end
    if not writable(owner) or not writable(font) then return end
    local id = metadata(owner)
    if not id then return end
    local current = call(font.GetText, font)
    if type(current) ~= "string" then return end
    local currentColor = color(font)
    local record = records[font]
    if not record or record.id ~= id or record.lastText ~= current then
        local originalColor = currentColor
        if record and record.id == id and sameColor(currentColor, record.lastColor) then
            originalColor = record.originalColor
        end
        record = { owner=owner, id=id, scope=scope, originalText=current, originalColor=originalColor }
        records[font] = record
    elseif currentColor and not sameColor(currentColor, record.lastColor) then
        -- A fresh native hover/layout may have set a new difficulty color.
        record.originalColor = currentColor
    end
    record.owner = owner
    record.context = owner.nqhTooltipContext
    local desired = api.FormatQuestTitle(record.originalText, owner, hideLevels, hideDifficulty)
    if desired ~= current then pcall(font.SetText, font, desired) end
    if hideDifficulty and type(font.SetTextColor) == "function" then
        local normal = NORMAL_FONT_COLOR or {r=1,g=0.82,b=0}
        pcall(font.SetTextColor, font, normal.r, normal.g, normal.b, currentColor and currentColor[4] or 1)
    elseif record.originalColor and type(font.SetTextColor) == "function" then
        pcall(font.SetTextColor, font, unpack(record.originalColor))
    end
    record.lastText, record.lastColor = call(font.GetText, font), color(font)
end

local function hookJournalScripts(button)
    if type(button.HookScript) ~= "function" then return end
    local scripts = journalScripts[button] or {}
    journalScripts[button] = scripts
    -- XML rows can retain pre-hook function references. Append to the actual
    -- frame scripts too, rather than relying solely on global-name hooks.
    for _, event in ipairs({ "OnEnter", "OnLeave" }) do
        if not scripts[event] then scripts[event] = pcall(button.HookScript, button, event, refreshJournalRow) end
    end
end

-- Forever builds journal rows in local helpers, so their narrow accessible
-- boundary is QuestLogQuests_Update's return. Only correct existing text/color;
-- do not invoke native rebuild/layout/cache helpers from the post-hook.
refreshJournalRow = function(button)
    if inCombat() or not writable(button) or (button.info and button.info.isHeader) then return end
    local levels = api.IsQuestLevelsHidden() == true
    local difficulty = api.IsQuestDifficultyHidden() == true
    if not levels and not difficulty then restore("journal"); return end
    hookJournalScripts(button)
    apply(button.Text, button, levels, difficulty, "journal")
    apply(button.TagText, button, false, difficulty, "journal")
end

local function refreshJournal()
    if inCombat() then return end
    if not api.IsQuestLevelsHidden() and not api.IsQuestDifficultyHidden() then restore("journal"); return end
    if QuestScrollFrame and QuestScrollFrame.titleFramePool
        and type(QuestScrollFrame.titleFramePool.EnumerateActive) == "function" then
        for button in QuestScrollFrame.titleFramePool:EnumerateActive() do refreshJournalRow(button) end
    end
end

local function refresh()
    if inCombat() then return end
    local levels = api.IsQuestLevelsHidden() == true
    local difficulty = api.IsQuestDifficultyHidden() == true
    if not levels and not difficulty then restore(); return end
    refreshJournal()
    installTracker()
    installMapTooltips()
    refreshActiveMapTooltip()
    if QuestObjectiveTracker and type(QuestObjectiveTracker.usedBlocks) == "table" then
        for _, blocks in pairs(QuestObjectiveTracker.usedBlocks) do
            if type(blocks) == "table" then
                for _, block in pairs(blocks) do
                    if type(block) == "table" or type(block) == "userdata" then
                        apply(block.HeaderText, block, levels, difficulty)
                    end
                end
            end
        end
    end
end

queue = function()
    if queued or (not api.IsQuestLevelsHidden() and not api.IsQuestDifficultyHidden() and not next(records)) then return end
    if C_Timer and type(C_Timer.After) == "function" then
        queued = true
        C_Timer.After(0, function() queued = false; refresh() end)
    end
end

local trackerHooks = setmetatable({}, { __mode = "k" })
local pinHooks = setmetatable({}, { __mode = "k" })
local mapHooks = setmetatable({}, { __mode = "k" })
local tooltipPins = setmetatable({}, { __mode = "k" })

local function post(object, method, callback, registry)
    if not object or type(object[method]) ~= "function" or type(hooksecurefunc) ~= "function" then return end
    local methods = registry[object] or {}
    registry[object] = methods
    if methods[method] == object[method] then return end
    if pcall(hooksecurefunc, object, method, callback) then methods[method] = object[method] end
end

local function visitBlocks(callback)
    local module = QuestObjectiveTracker
    if not module or type(module.usedBlocks) ~= "table" then return end
    for _, blocks in pairs(module.usedBlocks) do
        if type(blocks) == "table" then
            for _, block in pairs(blocks) do callback(block) end
        end
    end
end

installTracker = function()
    if inCombat() then return end
    local module = QuestObjectiveTracker
    if not writable(module) then return end
    local function attach(block)
        if (type(block) ~= "table" and type(block) ~= "userdata") or not writable(block) then return end
        local function changed(self)
            if self.parentModule == QuestObjectiveTracker then queue() end
        end
        post(block, "SetHeader", changed, trackerHooks)
        post(block, "UpdateHighlight", changed, trackerHooks)
    end
    -- GetBlock returns after pool registration and before UpdateSingle:SetHeader.
    -- Enumerate read-only: never call GetBlock/UpdateSingle/MarkDirty ourselves.
    post(module, "GetBlock", function()
        if not inCombat() then visitBlocks(attach) end
        queue()
    end, trackerHooks)
    post(module, "UpdateSingle", queue, trackerHooks)
    visitBlocks(attach)
end

local function titleLine(tooltip)
    local name = call(tooltip and tooltip.GetName, tooltip)
    return tooltip and (tooltip.TextLeft1 or (name and _G[name .. "TextLeft1"]))
end

local function tooltipQuestID(pin, font)
    if type(pin.GetQuestID) == "function" then return call(pin.GetQuestID, pin) end
    -- Blob UpdateTooltip uses a raw title and keeps its hovered ID local. Resolve
    -- only an unambiguous exact title from live journal C data; never guess IDs.
    local text = call(font and font.GetText, font)
    local log = C_QuestLog or {}
    local count = call(log.GetNumQuestLogEntries)
    if type(text) ~= "string" or type(count) ~= "number" then return end
    local match
    for i=1,count do
        local info = call(log.GetInfo, i)
        if type(info) == "table" and not info.isHeader and info.title == text then
            if call(log.IsThreatQuest, info.questID) then return end
            if match then return end
            match = info.questID
        end
    end
    return match
end

local function refreshMapTooltip(pin)
    if inCombat() or not tooltipPins[pin] then return end
    local tooltip = GameTooltip
    if not writable(tooltip) or call(tooltip.GetOwner, tooltip) ~= pin then return end
    local font = titleLine(tooltip)
    if not writable(font) then return end
    local id = tooltipQuestID(pin, font)
    if not id then return end
    local owner = { questID=id, nqhTooltipContext=function()
        return GameTooltip == tooltip and call(tooltip.GetOwner, tooltip) == pin and tooltipQuestID(pin, font) == id
    end }
    local levels = api.IsQuestLevelsHidden() == true
    local difficulty = api.IsQuestDifficultyHidden() == true
    if not levels and not difficulty then restore("tooltip"); return end
    apply(font, owner, levels, difficulty, "tooltip")
end

refreshActiveMapTooltip = function()
    local owner = call(GameTooltip and GameTooltip.GetOwner, GameTooltip)
    if owner then refreshMapTooltip(owner) end
end

installMapTooltips = function()
    if inCombat() then return end
    local map = WorldMapFrame
    if not writable(map) or type(map.EnumeratePinsByTemplate) ~= "function" then return end
    local function scan()
        if inCombat() then return end
        for _, template in ipairs({ "QuestPinTemplate", "QuestBlobPinTemplate", "NQHQuestBlobPinTemplate" }) do
            for pin in map:EnumeratePinsByTemplate(template) do
                if writable(pin) then
                    tooltipPins[pin] = true
                    post(pin, "OnMouseEnter", refreshMapTooltip, pinHooks)
                    post(pin, "UpdateTooltip", refreshMapTooltip, pinHooks)
                    local methods = pinHooks[pin] or {}
                    pinHooks[pin] = methods
                    -- Only append to an EXISTING interactive marker script.
                    -- Blob pins span the canvas and have no native OnEnter;
                    -- registering one there changes mouse focus over the map.
                    -- Their native OnUpdate already calls hooked UpdateTooltip.
                    if template == "QuestPinTemplate" and not methods.script
                        and type(pin.HookScript) == "function"
                        and type(call(pin.GetScript, pin, "OnEnter")) == "function" then
                        methods.script = pcall(pin.HookScript, pin, "OnEnter", refreshMapTooltip)
                    end
                end
            end
        end
    end
    post(map, "AcquirePin", scan, mapHooks)
    scan()
end

local function install()
    if type(hooksecurefunc) ~= "function" then return end
    local journalHooks = {
        QuestLogQuests_Update = refreshJournal,
        QuestMapLogTitleButton_OnEnter = refreshJournalRow,
        QuestMapLogTitleButton_OnLeave = refreshJournalRow,
    }
    for name, callback in pairs(journalHooks) do
        if not hooked[name] and type(_G[name]) == "function" then hooked[name] = pcall(hooksecurefunc, name, callback) end
    end
    installTracker()
    installMapTooltips()
end

function api.RefreshQuestPresentation()
    if api.IsQuestLevelsHidden() or api.IsQuestDifficultyHidden() or next(records) then install(); queue() end
end

function api.RestoreQuestPresentation()
    if api.IsQuestLevelsHidden() or api.IsQuestDifficultyHidden() then return false end
    if not inCombat() then restore() end
    return next(records) == nil
end

local events = CreateFrame("Frame")
for _, event in ipairs({"ADDON_LOADED", "PLAYER_LOGIN", "PLAYER_ENTERING_WORLD", "QUEST_LOG_UPDATE", "PLAYER_LEVEL_UP", "PLAYER_REGEN_ENABLED", "CVAR_UPDATE"}) do
    events:RegisterEvent(event)
end
events:SetScript("OnEvent", function() api.RefreshQuestPresentation() end)
