-- Real core/policy/adapters with copied methods, captured scripts and native
-- dirty updates. NQH_RUNTIME_ROOT permits behavioral comparison with old main.
local root=os.getenv('NQH_RUNTIME_ROOT') or 'NoQuestHintsForever'
local scenario=os.getenv('NQH_SURFACE')
local function load(name, optional)
    local fn,err=loadfile(root..'/'..name..'.lua')
    if fn then fn() elseif not optional then error(err) end
end
local function session(objectives,turnIns,hidden,late)
    local pending,frames,tooltips={}, {}, {}
    local combat=false
    local info={
        {questID=1,title='Wanted: 40 [40] foes',difficultyLevel=40},
        {questID=2,title='Second quest',difficultyLevel=16},
    }
    local function font(text)
        local f={text=text,rgba={1,.1,0,1}}
        function f:GetText() return self.text end
        function f:GetTextColor() return unpack(self.rgba) end
        function f:IsProtected() return self.protected==true end
        function f:IsForbidden() return self.forbidden==true end
        function f:SetText(text) assert(not combat and not self.protected and not self.forbidden);self.text=text end
        function f:SetTextColor(...) assert(not combat and not self.protected and not self.forbidden);self.rgba={...} end
        return f
    end
    local function frame(kind)
        local f={events={},scripts={},shown=true,alpha=1}
        function f:RegisterEvent(e) self.events[e]=true end
        function f:SetScript(e,fn) self.scripts[e]=fn end
        function f:GetScript(e) return self.scripts[e] end
        function f:HookScript(e,fn)
            local old=self.scripts[e]
            self.scripts[e]=function(...) if old then old(...) end;fn(...) end
        end
        function f:Show() self.shown=true end
        function f:Hide() self.shown=false end
        function f:IsShown() return self.shown end
        function f:GetAlpha() return self.alpha end
        function f:SetAlpha(a) self.alpha=a end
        function f:SetOwner(o) self.owner=o end
        function f:GetOwner() return self.owner end
        function f:SetText(t,r,g,b)
            self.TextLeft1.text=t;self.TextLeft1.rgba={r or 1,g or .82,b or 0,1};self.lines={}
        end
        function f:AddLine(t) self.lines[#self.lines+1]=t end
        if kind=='GameTooltip' then f.TextLeft1=font('');tooltips[#tooltips+1]=f end
        frames[#frames+1]=f;return f
    end
    CreateFrame=frame;UIParent={};GameTooltip=frame('GameTooltip')
    InCombatLockdown=function() return combat end
    C_Timer={After=function(delay,fn) assert(delay==0,'arbitrary timer delay');pending[#pending+1]=fn end}
    hooksecurefunc=function(owner,name,fn)
        if type(owner)=='string' then
            local old=_G[owner];local after=name
            _G[owner]=function(...) local result=old(...);after(...);return result end
        else
            assert(type(owner[name])=='function')
            local old=owner[name]
            owner[name]=function(...) local result=old(...);fn(...);return result end
        end
    end
    local function event(e,arg)
        for _,f in ipairs(frames) do if f.events[e] then f.scripts.OnEvent(f,e,arg) end end
    end
    local function flush()
        local n=0
        while #pending>0 do n=n+1;assert(n<40,'unbounded reconciliation');table.remove(pending,1)() end
    end
    C_QuestLog={GetTitleForQuestID=function(id) return info[id] and info[id].title end,
        GetQuestDifficultyLevel=function(id) return info[id] and info[id].difficultyLevel end,
        GetNumQuestLogEntries=function() return #info end,GetInfo=function(i) return info[i] end,
        IsEliteQuest=function(id) return id==1 end,
        GetQuestObjectives=function() return {{text='0/5 objective',finished=false}} end}
    NORMAL_FONT_COLOR={r=1,g=.82,b=0}
    GetQuestDifficultyColor=function() return {r=1,g=.1,b=0} end
    QuestCache=setmetatable({}, {__index=function() error('shared quest cache touched') end})
    GetQuestsOnMapCached=function() error('shared map cache touched') end
    local calls={headers=0,highlight=0,updates=0,acquired=0,clicks=0,nativeEnter=0}
    ObjectiveTrackerBlockMixin={
        SetHeader=function(self,t) calls.headers=calls.headers+1;self.HeaderText.text=t end,
        UpdateHighlight=function(self) calls.highlight=calls.highlight+1;self.HeaderText.rgba={0,1,0,1} end,
    }
    -- Snapshot copying, NOT __index inheritance, as native Mixin does.
    local function block(id,module)
        local b={id=id,parentModule=module,HeaderText=font('')}
        for k,v in pairs(ObjectiveTrackerBlockMixin) do b[k]=v end
        return b
    end
    local function decorated(id) return '|cffff1a00['..info[id].difficultyLevel..(id==1 and '+' or '')..'] '..info[id].title..'|r' end
    local function module()
        local m={usedBlocks={quest={}}}
        function m:GetBlock(id)
            local b=self.usedBlocks.quest[id]
            if not b then b=block(id,self);self.usedBlocks.quest[id]=b;calls.acquired=calls.acquired+1 end
            return b
        end
        function m:UpdateSingle(id)
            calls.updates=calls.updates+1
            self:GetBlock(id):SetHeader(decorated(id))
        end
        function m:MarkDirty() error('addon requested native tracker/layout rebuild') end
        m:UpdateSingle(1);return m
    end
    QuestObjectiveTracker=not late and module() or nil
    ObjectiveTrackerFrame=frame()
    QuestScrollFrame=nil;QuestLogQuests_Update=nil
    QuestMapLogTitleButton_OnEnter=nil;QuestMapLogTitleButton_OnLeave=nil
    local function nativeEnter(pin)
        calls.nativeEnter=calls.nativeEnter+1
        GameTooltip:SetOwner(pin)
        GameTooltip:SetText(pin.blob and info[pin.id].title or decorated(pin.id))
        GameTooltip:AddLine('Elite quest type');GameTooltip:AddLine('Time left: 3:21')
        GameTooltip:AddLine('0/5 objective');GameTooltip:AddLine('Waypoint text');GameTooltip:Show()
    end
    local map=frame();map.pins={}
    function map:EnumeratePinsByTemplate(t)
        local list=self.pins[t] or {};local i=0
        return function() i=i+1;return list[i] end
    end
    function map:AcquirePin(template,id,passive)
        local p=frame();p.id=id;p.blob=template~='QuestPinTemplate'
        if not p.blob then function p:GetQuestID() return self.id end end
        p.OnMouseEnter=nativeEnter;p.UpdateTooltip=nativeEnter
        -- Match MapCanvas/QuestBlobDataProvider.xml: the map-sized blob has
        -- methods and OnUpdate, but NO mouse scripts. Only interactive marker
        -- pins receive a captured OnEnter from native MapCanvas acquisition.
        if not p.blob and not passive then p.scripts.OnEnter=nativeEnter end
        p.scripts.OnClick=function() calls.clicks=calls.clicks+1 end
        self.pins[template]=self.pins[template] or {};table.insert(self.pins[template],p)
        return p
    end
    WorldMapFrame=map
    local pin=map:AcquirePin('QuestPinTemplate',1)
    local blob=map:AcquirePin('QuestBlobPinTemplate',1)
    NoQuestHintsForeverAPI=nil;NoQuestHintsForeverLocale={};SlashCmdList={};print=function() end
    C_AddOns=nil;GetAddOnMetadata=nil
    local where={inside=false,kind='none'}
    IsInInstance=function() return where.inside,where.kind end
    local cv={};C_CVar={GetCVar=function(k) return cv[k] or '1' end,
        GetCVarInfo=function(k) return cv[k] or '1','1',false,true end,
        SetCVar=function(k,v) cv[k]=v;event('CVAR_UPDATE',k) end}
    InputUtil={IsGamepadUIEnabled=function() return false end}
    NoQuestHintsForeverAccount={}
    NoQuestHintsForeverChar={enabled=objectives,hideQuestTurnIns=turnIns,
        hideQuestLevels=true,hideTracker=hidden,onboardingComplete=true,restoreGuidanceInInstances=true}
    load('NoQuestHintsForever');load('QuestTitlePolicy',true);load('ControllerSupport');load('QuestPresentation')
    event('ADDON_LOADED','NoQuestHintsForever');event('PLAYER_LOGIN');event('LOADING_SCREEN_DISABLED');flush()
    assert(blob:GetScript('OnEnter')==nil,'presentation installed mouse entry on full-canvas quest blob')
    return {api=NoQuestHintsForeverAPI,info=info,decorated=decorated,pin=pin,blob=blob,map=map,
        flush=flush,event=event,calls=calls,where=where,combat=function(v) combat=v end,
        tooltips=tooltips,late=function() QuestObjectiveTracker=module();event('ADDON_LOADED','Blizzard_ObjectiveTracker');flush() end}
end
local function trackerCases()
    for _,late in ipairs({false,true}) do
        -- Each session reconstructs frames and SavedVariables: reload while hidden.
        local s=session(false,false,true,late)
        if late then s.late() end
        local api,m=s.api,QuestObjectiveTracker
        local function check(id) assert(not m.usedBlocks.quest[id].HeaderText.text:find('['..s.info[id].difficultyLevel..'+',1,true),'tracker native dirty update restored level') end
        api.SetTrackerHidden(false);s.flush();check(1)
        for _,setter in ipairs({api.SetQuestObjectivesHidden,api.SetQuestTurnInsHidden}) do
            for _,value in ipairs({true,false}) do
                setter(value);s.flush() -- first presentation callback has already run
                m:UpdateSingle(1);s.flush();check(1) -- later native dirty update
                assert(api.IsQuestLevelsHidden() and not api.IsQuestDifficultyHidden())
            end
        end
        local acquired=s.calls.acquired
        m:UpdateSingle(2);s.flush()
        assert(s.calls.acquired==acquired+1 and m.usedBlocks.quest[2].HeaderText.text=='|cffff1a00Second quest|r','new copied block bypassed hook')
        api.SetQuestDifficultyHidden(true);s.flush()
        m.usedBlocks.quest[1]:UpdateHighlight();s.flush()
        assert(m.usedBlocks.quest[1].HeaderText.rgba[2]==.82)
        assert(m.usedBlocks.quest[1].HeaderText.text==s.info[1].title)
        s.where.inside=true;s.where.kind='party';s.event('ZONE_CHANGED_NEW_AREA');s.flush()
        assert(api.IsQuestLevelsHidden() and api.IsQuestDifficultyHidden(),'instance policy suspended titles')
        api.SetQuestLevelsHidden(false);s.flush()
        assert(m.usedBlocks.quest[1].HeaderText.text=='[40+] '..s.info[1].title,'independent color option lost level')
        api.SetQuestDifficultyHidden(false);s.flush()
        assert(m.usedBlocks.quest[1].HeaderText.text==s.decorated(1),'native tracker text not restored')
        assert(m.usedBlocks.quest[1].HeaderText.rgba[2]==1,'native highlight color not restored')
        api.SetQuestLevelsHidden(true);s.flush()
        -- Reuse an existing block, reset from native state before SetHeader.
        local b=m.usedBlocks.quest[1];m.usedBlocks.quest[1]=nil;b.id=2;m.usedBlocks.quest[2]=b
        b:SetHeader(s.decorated(2));s.flush();assert(b.HeaderText.text=='|cffff1a00Second quest|r')
        s.combat(true);b:SetHeader(s.decorated(2));s.flush()
        assert(b.HeaderText.text==s.decorated(2),'addon wrote tracker text in combat')
        s.combat(false);s.event('PLAYER_REGEN_ENABLED');s.flush()
        assert(b.HeaderText.text=='|cffff1a00Second quest|r')
        api.SetQuestLevelsHidden(false);s.flush();assert(b.HeaderText.text==s.decorated(2))
        for _,guard in ipairs({'protected','forbidden'}) do
            api.SetQuestLevelsHidden(true);s.flush()
            b.HeaderText[guard]=true
            api.SetQuestLevelsHidden(false);s.flush()
            assert(not api.RestoreQuestPresentation(),'guarded tracker restoration forgotten')
            b.HeaderText[guard]=nil
            s.event('PLAYER_REGEN_ENABLED');s.flush()
            assert(b.HeaderText.text==s.decorated(2))
        end
        local updates=s.calls.updates;s.flush();assert(s.calls.updates==updates,'addon invoked native update')
    end
end
local function tooltipCases()
    for _,objectives in ipairs({false,true}) do for _,turnIns in ipairs({false,true}) do
        local s=session(objectives,turnIns,false)
        local api,p=s.api,s.pin
        local ownedBlob=s.map:AcquirePin('NQHQuestBlobPinTemplate',1)
        assert(ownedBlob:GetScript('OnEnter')==nil,'owned map-sized blob gained a mouse script')
        local passive=s.map:AcquirePin('QuestPinTemplate',1,true)
        assert(passive:GetScript('OnEnter')==nil,'noninteractive native marker gained a mouse script')
        -- Repeat discovery and toggle presentation: never add event handlers to
        -- either map-sized layer, including pooled/late provider initialization.
        for i=1,3 do api.RefreshQuestPresentation();s.flush() end
        assert(s.blob:GetScript('OnEnter')==nil and ownedBlob:GetScript('OnEnter')==nil)
        ownedBlob:UpdateTooltip()
        assert(GameTooltip.TextLeft1.text==s.info[1].title,'blob method adapter stopped working')
        for _,levels in ipairs({true,false}) do for _,difficulty in ipairs({false,true}) do
            api.SetQuestLevelsHidden(levels);api.SetQuestDifficultyHidden(difficulty);s.flush()
            local native=levels and s.info[1].title or '[40+] '..s.info[1].title
            local expected=difficulty and native or '|cffff1a00'..native..'|r'
            for i=1,3 do
                if i==1 then p.scripts.OnEnter(p) elseif i==2 then p:OnMouseEnter() else p:UpdateTooltip() end
                assert(GameTooltip.TextLeft1.text==expected,'native marker tooltip leaked numeric prefix or color')
                assert(table.concat(GameTooltip.lines,';')=='Elite quest type;Time left: 3:21;0/5 objective;Waypoint text','native content lost')
            end
            p.scripts.OnClick();assert(s.calls.clicks==1);s.calls.clicks=0
            -- Native blobs already use raw titles; keep objective lines untouched.
            s.blob:UpdateTooltip();assert(GameTooltip.TextLeft1.text==s.info[1].title)
            assert(#GameTooltip.lines==4)
            api.GuardQuestMapPin(p,true);api.ShowQuestMapTooltip(p)
            local owned=s.tooltips[2]
            assert(owned and owned.TextLeft1.text==native,'private tooltip policy differs from native policy')
            assert(owned.TextLeft1.rgba[2]==(difficulty and .82 or .1))
            assert(#owned.lines==1 and owned.lines[1]=='0/5 objective')
        end end
        api.SetQuestLevelsHidden(true);api.SetQuestDifficultyHidden(true);s.flush()
        p:UpdateTooltip();assert(GameTooltip.TextLeft1.text==s.info[1].title)
        -- Turning settings off while hovered restores the actual native line.
        api.SetQuestLevelsHidden(false);api.SetQuestDifficultyHidden(false);s.flush()
        assert(GameTooltip.TextLeft1.text==s.decorated(1),'native tooltip restoration lost markup')
        -- An unrelated tooltip has the same font object, but another owner.
        api.SetQuestLevelsHidden(true);api.SetQuestDifficultyHidden(true);s.flush();p:UpdateTooltip()
        GameTooltip:SetOwner({});GameTooltip:SetText('[40+] unrelated item',.3,.4,.5)
        api.SetQuestLevelsHidden(false);api.SetQuestDifficultyHidden(false);s.flush()
        assert(GameTooltip.TextLeft1.text=='[40+] unrelated item' and GameTooltip.TextLeft1.rgba[2]==.4,'unrelated tooltip changed')
        api.SetQuestLevelsHidden(true);s.flush()
        local added=s.map:AcquirePin('QuestPinTemplate',1);added.scripts.OnEnter(added)
        assert(GameTooltip.TextLeft1.text=='|cffff1a00'..s.info[1].title..'|r','late pin bypassed script hook')
        added.id=2;added:UpdateTooltip();assert(GameTooltip.TextLeft1.text=='|cffff1a00Second quest|r')
        s.combat(true);added:UpdateTooltip();assert(GameTooltip.TextLeft1.text==s.decorated(2))
        s.combat(false);s.event('PLAYER_REGEN_ENABLED');s.flush()
        assert(GameTooltip.TextLeft1.text=='|cffff1a00Second quest|r')
        GameTooltip.TextLeft1.protected=true;added:UpdateTooltip();assert(GameTooltip.TextLeft1.text==s.decorated(2))
        GameTooltip.TextLeft1.protected=nil
        local first=GameTooltip.TextLeft1
        function GameTooltip:GetName() return 'NQHTestTooltip' end
        NQHTestTooltipTextLeft1=first;GameTooltip.TextLeft1=nil
        first.text=s.decorated(2);GameTooltip.owner=added
        -- Exercise the native entry adapter after an XML-captured script path.
        local setText=GameTooltip.SetText
        GameTooltip.SetText=function(self,...) self.TextLeft1=first;setText(self,...);self.TextLeft1=nil end
        added.scripts.OnEnter(added)
        assert(first.text=='|cffff1a00Second quest|r','named native tooltip title not found')
        GameTooltip.TextLeft1=first;GameTooltip.SetText=setText;NQHTestTooltipTextLeft1=nil
        -- Blob selected questID is unrelated to the hovered quest. Duplicate or
        -- threat titles must not guess another quest or recolor foreign data.
        api.SetQuestDifficultyHidden(true);s.flush()
        s.blob.questID=2
        s.blob:UpdateTooltip();assert(first.text==s.info[1].title and first.rgba[2]==.82)
        s.info[3]={questID=3,title=s.info[1].title,difficultyLevel=99}
        local before=first.SetTextColor
        local changes=0
        first.SetTextColor=function() changes=changes+1 end
        s.blob:UpdateTooltip();assert(changes==0,'ambiguous blob title modified')
        first.SetTextColor=before;s.info[3]=nil
        C_QuestLog.IsThreatQuest=function() return true end
        first.SetTextColor=function() changes=changes+1 end
        s.blob:UpdateTooltip();assert(changes==0,'threat tooltip modified')
        first.SetTextColor=before
    end end
end
if scenario~='tooltip' then trackerCases() end
if scenario~='tracker' then tooltipCases() end
io.write('PASS: copied/pooled/late tracker methods, dirty updates after reconciliation, core map/tracker transitions, reload, native/private tooltip policy and isolation, combat and restoration\n')
