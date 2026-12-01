-- Model the Forever 1.60.1 native tooltip -> pin event -> journal rebuild chain.
-- Exercise the real core, owned markers, private tooltips and presentation module.
-- Sample immediately after callbacks, BEFORE After(0): no rendered frame may leak.
local function session(objectivesHidden, turnInsHidden)
    local combat,levelHide,colorHide=false,true,false
    local pending,events,tooltipFrames={}, {}, {}
    local counters={rebuild=0,enter=0,leave=0,glow=0,click=0,trackerWrites=0}
    local info={
        [1]={questID=1,title='Quest [31] title',difficultyLevel=31},
        [2]={questID=2,title='Another quest',difficultyLevel=32},
    }
    local function font(text)
        local f={text=text,rgba={0,1,0,1}}
        function f:GetText()return self.text end
        function f:SetText(value)assert(not combat,'addon presentation write in combat');self.text=value end
        function f:GetTextColor()return unpack(self.rgba)end
        function f:SetTextColor(...)assert(not combat,'addon color write in combat');self.rgba={...}end
        return f
    end
    local function row(id)
        local b={questID=id,info=info[id],Text=font(''),TagText=font('Elite'),scripts={}}
        function b:HookScript(e,fn)
            local previous=self.scripts[e]
            self.scripts[e]=function(...)if previous then previous(...)end;fn(...)end
        end
        return b
    end
    local first,second=row(1),row(2)
    local rows={first,second}
    QuestScrollFrame={titleFramePool={EnumerateActive=function()
        local i=0;return function()i=i+1;return rows[i]end
    end}}
    -- Native writes are modeled directly; addon writes go through checked methods.
    QuestLogQuests_Update=function()
        counters.rebuild=counters.rebuild+1
        for _,b in ipairs(rows)do
            local entry=info[b.questID];b.info=entry
            b.Text.text='[31] ['..entry.difficultyLevel..'+] '..entry.title
            b.Text.rgba={0,1,0,1};b.TagText.rgba={0,1,0,1}
        end
        return 'native result'
    end
    QuestMapLogTitleButton_OnEnter=function(b)b.Text.rgba={1,.4,0,1};b.TagText.rgba={1,.4,0,1}end
    QuestMapLogTitleButton_OnLeave=function(b)b.Text.rgba={0,1,0,1};b.TagText.rgba={0,1,0,1}end
    for _,b in ipairs(rows)do
        b.scripts.OnEnter=QuestMapLogTitleButton_OnEnter
        b.scripts.OnLeave=QuestMapLogTitleButton_OnLeave
    end
    hooksecurefunc=function(owner,name,fn)
        if type(owner)=='string'then
            local original=_G[owner];local after=name
            _G[owner]=function(...)local value=original(...);after(...);return value end
        else
            local original=owner[name];owner[name]=function(...)local value=original(...);fn(...);return value end
        end
    end
    InCombatLockdown=function()return combat end
    C_Timer={After=function(_,fn)pending[#pending+1]=fn end}
    CreateFrame=function(kind)
        local f={events={},scripts={},shown=true}
        function f:RegisterEvent(e)self.events[e]=true end
        function f:SetScript(e,fn)self.scripts[e]=fn end
        function f:HookScript(e,fn)self.scripts[e]=fn end
        function f:IsShown()return self.shown end
        function f:Show()self.shown=true end
        function f:Hide()self.shown=false end
        function f:SetOwner(owner)self.owner=owner end
        function f:GetOwner()return self.owner end
        function f:SetText(text)self.text=text end
        function f:AddLine()end
        if kind=='GameTooltip'then tooltipFrames[#tooltipFrames+1]=f end
        events[#events+1]=f;return f
    end
    local function event(e,...)
        for _,f in ipairs(events)do if f.events[e]then f.scripts.OnEvent(f,e,...)end end
    end
    local function flush()
        local n=0;while #pending>0 do n=n+1;assert(n<30);local p=pending;pending={};for _,fn in ipairs(p)do fn()end end
    end
    UIParent={};GameTooltip=CreateFrame('GameTooltip')
    InputUtil={IsGamepadUIEnabled=function()return false end}
    NORMAL_FONT_COLOR={r=1,g=.82,b=0}
    C_QuestLog={GetTitleForQuestID=function(id)return info[id].title end,
        GetQuestDifficultyLevel=function(id)return info[id].difficultyLevel end,
        ReadyForTurnIn=function(id)return id==2 end,
        GetQuestsOnMap=function()return {{questID=1,x=.2,y=.3},{questID=2,x=.6,y=.7}}end}
    GetQuestsOnMapCached=function()error('shared map cache populated')end
    QuestCache={Get=function()error('shared QuestCache populated')end}
    local tracked=0
    C_SuperTrack={GetSuperTrackedQuestID=function()return tracked end,
        SetSuperTrackedQuestID=function(id)tracked=id end}
    C_CVar={GetCVar=function()return '1'end,SetCVar=function()end}
    ObjectiveTrackerFrame=nil;QuestObjectiveTracker={usedBlocks={quest={}}};ObjectiveTrackerBlockMixin=nil
    local trackerFont=font('[31+] '..info[1].title)
    local writeText,writeColor=trackerFont.SetText,trackerFont.SetTextColor
    function trackerFont:SetText(value)counters.trackerWrites=counters.trackerWrites+1;writeText(self,value)end
    function trackerFont:SetTextColor(...)counters.trackerWrites=counters.trackerWrites+1;writeColor(self,...)end
    QuestObjectiveTracker.usedBlocks.quest[1]={id=1,HeaderText=trackerFont}
    QuestMapFrame=nil;QuestLogPopupDetailFrame=nil;Menu=nil;SlashCmdList={};print=function()end
    C_AddOns=nil;GetAddOnMetadata=nil
    NoQuestHintsForeverChar={enabled=objectivesHidden,hideQuestTurnIns=turnInsHidden,
        hideQuestLevels=true,onboardingComplete=true,revealedQuests={[1]=true,[2]=true}}
    NoQuestHintsForeverAccount={};NoQuestHintsForeverAPI=nil;NoQuestHintsForeverLocale={}
    NQHQuestBlobPinMixin={};QuestBlobPinMixin=nil
    local map=CreateFrame('Frame');map.pins={}
    function map:GetMapID()return 9 end
    function map:AddDataProvider(p)p:OnAdded(self)end
    function map:AcquirePin()
        local p={Display={ClearAllPoints=function()end,SetPoint=function()end},scripts={}}
        function p:SetQuestID(id)self.id=id end
        function p:GetQuestID()return self.id end
        function p:UseFrameLevelType()end
        function p:SetSelected()end
        function p:SetStyle()end
        function p:UpdateButtonStyle()end
        function p:EvaluateManagedHighlight()end
        function p:SetPosition()end
        function p:SetScript(e,fn)self.scripts[e]=fn end
        self.pins[#self.pins+1]=p;return p
    end
    WorldMapFrame=map
    MapCanvasDataProviderMixin={OnAdded=function(self,m)self.map=m end,GetMap=function(self)return self.map end}
    QuestDataProviderMixin={GetMap=MapCanvasDataProviderMixin.GetMap,RemoveAllData=function()map.pins={}end}
    POIButtonUtil={Style={QuestComplete='?',QuestInProgress='...'}}
    CreateFromMixins=function(proto)local t={};for k,v in pairs(proto)do t[k]=v end;return t end
    assert(loadfile('NoQuestHintsForever/NoQuestHintsForever.lua'))()
    local api=NoQuestHintsForeverAPI
    assert(loadfile('NoQuestHintsForever/QuestTitlePolicy.lua'))()
    assert(loadfile('NoQuestHintsForever/ControllerSupport.lua'))()
    assert(loadfile('NoQuestHintsForever/QuestHints.lua'))()
    assert(loadfile('NoQuestHintsForever/QuestMarkers.lua'))()
    assert(loadfile('NoQuestHintsForever/QuestTitlePolicy.lua'))()
    assert(loadfile('NoQuestHintsForever/QuestPresentation.lua'))()
    event('ADDON_LOADED','NoQuestHintsForever');event('PLAYER_LOGIN');flush()
    local function check()
        for _,b in ipairs(rows)do
            local raw=info[b.questID]
            local expected='[31] '..(levelHide and '' or '['..raw.difficultyLevel..'+] ')..raw.title
            assert(b.Text.text==expected,'quest title leaked a level before deferred refresh')
            assert(b.Text.rgba[2]==(colorHide and .82 or 1),'difficulty setting not applied synchronously')
        end
    end
    local function nativePin(id)
        local p={questID=id}
        function p:OnMouseEnter()
            counters.enter=counters.enter+1;counters.glow=counters.glow+1
            GameTooltip:SetOwner(self);GameTooltip:SetText(info[id].title)
            -- QuestLogScrollFrameMixin:OnMapCanvasPinEnter, not just a queued event.
            QuestLogQuests_Update()
        end
        function p:OnMouseLeave()counters.leave=counters.leave+1;QuestLogQuests_Update()end
        function p:OnClick()counters.click=counters.click+1;tracked=id end
        p.UpdateTooltip=p.OnMouseEnter
        return p
    end
    return {api=api,rows=rows,info=info,map=map,nativePin=nativePin,check=check,event=event,flush=flush,counters=counters,
        combat=function(v)combat=v end,
        preferences=function(l,c)
            levelHide,colorHide=l,c;api.SetQuestLevelsHidden(l);api.SetQuestDifficultyHidden(c);flush()
        end}
end
for _,mode in ipairs({{false,false},{true,false},{false,true},{true,true}})do
    local s=session(unpack(mode))
    for _,flags in ipairs({{true,false},{false,true},{true,true},{false,false}})do
        s.preferences(unpack(flags))
        local beforeTracker=s.counters.trackerWrites
        local beforeRebuild=s.counters.rebuild
        assert(QuestLogQuests_Update()=='native result')
        assert(s.counters.rebuild==beforeRebuild+1,'presentation requested an extra journal rebuild')
        assert(s.counters.trackerWrites==beforeTracker,'journal post-hook synchronously changed tracker')
        s.check() -- the old deferred contract fails HERE, before a timer is flushed
        local a,b=s.nativePin(1),s.nativePin(2)
        for i=1,20 do
            a:OnMouseEnter();s.check()
            for tick=1,4 do GameTooltip:GetOwner():UpdateTooltip();s.check()end
            a:OnMouseLeave();s.check();b:OnMouseEnter();s.check();b:OnMouseLeave();s.check()
        end
        a:OnClick();assert(s.counters.click>0 and s.counters.glow>0,'native interaction removed')
        if mode[1]or mode[2]then
            assert(#s.map.pins==2)
            local before=s.counters.rebuild
            for i=1,20 do for _,p in ipairs(s.map.pins)do p.scripts.OnEnter(p);s.check();p.scripts.OnLeave(p);s.check()end end
            assert(s.counters.rebuild==before,'owned hover rebuilt journal')
        end
        -- Captured XML hover and fresh native updates must keep the same settings.
        s.rows[1].scripts.OnEnter(s.rows[1])
        assert(s.rows[1].Text.rgba[2]==(flags[2]and .82 or .4))
        s.rows[1].scripts.OnLeave(s.rows[1]);s.check()
        -- Rebind a pooled row to another ID without restoring the old title.
        s.rows[1].questID=2;QuestLogQuests_Update();s.check()
        s.rows[1].questID=1;QuestLogQuests_Update();s.check()
        s.flush()
    end
    -- Preserve the existing no-addon-writes combat contract, then reconcile.
    s.preferences(true,true);s.combat(true)
    QuestLogQuests_Update();s.flush()
    assert(s.rows[1].Text.text:find('[31+]',1,true))
    s.combat(false);s.event('PLAYER_REGEN_ENABLED');s.flush();s.check()
    s.combat(true);s.api.SetQuestLevelsHidden(false);s.api.SetQuestDifficultyHidden(false);s.flush()
    assert(not s.api.RestoreQuestPresentation())
    s.combat(false);s.event('PLAYER_REGEN_ENABLED');s.flush()
    assert(s.api.RestoreQuestPresentation())
    QuestLogQuests_Update();assert(s.rows[1].Text.text=='[31] [31+] Quest [31] title')
    assert(s.info[1].title=='Quest [31] title','native quest metadata changed')
end
io.write('PASS: native/owned pin hover and stationary tooltip ticks, pre-timer presentation, four map modes, pooling and combat restoration\n')
