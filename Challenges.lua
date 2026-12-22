local RunService=game:GetService("RunService")
local Catalog=require(game.ReplicatedStorage.ChromaticCatalog)
local world=workspace.ChromaticWorld
local Challenges={}
local context
local hazards,pickups,trials={},{},{}
local warningColor=Color3.fromRGB(255,203,91)
local dangerColor=Color3.fromRGB(255,91,102)
local calmColor=Color3.fromRGB(95,171,200)
local function time()
    return workspace:GetServerTimeNow()
end
function Challenges.Cancel(player,state)
    state.trial=nil
    player:SetAttribute("TrialActive",false)
    player:SetAttribute("TrialRemaining",0)
    player:SetAttribute("TrialProgress",0)
    player:SetAttribute("TrialTotal",0)
end
local function animate(h,now)
    local part,kind,origin=h.part,h.kind,h.origin
    local t=now*h.speed+h.phase
    local active=true
    if kind=="Sweep" or kind=="Wind" then
        part.CFrame=CFrame.new(origin+Vector3.new(math.sin(t)*h.span,0,0))
    elseif kind=="Spinner" then
        part.CFrame=CFrame.new(origin)*CFrame.Angles(0,t,0)
    elseif kind=="Orbit" then
        part.CFrame=CFrame.new(origin+Vector3.new(math.cos(t)*h.span,0,math.sin(t)*h.span))
    elseif kind=="Tide" then
        -- A sweeping cross-current pauses visibly before reversing.
        local cycle=(t*.19)%1
        active=cycle>=.18 and cycle<.82
        part.Position=origin+Vector3.new(0,0,math.sin((cycle-.5)*math.pi)*h.span)
        part.Transparency=active and .12 or .65
        part.Color=active and Color3.fromRGB(90,225,236) or warningColor
    elseif kind=="Gravity" then
        -- The anomaly follows a figure eight, dipping to player height twice per cycle.
        local height=2.1+math.cos(t*2)*2
        part.Position=origin+Vector3.new(math.sin(t)*h.span*.8,height,math.sin(t*2)*h.span*.65)
        active=height<2.9
        part.Transparency=active and .08 or .45
        part.Color=active and Color3.fromRGB(197,118,255) or Color3.fromRGB(123,118,207)
    elseif kind=="Ember" then
        -- A fixed vent warns before launching a short vertical column.
        local cycle=(t*.20)%1
        active=cycle>=.52 and cycle<.76
        part.Size=Vector3.new(5,active and 8 or .35,5)
        part.Position=origin+Vector3.new(0,active and 3.7 or -.12,0)
        part.Color=active and Color3.fromRGB(255,135,46) or cycle>=.28 and warningColor or Color3.fromRGB(126,68,53)
        part.Transparency=active and .08 or .48
    elseif kind=="Spore" then
        local cycle=(t*.17)%1
        active=cycle>.38 and cycle<.78
        part.Size=Vector3.new(active and 8 or 3,active and 4 or 2,active and 8 or 3)
        part.Color=active and Color3.fromRGB(134,241,110) or Color3.fromRGB(103,132,121)
        part.Transparency=active and .32 or .68
    elseif kind=="MirrorBeam" then
        local cycle=(t*.18)%1
        active=cycle>.25 and cycle<.82
        part.CFrame=CFrame.new(origin)*CFrame.Angles(0,t*.6,0)
        part.Color=active and Color3.fromRGB(255,228,116) or warningColor
        part.Transparency=active and .08 or .68
    elseif kind=="Chrono" then
        local cycle=(t*.18)%1
        active=cycle>.35 and cycle<.78
        part.Position=origin+Vector3.new(math.sin(t)*h.span*.65,0,math.cos(t)*h.span*.65)
        part.Color=active and Color3.fromRGB(255,108,210) or Color3.fromRGB(101,133,236)
        part.Transparency=active and .08 or .65
    elseif kind=="Pulse" then
        local cycle=(t*.24)%1
        active=cycle>=.5 and cycle<.8
        part.Color=active and dangerColor or cycle>=.3 and cycle<.5 and warningColor or calmColor
        part.Transparency=active and .04 or .55
    elseif kind=="Drop" then
        local cycle=(t*.20)%1
        local height
        if cycle<.38 then height=10
        elseif cycle<.54 then height=10*(.54-cycle)/.16
        elseif cycle<.72 then height=0
        else height=10*(cycle-.72)/.28 end
        active=cycle>=.38 and cycle<.72
        part.Position=origin+Vector3.new(0,height,0)
        part.Color=active and dangerColor or warningColor
    end
    if h.warning then
        h.warning.Color=active and dangerColor or warningColor
        h.warning.Transparency=active and .15 or .6
    end
    h.active=active
    if part:GetAttribute("Active")~=active then part:SetAttribute("Active",active) end
end
local function checkHazards(player,p,s,root,now)
    if now<(s.hazardNext or 0) then return end
    for _,h in hazards[s.activeStage] or {} do
        if not h.active then continue end
        local relative=h.part.CFrame:PointToObjectSpace(root.Position)
        local half=h.part.Size/2
        local vertical=h.kind=="Pulse" and 5 or half.Y+2.5
        if math.abs(relative.X)>half.X+1.05 or math.abs(relative.Z)>half.Z+1.05 or math.abs(relative.Y)>vertical then continue end
        s.hazardNext=now+2
        local penalty=8+math.floor(s.activeStage*1.35)
        s.ink=math.max(0,s.ink-penalty)
        if s.trial then s.trial.deadline-=h.kind=="Chrono" and 8 or 3 end
        if h.kind=="Spore" then
            s.regenPenaltyUntil=now+8
            context.sync(player);context.message(player,"Esporos! Regeneração reduzida por 8 segundos.");return
        end
        if h.kind=="Pulse" or h.kind=="Drop" or h.kind=="Ember" then
            root.CFrame=CFrame.new(s.checkpoint or Catalog.Stages[s.activeStage].spawn)
            root.AssemblyLinearVelocity=Vector3.zero
        else
            local direction=Vector3.new(root.Position.X-h.part.Position.X,0,root.Position.Z-h.part.Position.Z)
            direction=direction.Magnitude>.1 and direction.Unit or Vector3.new(1,0,0)
            local force=h.kind=="Wind" and 27 or h.kind=="Tide" and 22 or 18
            local lift=h.kind=="Gravity" and 24 or 9
            local impulse=direction*force+Vector3.new(0,lift,0)
            root.AssemblyLinearVelocity=impulse
            context.event:FireClient(player,"HazardPush",impulse)
        end
        context.sync(player)
        context.message(player,"Armadilha! -"..penalty.." pigmentos")
        return
    end
end
local function checkPickups(player,p,s,root)
    local now=math.floor(workspace:GetServerTimeNow())
    for _,node in pickups[s.activeStage] or {} do
        if (root.Position-node.Position).Magnitude>4.3 or (p.pickupTimes[node.Name] or 0)>now then continue end
        local kind,key,amount=node:GetAttribute("Kind"),node:GetAttribute("Key"),node:GetAttribute("Amount")
        p.pickupTimes[node.Name]=now+75
        if kind=="Coin" then
            p.coins+=amount
            context.message(player,"+"..amount.." moedas coletadas")
        elseif kind=="Loot" then
            p.loot[key]=(p.loot[key] or 0)+amount
            context.message(player,Catalog.Loot[key].name.." coletado")
        elseif kind=="Consumable" then
            p.inventory[key]=(p.inventory[key] or 0)+amount
            context.message(player,Catalog.Consumables[key].name.." coletado")
        end
        context.sync(player)
        context.event:FireClient(player,"Pickup",node,p.pickupTimes[node.Name])
    end
end
local function checkTrial(player,p,s,root,now)
    local trial=s.trial
    if not trial then return end
    if trial.stage~=s.activeStage or now>=trial.deadline then
        Challenges.Cancel(player,s);context.message(player,"Tempo esgotado! Recomece no circuito.");return
    end
    player:SetAttribute("TrialRemaining",math.ceil(trial.deadline-now))
    local nodes=trials[trial.stage].nodes
    local target=nodes[trial.next]
    if target and (root.Position-target.Position).Magnitude<=5.5 then
        trial.next+=1
        player:SetAttribute("TrialProgress",trial.next-1)
        if trial.next<=#nodes then
            context.message(player,"Checkpoint cronometrado "..(trial.next-1).."/"..#nodes);return
        end
        local elapsed=math.max(1,math.ceil(now-trial.started))
        local key=tostring(trial.stage)
        local stars=Catalog.TrialStars(trial.stage)
        p.bonusStars+=stars
        local prior=p.trials[key]
        if not prior or elapsed<prior then p.trials[key]=elapsed end
        if not prior then
            local reward=Catalog.TrialReward(trial.stage)
            p.coins+=reward;context.earnXP(p,30+trial.stage*8)
            context.message(player,"CIRCUITO CONCLUÍDO em "..elapsed.."s! +"..reward.." moedas e +"..stars.." estrelas")
        else context.message(player,"Circuito concluído em "..elapsed.."s • recorde "..p.trials[key].."s • +"..stars.." estrelas") end
        Challenges.Cancel(player,s);context.sync(player);context.checkStage(player)
    end
end
function Challenges.UpdatePlayer(player,p,s,root)
    if not context then return end
    local now=time()
    checkHazards(player,p,s,root,now)
    checkPickups(player,p,s,root)
    checkTrial(player,p,s,root,now)
end
function Challenges.Start(runtime,profiles,sync,earnXP,rootFor,message,event,checkStage)
    context={runtime=runtime,profiles=profiles,sync=sync,earnXP=earnXP,rootFor=rootFor,message=message,event=event,checkStage=checkStage}
    for i=1,#Catalog.Stages do
        hazards[i]={};pickups[i]={}
        local hazardGroup=world.WorldHazards:FindFirstChild(tostring(i))
        for _,part in hazardGroup:GetChildren() do
            local kind=part:GetAttribute("Kind")
            if not kind then continue end
            local warning
            for _,candidate in hazardGroup:GetChildren() do
                if candidate:GetAttribute("WarningFor")==part.Name then warning=candidate;break end
            end
            table.insert(hazards[i],{part=part,kind=kind,origin=part:GetAttribute("Origin"),speed=part:GetAttribute("Speed"),span=part:GetAttribute("Span"),phase=part:GetAttribute("Phase"),warning=warning,active=false})
        end
        pickups[i]=world.WorldPickups[tostring(i)]:GetChildren()
        local circuit=world.WorldTrials[tostring(i)]
        local nodes={}
        for _,node in circuit:GetChildren() do local index=tonumber(node.Name);if index then nodes[index]=node end end
        trials[i]={nodes=nodes,start=circuit.Start}
        circuit.Start.Prompt.Triggered:Connect(function(player)
            local p,s=profiles.Data[player],runtime[player]
            local root=rootFor(player)
            if not p or not s or not root or s.activeStage~=i or not Catalog.CanTravel(i,p.stage,p.rebirths) or (root.Position-circuit.Start.Position).Magnitude>10 then return end
            if s.trial then message(player,"Você já iniciou um circuito.");return end
            local now=time()
            s.trial={stage=i,started=now,deadline=now+Catalog.TrialDuration(i),next=1}
            player:SetAttribute("TrialActive",true);player:SetAttribute("TrialRemaining",Catalog.TrialDuration(i))
            player:SetAttribute("TrialProgress",0);player:SetAttribute("TrialTotal",#nodes)
            message(player,"Circuito iniciado! Siga os marcadores em ordem para ganhar "..Catalog.TrialStars(i).." estrelas.")
        end)
    end
    local elapsed=0
    RunService.Heartbeat:Connect(function(dt)
        elapsed+=dt
        if elapsed<.10 then return end
        elapsed=0;local now=time()
        local visibleStages={}
        for player,state in runtime do
            visibleStages[state.activeStage]=true
            local root=rootFor(player)
            if root then
                for i,stage in Catalog.Stages do
                    if (root.Position-stage.center).Magnitude<170 then visibleStages[i]=true end
                end
            end
        end
        for stage in visibleStages do
            for _,h in hazards[stage] or {} do animate(h,now) end
        end
    end)
end
return Challenges
