local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local MarketplaceService=game:GetService("MarketplaceService")
local RunService=game:GetService("RunService")
local HttpService=game:GetService("HttpService")
local Catalog=require(ReplicatedStorage.ChromaticCatalog)
local Profiles=require(script.Parent.ChromaticProfiles)
local Challenges=require(script.Parent.ChromaticChallenges)
local world=workspace.ChromaticWorld
local creations=world.Creations
local action=ReplicatedStorage.ChromaticAction
local event=ReplicatedStorage.ChromaticEvent
local runtime={}
local stageTargets={}
for i,stage in Catalog.Stages do
    stageTargets[i]={}
    for j in stage.targets do world:SetAttribute("Stage_"..i.."_"..j,false) end
end
local configSnapshot
if not RunService:IsStudio() then task.spawn(function()
    local ok,s=pcall(function() return game:GetService("ConfigService"):GetConfigAsync() end)
    if ok then configSnapshot=s; s.UpdateAvailable:Connect(function() pcall(function() s:Refresh() end) end) end
end) end
local function setting(key,fallback,low,high)
    local v=configSnapshot and configSnapshot:GetValue(key)
    return type(v)=="number" and math.isfinite(v) and math.clamp(v,low,high) or fallback
end
local function countStars(p) local n=0; for _,v in p.stars do if v then n+=1 end end; return n end
local function starBalance(p) return math.max(0,countStars(p)+p.bonusStars-p.starsSpent) end
local function spendStars(p,cost)
    if starBalance(p)<cost then return false end
    p.starsSpent+=cost
    return true
end
local function message(player,t) event:FireClient(player,"Toast",t) end
local function validIndex(i,max) return type(i)=="number" and i%1==0 and i>=1 and i<=max end
local function allowedColor(p,s,i)
    if not validIndex(i,#Catalog.Colors) then return false end
    local tint=Catalog.Colors[i]
    if tint.pass then return s.passes[tint.pass]==true end
    return p.palette[tostring(i)]==true
end
local function selectedColor(p,s)
    return allowedColor(p,s,p.selectedColor) and p.selectedColor or 1
end
local function creationDuration(p,s,mode,colorIndex)
    return Catalog.Duration(p.xp,p.brush,s.activeStage,mode,p.equipped,p.rebirths,s.passes,colorIndex)*setting("creationDurationMultiplier",1,.5,2)
end
local function effectiveRegen(s,stats)
    local penalty=(s.regenPenaltyUntil or 0)>workspace:GetServerTimeNow() and .5 or 1
    return stats.regen*Catalog.Stages[s.activeStage].regen*setting("inkRegenMultiplier",1,.25,3)*penalty
end
local function sync(player)
    local p,s=Profiles.Data[player],runtime[player]; if not p or not s then return end
    local stars=countStars(p)
    local stats=Catalog.Stats(p.xp,p.brush,p.equipped,p.rebirths,s.passes)
    s.ink=math.min(s.ink,stats.capacity)
    local tint=selectedColor(p,s)
    for k,v in {Coins=p.coins,XP=p.xp,Level=Catalog.Level(p.xp),Stars=stars,StarBalance=starBalance(p),Ink=math.floor(s.ink),InkMax=stats.capacity,InkRegen=math.floor(effectiveRegen(s,stats)*10)/10,BuildDuration=math.floor(creationDuration(p,s,2,tint)+.5),PaintDuration=math.floor(creationDuration(p,s,1,tint)+.5),SelectedColor=tint,Rebirths=p.rebirths,Reservoir=p.equipped.Reservoir,Resin=p.equipped.Resin,Mixer=p.equipped.Mixer,FixerReady=p.fixerReady,DiluentUses=p.diluentUses,Creations=#s.models,GalleryCapacity=Catalog.GalleryCapacity(s.passes),Stage=p.stage,ActiveStage=s.activeStage} do player:SetAttribute(k,v) end
    for _,pass in Catalog.Passes do player:SetAttribute(pass.key,s.passes[pass.key]==true) end
    local ls=player:FindFirstChild("leaderstats"); if ls then ls.Stars.Value=stars; ls.Level.Value=Catalog.Level(p.xp); ls.Rebirths.Value=p.rebirths end
    event:FireClient(player,"Profile",{palette=p.palette,selectedColor=tint,brushes=p.brushes,brush=p.brush,brushFinish=p.brushFinish,brushFinishes=p.brushFinishes,stars=p.stars,mission=p.mission,strokes=p.strokes,builds=p.builds,sold=p.sold,gallery=p.gallery,stageTargets=p.stageTargets,powerCores=p.powerCores,equipped=p.equipped,upgrades=p.upgrades,artistBag=p.artistBag,inventory=p.inventory,loot=p.loot,trials=p.trials,pickupTimes=p.pickupTimes})
end
local function earnXP(p,amount)
    local gained=math.max(1,math.floor(amount*(1+p.rebirths*Catalog.Rebirth.xpBonus)+.5))
    p.xp+=gained; p.lifetimeXP+=gained
    return gained
end
local function missions(player)
    local p=Profiles.Data[player]; local m=Catalog.Missions[p.mission]
    while m do
        local progress=m.metric=="stars" and countStars(p) or p[m.metric]
        if progress<m.target then break end
        p.coins+=m.reward; earnXP(p,m.xp); p.mission+=1; message(player,"Missão concluída: "..m.name.."  +"..m.reward.." moedas")
        m=Catalog.Missions[p.mission]
    end
end
local function characterRoot(player)
    local c=player.Character; local h=c and c:FindFirstChildOfClass("Humanoid"); return h and h.Health>0 and c:FindFirstChild("HumanoidRootPart")
end
local function applyEquipment(player)
    local p,s=Profiles.Data[player],runtime[player]
    local root=characterRoot(player)
    if not p or not s or not root then return end
    local old=player.Character:FindFirstChild("ChromaticEquipment")
    if old then old:Destroy() end
    local gear=Instance.new("Model"); gear.Name="ChromaticEquipment"
    local function piece(name,size,offset,color,material,anchor,rotation)
        anchor=anchor or root
        local part=Instance.new("Part")
        part.Name=name; part.Size=size; part.Color=color; part.Material=material
        part.CFrame=anchor.CFrame*CFrame.new(offset)*(rotation or CFrame.identity); part.CanCollide=false; part.CanTouch=false; part.CanQuery=false; part.Massless=true;part.CastShadow=false
        part.Parent=gear
        local weld=Instance.new("WeldConstraint",part); weld.Part0=anchor; weld.Part1=part
        return part
    end
    local hand=player.Character:FindFirstChild("RightHand") or player.Character:FindFirstChild("Right Arm") or root
    local base=hand==root and Vector3.new(.95,-.35,.35) or Vector3.new(0,-.35,-.18)
    local tint=Catalog.Colors[selectedColor(p,s)]
    local upright=CFrame.Angles(0,0,math.pi/2)
    local finish=Catalog.BrushFinishes[p.brushFinish] or Catalog.BrushFinishes[1]
    local scale=1+math.max(0,p.brush-4)*.18
    local handle=piece("BrushHandle",Vector3.new(1.02,.2,.2)*scale,base,finish.handle,finish.material,hand,upright);handle.Shape=Enum.PartType.Cylinder
    local ferrule=piece("BrushFerrule",Vector3.new(.32,.38,.38)*scale,base+Vector3.new(0,-.63*scale,0),finish.trim,Enum.Material.Metal,hand,upright);ferrule.Shape=Enum.PartType.Cylinder
    for i=1,finish.bands do
        local band=piece("BrushBand"..i,Vector3.new(.08,.26,.26)*scale,base+Vector3.new(0,(.42-(i-1)*.22)*scale,0),finish.trim,Enum.Material.Metal,hand,upright)
        band.Shape=Enum.PartType.Cylinder
    end
    local tip=piece("BrushTip",Vector3.new(.42,.65,.42)*scale,base+Vector3.new(0,-.98*scale,0),tint.color,tint.material or Enum.Material.SmoothPlastic,hand);tip.Shape=Enum.PartType.Ball
    local reservoir=Catalog.Upgrade("Reservoir",p.equipped.Reservoir)
    local resin=Catalog.Upgrade("Resin",p.equipped.Resin)
    local mixer=Catalog.Upgrade("Mixer",p.equipped.Mixer)
    if p.equipped.Reservoir>1 then
        piece("Reservoir",Vector3.new(.86,1.38,.48),Vector3.new(0,.15,.75),Color3.fromRGB(45,67,86),Enum.Material.SmoothPlastic)
        piece("PigmentWindow",Vector3.new(.58,.88,.12),Vector3.new(0,.15,1.04),reservoir.color,Enum.Material.Neon)
        piece("Cap",Vector3.new(.48,.19,.45),Vector3.new(0,.92,.76),reservoir.color,Enum.Material.SmoothPlastic)
    end
    if p.equipped.Resin>1 then piece("ResinCartridge",Vector3.new(.23,.75,.33),Vector3.new(.65,.1,.35),resin.color,Enum.Material.Glass) end
    if p.equipped.Mixer>1 then piece("MixerCartridge",Vector3.new(.28,.8,.38),Vector3.new(-.66,.1,.35),mixer.color,Enum.Material.SmoothPlastic) end
    if s.passes.PassBag and p.artistBag then
        local gold=Color3.fromRGB(236,184,79)
        local leather=Color3.fromRGB(78,49,112)
        piece("ArtistBag",Vector3.new(1.35,1.55,.5),Vector3.new(0,.1,1.18),leather,Enum.Material.SmoothPlastic)
        piece("BagTrim",Vector3.new(1.4,.13,.53),Vector3.new(0,.89,1.18),gold,Enum.Material.Metal)
        piece("BagPocket",Vector3.new(.88,.56,.2),Vector3.new(0,-.15,1.52),Color3.fromRGB(105,74,145),Enum.Material.SmoothPlastic)
        piece("BagClasp",Vector3.new(.2,.24,.11),Vector3.new(0,-.12,1.67),gold,Enum.Material.Metal)
        piece("PaintVialLeft",Vector3.new(.27,.65,.34),Vector3.new(-.77,.12,1.24),Color3.fromRGB(103,225,210),Enum.Material.Glass)
        piece("PaintVialRight",Vector3.new(.27,.65,.34),Vector3.new(.77,.12,1.24),Color3.fromRGB(250,139,159),Enum.Material.Glass)
    end
    gear.Parent=player.Character
end
local function updateBrushColor(player)
    local p,s=Profiles.Data[player],runtime[player]
    local gear=player.Character and player.Character:FindFirstChild("ChromaticEquipment")
    local tip=gear and gear:FindFirstChild("BrushTip")
    if not p or not s or not tip then return end
    local tint=Catalog.Colors[selectedColor(p,s)]
    tip.Color=tint.color;tip.Material=tint.material or Enum.Material.SmoothPlastic
end
local function travel(player,stageIndex)
    local p,s=Profiles.Data[player],runtime[player]
    local stage=Catalog.Stages[stageIndex]
    if not p or not s or not stage or not Catalog.CanTravel(stageIndex,p.stage,p.rebirths) then return end
    local root=characterRoot(player)
    if root and (root.Position-stage.spawn).Magnitude>300 and workspace.StreamingEnabled then
        pcall(function() player:RequestStreamAroundAsync(stage.spawn,2) end)
        if runtime[player]~=s then return end
    end
    s.activeStage=stageIndex; s.regenPenaltyUntil=nil; s.checkpoint=nil; s.checkpointIndex=0; player:SetAttribute("RouteCheckpoint",0); Challenges.Cancel(player,s)
    root=characterRoot(player)
    if root then
        root.CFrame=CFrame.new(stage.spawn)
        root.AssemblyLinearVelocity=Vector3.zero
    end
    sync(player)
    event:FireClient(player,"Travel",stage.world or "Ilhas Cromáticas")
end
local function checkStage(player)
    local p,s=Profiles.Data[player],runtime[player]
    if not p or not s or p.stage~=s.activeStage then return end
    local stage=Catalog.Stages[p.stage]
    if not stage or not Catalog.CanTravel(p.stage,p.stage,p.rebirths) then return end
    for _,id in stage.stars do if not p.stars[tostring(id)] then return end end
    if stage.requireTrial and not p.trials[tostring(p.stage)] then return end
    if stage.power and not p.powerCores[tostring(p.stage)] then return end
    if next(p.stageTargets)==nil then return end
    for j in stage.targets do
        if not stageTargets[p.stage][j] and not p.stageTargets[tostring(j)] then return end
    end
    p.stage+=1
    p.stageTargets={}
    p.coins+=stage.reward
    local stars=Catalog.StageStars(p.stage-1)
    p.bonusStars+=stars
    earnXP(p,stage.xp)
    message(player,"FASE CONCLUÍDA! +"..stage.reward.." moedas e +"..stars.." estrelas. Abra Fases para avançar.")
    sync(player)
end
local function contribute(player,mode,points,size,model,settled)
    local p,s=Profiles.Data[player],runtime[player]
    local stage=Catalog.Stages[s.activeStage]
    if not stage then return end
    local length=0
    for i=2,#points do length+=(points[i]-points[i-1]).Magnitude end
    if length<(mode==1 and 2 or 5) then return end
    local changed=false
    for j,target in stage.targets do
        if mode~=Catalog.TargetMode(stage,j) then continue end
        local recipe=stage.recipes and stage.recipes[j]
        if recipe then
            if (points[1]-target).Magnitude>5 then continue end
            if recipe.color and model:GetAttribute("ColorIndex")~=recipe.color then
                message(player,"Use a tinta "..Catalog.Colors[recipe.color].name.." neste selo.");continue
            end
            if length<recipe.minLength or (points[#points]-recipe.goal).Magnitude>5 or size<(recipe.minSize or 1) then
                message(player,"Desafio: "..recipe.label..". Ligue as marcas A e B.")
                continue
            end
            if recipe.weight then
                if not settled or not model.Parent or not model.PrimaryPart then continue end
                local part=model.PrimaryPart
                if (part.Position-target).Magnitude>7 or part.AssemblyLinearVelocity.Magnitude>8 or part.Position.Y<target.Y-.6 then
                    message(player,"A escultura precisa repousar na placa de peso.")
                    continue
                end
            end
        end
        for _,point in points do
            if (point-target).Magnitude<=6 then
                if p.stage==s.activeStage then p.stageTargets[tostring(j)]=true end
                if not stageTargets[s.activeStage][j] then
                    stageTargets[s.activeStage][j]=true
                    local key="Stage_"..s.activeStage.."_"..j
                    world:SetAttribute(key,true)
                    local marker=world.StageMarkers:FindFirstChild(key)
                    if marker then
                        marker.Color=Color3.fromRGB(102,239,154)
                        marker.BillboardGui.Label.Text="✓ Concluída"
                    end
                    local gate=world.ChallengeGates:FindFirstChild(key)
                    if gate then
                        gate.CanCollide=false; gate.CanQuery=false; gate.Transparency=.82
                        gate.Color=Color3.fromRGB(102,239,154)
                        message(player,"Portão desbloqueado para o grupo!")
                    end
                    changed=true
                end
                break
            end
        end
    end
    if changed then
        for pl,state in runtime do
            if state.activeStage==s.activeStage then checkStage(pl) end
        end
    else checkStage(player) end
end
local function isVector(v)
    return typeof(v)=="Vector3" and math.isfinite(v.X) and math.isfinite(v.Y) and math.isfinite(v.Z)
end
local function removeModel(s,model)
    local i=table.find(s.models,model); if not i then return false end
    table.remove(s.models,i); model:Destroy(); return true
end
local function reclaim(player,model)
    local s,p=runtime[player],Profiles.Data[player]; if not s or not p or not model or model.Parent~=creations or model:GetAttribute("Owner")~=player.UserId then return end
    local value=model:GetAttribute("Salvage") or 0
    if removeModel(s,model) then p.coins+=value; p.sold+=1; message(player,"Reciclado: +"..value.." moedas"); sync(player) end
end
local function segment(parent,a,b,width,height,color,mode,material)
    local d=b-a; local p=Instance.new("Part"); p.Name="StrokeSegment"; p.Size=Vector3.new(width,height,d.Magnitude+width*.65)
    p.CFrame=Catalog.StrokeFrame(a,b); p.Color=color; p.Material=material or Enum.Material.SmoothPlastic
    p.Anchored=true; p.CanCollide=mode~=1; p.CanTouch=mode==6; p.CanQuery=true
    p.CastShadow=mode~=1 and mode~=6; p.TopSurface=Enum.SurfaceType.Smooth; p.BottomSurface=Enum.SurfaceType.Smooth; p.Parent=parent
    return p
end
local bounceCooldown=setmetatable({}, {__mode="k"})
local bounceRay=RaycastParams.new()
bounceRay.FilterType=Enum.RaycastFilterType.Include
bounceRay.FilterDescendantsInstances={creations}
bounceRay.RespectCanCollide=true
local function bounce(character,part)
    local humanoid=character and character:FindFirstChildOfClass("Humanoid")
    local root=character and character:FindFirstChild("HumanoidRootPart")
    if not humanoid or humanoid.Health<=0 or not root or root.Position.Y<part.Position.Y or root.AssemblyLinearVelocity.Y>6 or (bounceCooldown[character] or 0)>os.clock() then return end
    bounceCooldown[character]=os.clock()+.8
    local velocity=root.AssemblyLinearVelocity
    root.AssemblyLinearVelocity=Vector3.new(velocity.X,72,velocity.Z)
    local player=Players:GetPlayerFromCharacter(character)
    if player then event:FireClient(player,"Bounce",part) end
end
local function build(player,mode,colorIndex,size,points,cost,restored,spatial)
    local p,s=Profiles.Data[player],runtime[player]; local color=Catalog.Colors[colorIndex].color
    local m=Instance.new("Model"); m.Name="Creation_"..HttpService:GenerateGUID(false); m:SetAttribute("Owner",player.UserId); m:SetAttribute("Mode",mode); m:SetAttribute("Salvage",restored and 0 or math.max(1,math.floor(cost*.35)))
    m:SetAttribute("ColorIndex",colorIndex); m:SetAttribute("BrushSize",size)
    if spatial then m:SetAttribute("SpatialPaint",true) end
    local duration=creationDuration(p,s,mode,colorIndex)
    if p.fixerReady then duration+=Catalog.Consumables.Fixer.duration end
    m:SetAttribute("ExpiresAt",workspace:GetServerTimeNow()+duration)
    local segments={}; local material=Catalog.Colors[colorIndex].material
    local path,width,h=Catalog.GeometryPoints(points,mode,size,spatial)
    for i=2,#path do
        local a,b=path[i-1],path[i]
        if (b-a).Magnitude>.05 then
            local part=segment(m,a,b,width,h,color,mode,material); table.insert(segments,part)
            if mode==6 then part.Touched:Connect(function(hit) bounce(hit:FindFirstAncestorOfClass("Model"),part) end) end
        end
    end
    if #segments==0 then m:Destroy(); return false end
    m.PrimaryPart=segments[1]
    if p.fixerReady then p.fixerReady=false end
    if p.diluentUses>0 then p.diluentUses-=1 end
    local warning=Instance.new("BillboardGui")
    warning.Name="ExpiryWarning"; warning.Size=UDim2.fromOffset(100,30); warning.StudsOffset=Vector3.new(0,3,0)
    warning.AlwaysOnTop=false; warning.MaxDistance=19; warning.Enabled=false; warning.Parent=m.PrimaryPart
    local label=Instance.new("TextLabel",warning)
    label.Size=UDim2.fromScale(1,1); label.BackgroundTransparency=.2; label.BackgroundColor3=Color3.fromRGB(40,32,55)
    label.TextColor3=Color3.fromRGB(255,204,100); label.Font=Enum.Font.GothamBold; label.TextScaled=true
    m.Parent=creations
    if mode==5 then
        for i=2,#segments do local w=Instance.new("WeldConstraint"); w.Part0=segments[1]; w.Part1=segments[i]; w.Parent=segments[i] end
        for _,v in segments do v.Anchored=false; v.CustomPhysicalProperties=PhysicalProperties.new(.65,.6,.05); end
        pcall(function() segments[1]:SetNetworkOwner(nil) end)
    end
    table.insert(s.models,m)
    while #s.models>24 do removeModel(s,s.models[1]) end
    s.lastStroke={mode=mode,color=colorIndex,size=size,points=points,spatial=spatial}
    if not restored then p.strokes+=1; if mode~=1 then p.builds+=1 end; earnXP(p,math.min(8,math.max(1,math.floor(cost/10)))); missions(player) end
    s.ink-=cost
    event:FireClient(player,"Created",m,mode)
    if not restored then
        local activeStage=s.activeStage
        if mode==5 and Catalog.Stages[activeStage].recipes then
            task.delay(1.1,function()
                if runtime[player]==s and s.activeStage==activeStage and m.Parent==creations then
                    contribute(player,mode,points,size,m,true); sync(player)
                end
            end)
        else contribute(player,mode,points,size,m,false) end
    end
    sync(player); return true
end
local function draw(player,payload,restored)
    local p,s=Profiles.Data[player],runtime[player]; local root=characterRoot(player)
    if not p or not s or not root or type(payload)~="table" then return end
    local mode,color,size,points=payload.mode,payload.color,payload.size,payload.points
    local spatial=mode==4 and payload.spatial==true
    local limits=Catalog.StrokeLimits
    if not validIndex(mode,#Catalog.Modes) or not allowedColor(p,s,color) or not validIndex(size,#Catalog.Sizes) or type(points)~="table" or #points<2 or #points>limits.points then return end
    if countStars(p)<Catalog.Modes[mode].stars then message(player,"Colete mais estrelas para liberar esta ferramenta."); return end
    local params=RaycastParams.new(); params.FilterType=Enum.RaycastFilterType.Include; params.FilterDescendantsInstances={world.Islands,creations}; params.RespectCanCollide=true
    for i=1,#points do
        local v=points[i]
        if not isVector(v) or (v-root.Position).Magnitude>limits.reach+1 or v.X<Catalog.MapMin.X or v.X>Catalog.MapMax.X or v.Z<Catalog.MapMin.Z or v.Z>Catalog.MapMax.Z or v.Y<Catalog.MapMin.Y or v.Y>Catalog.MapMax.Y then return end
        if i>1 then
            local delta=v-points[i-1]
            if delta.Magnitude<.05 or delta.Magnitude>limits.maxStep then return end
            if mode==4 and not spatial and math.abs(delta.Y)>Vector3.new(delta.X,0,delta.Z).Magnitude*limits.bridgeSlope+.06 then return end
        end
        if not Catalog.FreeSpan(mode) or (i==1 and not spatial) then
            local hit=workspace:Raycast(v+Vector3.new(0,3,0),Vector3.new(0,-7,0),params)
            if not hit or math.abs(hit.Position.Y-v.Y)>3.5 then return end
        elseif mode~=4 and math.abs(v.Y-points[1].Y)>1.5 then return end
    end
    if mode==4 and payload.auto==true and not restored and not spatial then
        local first,ending=points[1],points[#points]
        local islandParams=RaycastParams.new();islandParams.FilterType=Enum.RaycastFilterType.Include
        islandParams.FilterDescendantsInstances={world.Islands};islandParams.RespectCanCollide=true
        local landing=workspace:Raycast(ending+Vector3.new(0,36,0),Vector3.new(0,-76,0),islandParams)
        if landing and landing.Instance:GetAttribute("PaintSurface") and math.abs(landing.Position.Y-first.Y)<=35 and math.abs(landing.Position.Y-ending.Y)<4 then
            local adjusted=Catalog.BridgePath(points,landing.Position.Y)
            if #adjusted>=2 and (adjusted[#adjusted]-root.Position).Magnitude<=limits.reach+1 then points=adjusted end
        end
    end
    local affordable,cost,clipped=Catalog.ClipStroke(points,mode,size,s.ink,p.diluentUses>0)
    if cost==0 then message(player,"Aguarde pelo menos 4 pigmentos para criar."); return end
    if restored and clipped then message(player,"O projeto salvo precisa de mais pigmento."); return end
    if build(player,mode,color,size,affordable,cost,restored,spatial) and clipped then
        message(player,"Traço criado até o limite disponível.")
    end
end
local function refreshPass(player,pass)
    local state=runtime[player]
    if not state or pass.id<=0 then return end
    local ok,owns=pcall(MarketplaceService.UserOwnsGamePassAsync,MarketplaceService,player.UserId,pass.id)
    if ok and runtime[player]==state then
        state.passes[pass.key]=owns
        if pass.key=="PassBag" then applyEquipment(player) end
        updateBrushColor(player)
        sync(player)
    end
end
local function addPlayer(player)
    if not Profiles.Load(player) then player:Kick("Não foi possível carregar seu ateliê. Tente novamente."); return end
    if player.Parent~=Players then Profiles.Release(player); return end
    local p=Profiles.Data[player]; local ls=Instance.new("Folder",player); ls.Name="leaderstats"
    for _,n in {"Stars","Level","Rebirths"} do local v=Instance.new("IntValue",ls); v.Name=n end
    runtime[player]={ink=Catalog.Stats(p.xp,p.brush,p.equipped,p.rebirths).capacity,models={},passes={},last=0,drawLast=0,activeStage=Catalog.Checkpoint(p.stage,p.rebirths),lastTravel=0,checkpointIndex=0,harvested={}}
    local function spawnAtCheckpoint(character)
        local root=character:WaitForChild("HumanoidRootPart",10)
        local state=runtime[player]
        if root and state then root.CFrame=CFrame.new(state.checkpoint or Catalog.Stages[state.activeStage].spawn); applyEquipment(player) end
    end
    player.CharacterAdded:Connect(spawnAtCheckpoint)
    if player.Character then task.spawn(spawnAtCheckpoint,player.Character) end
    sync(player)
    for _,pass in Catalog.Passes do task.spawn(refreshPass,player,pass) end
end
Players.PlayerAdded:Connect(addPlayer); for _,pl in Players:GetPlayers() do task.spawn(addPlayer,pl) end
Players.PlayerRemoving:Connect(function(player)
    local s=runtime[player]; runtime[player]=nil; if s then for _,m in s.models do m:Destroy() end end; Profiles.Release(player)
end)
game:BindToClose(function() for _,pl in Players:GetPlayers() do task.spawn(Profiles.Release,pl) end; local untilTime=os.clock()+25; while next(Profiles.Data) and os.clock()<untilTime do task.wait(.1) end end)
task.spawn(function() while task.wait(60) do for pl in runtime do task.spawn(function() if not Profiles.Save(pl,false) and pl.Parent==Players then message(pl,"Salvamento temporariamente indisponível.") end end) end end end)
task.spawn(function() while task.wait(.25) do
    local stars
    for player,s in runtime do
        local p=Profiles.Data[player]; if not p then continue end
        local stats=Catalog.Stats(p.xp,p.brush,p.equipped,p.rebirths,s.passes); s.ink=math.min(stats.capacity,s.ink+effectiveRegen(s,stats)*.25); player:SetAttribute("Ink",math.floor(s.ink))
        if s.regenPenaltyUntil and s.regenPenaltyUntil<=workspace:GetServerTimeNow() then
            s.regenPenaltyUntil=nil;player:SetAttribute("InkRegen",math.floor(effectiveRegen(s,stats)*10)/10)
        end
        local removed=false
        local now=workspace:GetServerTimeNow()
        for i=#s.models,1,-1 do
            local m=s.models[i]
            local remaining=(m:GetAttribute("ExpiresAt") or now)-now
            if not m.Parent or not m.PrimaryPart or m.PrimaryPart.Position.Y< -45 or remaining<=0 then
                removeModel(s,m); removed=true
            elseif remaining<=8 then
                local warning=m.PrimaryPart:FindFirstChild("ExpiryWarning")
                if not m:GetAttribute("Fading") then
                    m:SetAttribute("Fading",true)
                    for _,part in m:GetChildren() do
                        if part:IsA("BasePart") then part.Transparency=math.max(part.Transparency,.22) end
                    end
                end
                if warning then
                    warning.Enabled=true
                    local text=math.ceil(remaining).."s"
                    if warning.TextLabel.Text~=text then warning.TextLabel.Text=text end
                end
            end
        end
        if removed then player:SetAttribute("Creations",#s.models) end
        local root=characterRoot(player)
        if not root then continue end
        Challenges.UpdatePlayer(player,p,s,root)
        local stage=Catalog.Stages[s.activeStage]
        if stage.route then
            for i,platform in stage.route do
                local checkpoint=platform.checkpoint or platform.pos
                if i>s.checkpointIndex and (root.Position-checkpoint).Magnitude<=6 then
                    s.checkpointIndex=i
                    s.checkpoint=checkpoint+Vector3.new(0,4,0)
                    player:SetAttribute("RouteCheckpoint",i)
                    message(player,"Checkpoint "..i.."/"..#stage.route.." ativado!")
                end
            end
        end
        local checkpoint=s.checkpoint or stage.spawn
        local fallY=stage.route and stage.spawn.Y-24 or -30
        if root.Position.Y<fallY then root.CFrame=CFrame.new(checkpoint); root.AssemblyLinearVelocity=Vector3.zero end
        local below=workspace:Raycast(root.Position,Vector3.new(0,-4.8,0),bounceRay)
        if below and below.Instance.Parent:IsA("Model") and below.Instance.Parent:GetAttribute("Mode")==6 then bounce(player.Character,below.Instance) end
        stars=stars or world.Stars:GetChildren()
        for _,star in stars do
            if (root.Position-star.Position).Magnitude>=5.2 then continue end
            local key=tostring(star:GetAttribute("StarId") or tonumber(star.Name:match("%d+$")))
            if p.stars[key] then continue end
            local requiredRebirth=star:GetAttribute("RequiredRebirth")
            local requiredStage=star:GetAttribute("RequiredStage")
            if (requiredRebirth and p.rebirths<requiredRebirth) or (requiredStage and p.stage<requiredStage) then continue end
            p.stars[key]=true; p.coins+=45; earnXP(p,25); missions(player); sync(player); message(player,"Estrela encontrada! +45 moedas"); event:FireClient(player,"Star",star); checkStage(player)
        end
    end
end end)
action.OnServerEvent:Connect(function(player,kind,arg)
    local p,s=Profiles.Data[player],runtime[player]; if not p or not s or type(kind)~="string" then return end
    if os.clock()-s.last<.08 then return end; s.last=os.clock()
    if kind=="sync" then sync(player)
    elseif kind=="draw" then if os.clock()-s.drawLast<.45 then return end; s.drawLast=os.clock(); draw(player,arg,false)
    elseif kind=="stageTravel" and validIndex(arg,#Catalog.Stages) then
        if os.clock()-s.lastTravel>=4 and Catalog.CanTravel(arg,p.stage,p.rebirths) then s.lastTravel=os.clock(); travel(player,arg)
        else message(player,"Conclua a fase e obtenha os renascimentos exigidos.") end
    elseif kind=="rebirth" then
        local level,stage=Catalog.RebirthRequirement(p.rebirths)
        if arg~=p.rebirths or p.rebirths>=Catalog.Rebirth.maximum then return end
        if Catalog.Level(p.xp)<level or p.stage<stage then message(player,"Renascimento exige nível "..level.." e fase "..(stage-1).." concluída."); return end
        p.rebirths+=1
        p.lifetimeXP=math.max(p.lifetimeXP,p.xp); p.xp=0
        s.ink=math.min(s.ink,Catalog.Stats(p.xp,p.brush,p.equipped,p.rebirths,s.passes).capacity)
        sync(player); message(player,"RENASCIMENTO "..p.rebirths.."! Bônus permanentes conquistados.")
        task.spawn(Profiles.Save,player,false)
    elseif kind=="undo" then local m=s.models[#s.models]; if m then removeModel(s,m); sync(player) end
    elseif kind=="erase" or kind=="sell" then
        if typeof(arg)~="Instance" or not arg:IsA("Model") or arg.Parent~=creations or arg:GetAttribute("Owner")~=player.UserId then return end
        local root=characterRoot(player); if not root or not arg.PrimaryPart or (root.Position-arg.PrimaryPart.Position).Magnitude>40 then return end
        if kind=="sell" then reclaim(player,arg) else removeModel(s,arg); sync(player) end
    elseif kind=="selectColor" and validIndex(arg,#Catalog.Colors) then
        if not allowedColor(p,s,arg) then return end
        p.selectedColor=arg;updateBrushColor(player);sync(player)
    elseif kind=="buyColor" and validIndex(arg,#Catalog.Colors) then
        local tint=Catalog.Colors[arg]
        if tint.pass or not tint.price then return end
        if p.palette[tostring(arg)] then p.selectedColor=arg;updateBrushColor(player);sync(player);return end
        if not Catalog.CanUnlockColor(arg,Catalog.Level(p.xp),p.rebirths) then message(player,"Complete os requisitos desta tinta.");return end
        if p.coins<tint.price then message(player,"Moedas insuficientes.");return end
        p.coins-=tint.price;p.palette[tostring(arg)]=true;p.selectedColor=arg
        updateBrushColor(player);sync(player);message(player,"Nova tinta equipada: "..tint.name)
    elseif kind=="sellColor" and validIndex(arg,#Catalog.Colors) then
        local refund=Catalog.ColorRefund(arg)
        if refund<=0 or not p.palette[tostring(arg)] then return end
        p.palette[tostring(arg)]=nil;p.coins+=refund
        if p.selectedColor==arg then p.selectedColor=1 end
        updateBrushColor(player);sync(player);message(player,"Tinta revendida por "..refund.." moedas.")
    elseif kind=="upgrade" and type(arg)=="table" and type(arg.category)=="string" then
        local options=Catalog.Upgrades[arg.category]
        if not options or not validIndex(arg.index,#options) then return end
        local item=options[arg.index]
        local owned=p.upgrades[arg.category]
        local key=tostring(arg.index)
        if not owned[key] then
            if Catalog.Level(p.xp)<item.level or p.rebirths<(item.rebirth or 0) then message(player,"Requer nível "..item.level.." e "..(item.rebirth or 0).." renascimentos."); return end
            if not spendStars(p,item.starCost) then message(player,"Estrelas insuficientes. Conclua circuitos para ganhar mais."); return end
            owned[key]=true
        end
        p.equipped[arg.category]=arg.index
        applyEquipment(player); sync(player); message(player,item.name.." equipado")
    elseif kind=="brush" and validIndex(arg,#Catalog.Brushes) then local b=Catalog.Brushes[arg]; if not p.brushes[tostring(arg)] then if Catalog.Level(p.xp)<b.level or p.rebirths<(b.rebirth or 0) then message(player,"Este pincel exige renascimento "..(b.rebirth or 0)..".");return end; if not spendStars(p,b.starCost) then message(player,"Estrelas insuficientes. Conclua circuitos para ganhar mais."); return end; p.brushes[tostring(arg)]=true end; p.brush=arg; applyEquipment(player); sync(player)
    elseif kind=="brushFinish" and validIndex(arg,#Catalog.BrushFinishes) then
        local finish=Catalog.BrushFinishes[arg]
        local key=tostring(arg)
        if not p.brushFinishes[key] then
            if p.stage<finish.stage then message(player,"Desbloqueie a fase "..finish.stage.." para comprar este acabamento."); return end
            if p.coins<finish.price then message(player,"Moedas insuficientes."); return end
            p.coins-=finish.price
            p.brushFinishes[key]=true
        end
        p.brushFinish=arg
        applyEquipment(player);sync(player);message(player,finish.name.." equipado.")
    elseif kind=="buyConsumable" and type(arg)=="string" then
        local item=Catalog.Consumables[arg]
        if not item then return end
        if p.coins<item.price then message(player,"Moedas insuficientes."); return end
        p.coins-=item.price; p.inventory[arg]=(p.inventory[arg] or 0)+1
        sync(player); message(player,item.name.." guardado na mochila.")
    elseif kind=="useConsumable" and type(arg)=="string" then
        local item=Catalog.Consumables[arg]
        if not item or (p.inventory[arg] or 0)<1 then return end
        if arg=="Fixer" then
            if p.fixerReady then message(player,"Já há um fixador preparado."); return end
            p.fixerReady=true
        elseif arg=="Diluent" then
            if p.diluentUses>0 then message(player,"Ainda há criações com diluente."); return end
            p.diluentUses=item.uses
        elseif arg=="Refill" then
            local max=Catalog.Stats(p.xp,p.brush,p.equipped,p.rebirths,s.passes).capacity
            if s.ink>=max then message(player,"Seu pigmento já está cheio."); return end
            s.ink=math.min(max,s.ink+item.amount)
        end
        p.inventory[arg]-=1; sync(player); message(player,item.name.." utilizado.")
    elseif kind=="sellLoot" and type(arg)=="string" then
        local item=Catalog.Loot[arg]; local amount=p.loot[arg] or 0
        if not item or amount<=0 then return end
        p.coins+=amount*item.value; p.loot[arg]=0
        sync(player); message(player,"Materiais vendidos: +"..(amount*item.value).." moedas")
    elseif kind=="toggleBag" and s.passes.PassBag then
        p.artistBag=not p.artistBag; applyEquipment(player); sync(player)
    elseif kind=="saveArt" then
        local stroke=s.lastStroke
        if not stroke then return end
        if #p.gallery>=Catalog.GalleryCapacity(s.passes) then message(player,"Galeria cheia. Libere um espaço ou expanda na loja."); return end
        local points={}; local origin=stroke.points[1]; for _,v in stroke.points do local d=v-origin; table.insert(points,{d.X,d.Y,d.Z}) end
        table.insert(p.gallery,{mode=stroke.mode,color=stroke.color,size=stroke.size,points=points,spatial=stroke.spatial==true}); sync(player); message(player,"Criação guardada na galeria.")
    elseif kind=="placeArt" and validIndex(arg,#p.gallery) then
        local r=p.gallery[arg]; local root=characterRoot(player); if not root then return end
        local origin=root.Position+root.CFrame.LookVector*8-Vector3.new(0,3,0); local points={}
        for _,v in r.points do table.insert(points,origin+Vector3.new(v[1],v[2],v[3])) end
        draw(player,{mode=r.mode,color=r.color,size=r.size,points=points,spatial=r.spatial==true},true)
    elseif kind=="deleteArt" and validIndex(arg,#p.gallery) then table.remove(p.gallery,arg); sync(player)
    end
end)
Challenges.Start(runtime,Profiles,sync,earnXP,characterRoot,message,event,checkStage)
for _,core in world.PowerCores:GetChildren() do
    local anchor=core:FindFirstChild("CoreAnchor")
    local prompt=anchor and anchor:FindFirstChildOfClass("ProximityPrompt")
    if not prompt then continue end
    prompt.Triggered:Connect(function(player)
        local p,s=Profiles.Data[player],runtime[player]
        local root=characterRoot(player)
        local index=core:GetAttribute("Stage")
        if not p or not s or not root or s.activeStage~=index or (root.Position-anchor.Position).Magnitude>12 then return end
        local requirement=Catalog.Stages[index].power
        local key=tostring(index)
        if p.stage>index or p.powerCores[key] then message(player,"Núcleo já estabilizado.");return end
        if p.stage~=index or not Catalog.CanTravel(index,p.stage,p.rebirths) then return end
        local metrics=Catalog.PowerStats(Catalog.Stats(p.xp,p.brush,p.equipped,p.rebirths,s.passes),selectedColor(p,s))
        if not Catalog.MeetsPower(requirement,metrics) then
            message(player,"Núcleo exige: "..Catalog.PowerText(requirement)..". Melhore no Ateliê.");return
        end
        if s.ink<requirement.charge then message(player,"Recarregue "..requirement.charge.." pigmentos para estabilizar.");return end
        s.ink-=requirement.charge
        p.powerCores[key]=true
        sync(player);message(player,"NÚCLEO ESTABILIZADO!");checkStage(player)
        task.spawn(Profiles.Save,player,false)
    end)
end
for _,portal in world.WorldTravelPortals:GetChildren() do
    local anchor=portal:FindFirstChild("PortalAnchor")
    local prompt=anchor and anchor:FindFirstChildOfClass("ProximityPrompt")
    if prompt then prompt.Triggered:Connect(function(player)
        local root=characterRoot(player)
        if runtime[player] and root and (root.Position-anchor.Position).Magnitude<=12 then event:FireClient(player,"WorldTravel") end
    end) end
end
for _,node in world.PigmentNodes:GetChildren() do
    node.Prompt.Triggered:Connect(function(player)
        local p,s=Profiles.Data[player],runtime[player]
        local root=characterRoot(player)
        local stage=node:GetAttribute("Stage")
        if not p or not s or not root or (root.Position-node.Position).Magnitude>10 or not Catalog.CanTravel(stage,p.stage,p.rebirths) then return end
        local now=os.clock()
        if (s.harvested[node] or 0)>now then message(player,"Cristal se regenerando. Explore outro."); return end
        s.harvested[node]=now+45
        local mixer=Catalog.Upgrade("Mixer",p.equipped.Mixer)
        local reward=earnXP(p,12+stage*2+mixer.harvest)
        p.coins+=5+stage
        s.ink=math.min(Catalog.Stats(p.xp,p.brush,p.equipped,p.rebirths,s.passes).capacity,s.ink+10+mixer.harvest)
        sync(player); message(player,"Cristal destilado: +"..reward.." XP e pigmento")
    end)
end
world.Props.Recycler.RecyclePrompt.Triggered:Connect(function(player) local s=runtime[player]; local root=characterRoot(player); if s and root and (root.Position-world.Props.Recycler.Position).Magnitude<=15 then reclaim(player,s.models[#s.models]) end end)
MarketplaceService.ProcessReceipt=function(info)
    local player=Players:GetPlayerByUserId(info.PlayerId); if not player then return Enum.ProductPurchaseDecision.NotProcessedYet end
    for _,product in Catalog.Products do if product.id>0 and product.id==info.ProductId then if Profiles.Receipt(player,tostring(info.PurchaseId),product.amount or {inventory=product.inventory,stars=product.stars}) then sync(player); return Enum.ProductPurchaseDecision.PurchaseGranted end; break end end
    return Enum.ProductPurchaseDecision.NotProcessedYet
end
MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player,id,bought)
    if not bought then return end
    for _,pass in Catalog.Passes do
        if pass.id==id then task.spawn(refreshPass,player,pass); break end
    end
end)
