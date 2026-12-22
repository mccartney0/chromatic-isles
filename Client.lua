local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local UserInputService=game:GetService("UserInputService")
local GuiService=game:GetService("GuiService")
local RunService=game:GetService("RunService")
local MarketplaceService=game:GetService("MarketplaceService")
local TweenService=game:GetService("TweenService")
local player=Players.LocalPlayer
local C=require(ReplicatedStorage:WaitForChild("ChromaticCatalog"))
local remote=ReplicatedStorage:WaitForChild("ChromaticAction")
local event=ReplicatedStorage:WaitForChild("ChromaticEvent")
local world=workspace:WaitForChild("ChromaticWorld")
local pickupFolder=world:WaitForChild("WorldPickups")
local ui=player:WaitForChild("PlayerGui"):WaitForChild("ChromaticHUD")
-- ViewportFrame.CurrentCamera is local to the rendering client.
for _,viewport in ui:GetDescendants() do
    if viewport:IsA("ViewportFrame") then
        local camera=viewport:FindFirstChildOfClass("Camera") or Instance.new("Camera",viewport)
        camera.Name="IconCamera"
        camera.FieldOfView=25
        camera.CFrame=CFrame.lookAt(Vector3.new(3.1,2.1,5.1),Vector3.zero)
        viewport.CurrentCamera=camera
    end
end
local stats=ui.Stats; local tools=ui.Tools; local panel=ui.Panel; local content=panel.Content
local profile={palette={['1']=true,['2']=true,['3']=true,['4']=true},brushes={['1']=true},brush=1,stars={},mission=1,strokes=0,builds=0,sold=0,gallery={},stageTargets={},inventory={},loot={},trials={},pickupTimes={},equipped={Reservoir=1,Resin=1,Mixer=1},upgrades={Reservoir={["1"]=true},Resin={["1"]=true},Mixer={["1"]=true}}}
local mode,color,size=1,1,1
local drawEnabled=true
local erase=false
local points=nil
local preview=Instance.new("Folder",workspace); preview.Name="LocalStrokePreview"
local bg=Color3.fromRGB(28,32,52); local card=Color3.fromRGB(45,51,76); local white=Color3.fromRGB(250,246,255); local lime=Color3.fromRGB(129,235,198); local muted=Color3.fromRGB(192,200,224)
local function round(o,r) local c=Instance.new("UICorner",o); c.CornerRadius=UDim.new(0,r or 9) end
local function button(parent,name,text,callback)
    local b=Instance.new("TextButton"); b.Name=name; b.Text=text; b.Size=UDim2.new(1,0,0,42); b.BackgroundColor3=card; b.TextColor3=white; b.BorderSizePixel=0; b.Font=Enum.Font.GothamBold; b.TextSize=13; b.TextWrapped=true; round(b); b.Parent=parent; b.Activated:Connect(callback); return b
end
local function countStars() return player:GetAttribute("Stars") or 0 end
local function unlocked(i) return countStars()>=C.Modes[i].stars end
local function available(i)
    local color=C.Colors[i]
    if color.pass then return player:GetAttribute(color.pass)==true end
    return profile.palette[tostring(i)]==true
end
local function ownedPasses()
    local owned={}
    for _,pass in C.Passes do owned[pass.key]=player:GetAttribute(pass.key)==true end
    return owned
end
local function send(kind,arg) remote:FireServer(kind,arg) end
local messageId=0
local function toast(text)
    messageId+=1; local id=messageId; ui.Toast.Text=text; ui.Toast.Visible=true; task.delay(3.5,function() if id==messageId then ui.Toast.Visible=false end end)
end
local function clearPreview() preview:ClearAllChildren() end
local function stopStroke() points=nil; clearPreview() end
local modeButtons={}
local function refresh()
    stats.Balance.Text=tostring(player:GetAttribute("Coins") or 0)
    stats.Stars.Text=string.format("%d / 65",countStars())
    stats.Level.Text=string.format("NV. %d • R%d",player:GetAttribute("Level") or 1,player:GetAttribute("Rebirths") or 0)
    local ink=player:GetAttribute("Ink") or 0; local cap=player:GetAttribute("InkMax") or 100
    stats.Ink.Text=string.format("Pigmento   %d / %d",ink,cap); stats.Bar.Fill.Size=UDim2.fromScale(math.clamp(ink/cap,0,1),1)
    local stageNumber=player:GetAttribute("Stage") or 1
    local activeStage=player:GetAttribute("ActiveStage") or 1
    local active=C.Stages[activeStage]
    ui.StageCard.NameLabel.Text=active and active.name or "Explore as ilhas"
    local stage=C.Stages[stageNumber]
    if stage then
        local done=0
        for j in stage.targets do
            if world:GetAttribute("Stage_"..stageNumber.."_"..j) or (profile.stageTargets or {})[tostring(j)] then done+=1 end
        end
        if (player:GetAttribute("Rebirths") or 0)<(stage.rebirth or 0) then
            stats.Mission.Text="Renascimento "..stage.rebirth.." libera o próximo mundo"
        else stats.Mission.Text=string.format("FASE %d/%d  •  Marcas %d/%d",stageNumber,#C.Stages,done,#stage.targets) end
    else stats.Mission.Text="Campanha concluída! Explore e ajude." end
    for i,b in modeButtons do
        local selected=mode==i and not erase
        b.BackgroundColor3=selected and C.Colors[color].color:Lerp(bg,.62) or card
        b.Outline.Color=selected and C.Colors[color].color or Color3.fromRGB(186,167,255)
        b.Outline.Transparency=selected and .05 or .85
        b.NameLabel.TextColor3=unlocked(i) and white or muted
        b.Lock.Text=unlocked(i) and "" or C.Modes[i].stars.."★"
        b.ToolIcon.ImageTransparency=unlocked(i) and 0 or .42
        b.Key.Visible=UserInputService.PreferredInput==Enum.PreferredInput.KeyboardAndMouse
    end
    tools.Controls.Color.Text="Cor: "..C.Colors[color].name; tools.Controls.Color.BackgroundColor3=C.Colors[color].color:Lerp(bg,.55)
    tools.Controls:FindFirstChild("Size").Text="Pincel: "..({"P","M","G"})[size]; tools.Controls.Draw.Text=drawEnabled and "Pintar: ON" or "Explorar"
    tools.Controls.Draw.BackgroundColor3=drawEnabled and Color3.fromRGB(59,97,91) or card
    tools.Controls.Erase.Text=erase and "Borracha ON" or "Borracha"
    tools.Controls.Erase.BackgroundColor3=erase and Color3.fromRGB(113,61,85) or card
    local trial=ui.Trial
    local trialActive=player:GetAttribute("TrialActive")==true
    trial.Visible=trialActive
    if trialActive then
        local remaining=player:GetAttribute("TrialRemaining") or 0
        trial.Time.Text=remaining.."s"
        trial.Time.TextColor3=remaining<=10 and Color3.fromRGB(255,135,150) or white
        trial.Progress.Text=string.format("%d/%d marcas",player:GetAttribute("TrialProgress") or 0,player:GetAttribute("TrialTotal") or 0)
        trial.Bar.Fill.Size=UDim2.fromScale(math.clamp(remaining/C.TrialDuration(activeStage),0,1),1)
    end
    if not points then
        local buffs=player:GetAttribute("FixerReady") and " • Fixador pronto" or ""
        local uses=player:GetAttribute("DiluentUses") or 0
        if uses>0 then buffs..=" • Diluente "..uses end
        ui.Hint.Text=(erase and "Toque na sua criação para apagar" or (drawEnabled and C.Modes[mode].description or "Modo exploração • ative Pintar para criar"))..buffs
        ui.Hint.TextColor3=white
    end
end
local function choose(i)
    if not unlocked(i) then toast(C.Modes[i].description.." • requer "..C.Modes[i].stars.." estrelas."); return end
    stopStroke(); mode=i; erase=false; drawEnabled=true; refresh()
end
for i=1,#C.Modes do local b=tools.Modes:FindFirstChild("Mode"..i); modeButtons[i]=b; b.Activated:Connect(function() choose(i) end) end
tools.Controls.Color.Activated:Connect(function() for _=1,#C.Colors do color=color%#C.Colors+1; if available(color) then break end end; refresh() end)
tools.Controls:FindFirstChild("Size").Activated:Connect(function() size=size%#C.Sizes+1; refresh() end)
tools.Controls.Draw.Activated:Connect(function() stopStroke(); drawEnabled=not drawEnabled; refresh() end)
tools.Controls.Erase.Activated:Connect(function() stopStroke(); erase=not erase; drawEnabled=true; refresh() end)
tools.Controls.Undo.Activated:Connect(function() send("undo") end)
local current=nil
local compact=false
local menuOpen=false
local rebirthConfirm=0
local function clearRows() for _,v in content:GetChildren() do if v:IsA("GuiObject") then v:Destroy() end end end
local function row(text,detail,callback,colorValue,buttonText)
    local f=Instance.new("Frame"); f.Name="Item"; f.Size=UDim2.new(1,-8,0,0); f.AutomaticSize=Enum.AutomaticSize.Y
    f.BackgroundColor3=card; f.BorderSizePixel=0; round(f); f.Parent=content
    local padding=Instance.new("UIPadding",f);padding.PaddingLeft=UDim.new(0,13);padding.PaddingRight=UDim.new(0,13);padding.PaddingTop=UDim.new(0,9);padding.PaddingBottom=UDim.new(0,9)
    local list=Instance.new("UIListLayout",f);list.SortOrder=Enum.SortOrder.LayoutOrder;list.Padding=UDim.new(0,5)
    local l=Instance.new("TextLabel",f); l.LayoutOrder=1;l.Text=text;l.Font=Enum.Font.GothamBold;l.TextSize=15;l.TextColor3=colorValue or white;l.BackgroundTransparency=1;l.TextXAlignment=Enum.TextXAlignment.Left;l.TextWrapped=true;l.Size=UDim2.new(1,0,0,19);l.AutomaticSize=Enum.AutomaticSize.Y
    local d=Instance.new("TextLabel",f); d.LayoutOrder=2;d.Text=detail;d.TextSize=13;d.Font=Enum.Font.Gotham;d.TextColor3=muted;d.BackgroundTransparency=1;d.TextWrapped=true;d.TextXAlignment=Enum.TextXAlignment.Left;d.TextYAlignment=Enum.TextYAlignment.Top;d.Size=UDim2.new(1,0,0,17);d.AutomaticSize=Enum.AutomaticSize.Y
    if callback then local b=button(f,"Action",buttonText or "Selecionar",callback);b.LayoutOrder=3;b.Size=UDim2.new(1,0,0,34);b.BackgroundColor3=bg;b.Selectable=true;return b end
end
local function updatePrice(b,id,infoType)
    if id<=0 then return end
    task.spawn(function()
        local ok,info=pcall(function() return MarketplaceService:GetProductInfoAsync(id,infoType) end)
        if ok and b.Parent then b.Text=info.IsForSale and tostring(info.PriceInRobux).." Robux" or "Indisponível"; b.Active=info.IsForSale end
    end)
end
local function open(name)
    stopStroke(); current=name; panel.Visible=true; panel.Title.Text=name; clearRows()
    if compact then menuOpen=false; ui.Navigation.Visible=false end
    if UserInputService.PreferredInput==Enum.PreferredInput.Gamepad then GuiService.SelectedObject=panel.Close end
    if name=="Ateliê" then
        row("Evolução do artista",string.format("%d pigmentos • %.1f/s • estruturas %ds",player:GetAttribute("InkMax") or 100,player:GetAttribute("InkRegen") or 8,player:GetAttribute("BuildDuration") or 55))
        if player:GetAttribute("PassBag") then row("Mochila Artista","Visual cosmético permanente",function() send("toggleBag") end,lime,profile.artistBag and "Retirar mochila" or "Equipar mochila") end
        row("Nível aumenta o poder","A cada nível: +3 pigmentos, +0,15/s e +1s de duração, até o nível 25.")
        for i,b in C.Brushes do row(b.name,string.format("Nv. %d • %d pigmentos • +%ds duração • %d moedas",b.level,C.Stats(player:GetAttribute("XP") or 0,i,profile.equipped,player:GetAttribute("Rebirths") or 0,ownedPasses()).capacity,C.Stats(player:GetAttribute("XP") or 0,i,profile.equipped,player:GetAttribute("Rebirths") or 0,ownedPasses()).durationBonus,b.price),function() send("brush",i) end,lime,profile.brush==i and "Equipado" or profile.brushes[tostring(i)] and "Equipar" or "Comprar") end
        for i,v in C.Colors do row(v.name,v.pass and C.PassByKey(v.pass).name or (v.price.." moedas"),function() if available(i) then color=i; refresh(); panel.Visible=false; current=nil elseif not v.pass then send("buyColor",i) else toast("Disponível na loja Premium") end end,v.color,available(i) and "Usar tinta" or "Desbloquear") end
    elseif name=="Melhorias" then
        row("Equipamentos permanentes","Combine reservatório, resina e misturador com o seu pincel.",nil,lime)
        for _,category in {"Reservoir","Resin","Mixer"} do
            local heading=category=="Reservoir" and "Reservatórios • capacidade" or category=="Resin" and "Resinas • duração" or "Misturadores • recarga e destilação"
            row(heading,category=="Mixer" and "Explore cristais de pigmento para destilar e ganhar XP." or "Equipamento físico visível no personagem.",nil,lime)
            for i,item in C.Upgrades[category] do
                local equipped=profile.equipped[category]==i
                local owned=profile.upgrades[category][tostring(i)]
                local detail=category=="Reservoir" and "+"..item.capacity.." pigmentos" or category=="Resin" and "+"..item.duration.."s de duração" or "+"..item.regen.." pigmentos/s • +"..item.harvest.." destilação"
                row(item.name,string.format("%s • Nv. %d • R%d • %d moedas",detail,item.level,item.rebirth or 0,item.price),function()
                    send("upgrade",{category=category,index=i})
                end,item.color,equipped and "Equipado" or owned and "Equipar" or "Comprar")
            end
        end
    elseif name=="Renasc." then
        panel.Title.Text="Renascimento"
        local count=player:GetAttribute("Rebirths") or 0
        local requiredLevel,requiredStage=C.RebirthRequirement(count)
        local eligible=count<C.Rebirth.maximum and (player:GetAttribute("Level") or 1)>=requiredLevel and (player:GetAttribute("Stage") or 1)>=requiredStage
        row("Renascimentos: "..count,string.format("Bônus permanente: +%d pigmentos • +%ds • +%d%% XP",count*C.Rebirth.capacity,count*C.Rebirth.duration,math.floor(count*C.Rebirth.xpBonus*100+.5)),nil,lime)
        row("Renascimento cromático","Recomece no nível 1. Moedas, fases, estrelas e equipamentos continuam com você.")
        if count<C.Rebirth.maximum then
            row("Próximo renascimento",string.format("Nível %d e fase %d concluída. +10 pigmentos, +2s, +0,25/s e +10%% XP.",requiredLevel,requiredStage-1),eligible and function()
                if os.clock()<rebirthConfirm then rebirthConfirm=0; send("rebirth",count)
                else rebirthConfirm=os.clock()+8; toast("Confirme novamente para reiniciar apenas o XP.") end
            end or nil,eligible and lime or muted,eligible and "RENASCER • CONFIRMAR" or "Bloqueado")
        else row("Mestre cromático","Você atingiu os dez renascimentos disponíveis.",nil,lime) end
        row("Mar de Vidro","Renascimento 1 • fases 9 e 10")
        row("Forja de Âmbar","Renascimento 2 • fases 11 e 12")
        row("Nebulosa de Tinta","Renascimento 3 • fases 13 e 14")
        row("Cordilheira dos Ventos","Renascimento 4 • fases 15 e 16")
        row("Coroa Celestial","Renascimento 5 • fases 17 e 18")
    elseif name=="Mochila" then
        row("Consumíveis de pintura","Use os itens coletados ou compre unidades com suas moedas.",nil,lime)
        for _,key in {"Fixer","Refill","Diluent"} do
            local item=C.Consumables[key];local amount=profile.inventory[key] or 0
            row(item.name.." • "..amount.." un.",item.description,amount>0 and function() send("useConsumable",key) end or nil,item.color,"Usar")
            row("Comprar "..item.name,item.price.." moedas",function() send("buyConsumable",key) end,white,"Comprar 1")
        end
        row("Materiais coletados","Venda materiais encontrados nas fases por moedas.",nil,lime)
        for _,key in {"PrismDust","AmberFragment","SkyRelic"} do
            local item=C.Loot[key];local amount=profile.loot[key] or 0
            row(item.name.." • "..amount.." un.",string.format("%d moedas/unidade • total %d",item.value,item.value*amount),amount>0 and function()send("sellLoot",key)end or nil,item.color,"Vender todos")
        end
        row("Kits de Robux","Kits de conteúdo fixo disponíveis na Loja.")
    elseif name=="Galeria" then
        row("Guardar último desenho",string.format("%d/%d projetos persistentes. Recrie a forma em outro local.",#profile.gallery,player:GetAttribute("GalleryCapacity") or 12),function() send("saveArt") end,lime,"Guardar")
        for i,r in profile.gallery do local m=C.Modes[r.mode]; row(m.name.." • "..C.Colors[r.color].name,"Recria à sua frente com pigmento. Use em área livre.",function() send("placeArt",i); panel.Visible=false; current=nil end,white,"Recriar desenho "..i); row("Remover projeto "..i,"Libera espaço na coleção.",function() send("deleteArt",i) end,muted,"Excluir projeto") end
        row("Reciclagem","Recicle a última criação no ateliê para receber moedas.")
    elseif name=="Fases" then
        local stageNumber=player:GetAttribute("Stage") or 1
        local activeStage=player:GetAttribute("ActiveStage") or 1
        local rebirths=player:GetAttribute("Rebirths") or 0
        local previousWorld=nil
        for i,stage in C.Stages do
            local region=stage.world or "Ilhas Cromáticas"
            if region~=previousWorld then
                row(region,(stage.rebirth or 0)>0 and "Requer renascimento "..stage.rebirth or "Mundo inicial",nil,lime)
                previousWorld=region
            end
            local done,stars=0,0
            for j in stage.targets do
                if world:GetAttribute("Stage_"..i.."_"..j) or (i==stageNumber and (profile.stageTargets or {})[tostring(j)]) then done+=1 end
            end
            for _,id in stage.stars do if profile.stars[tostring(id)] then stars+=1 end end
            local canTravel=C.CanTravel(i,stageNumber,rebirths)
            local status=rebirths<(stage.rebirth or 0) and "Requer R"..stage.rebirth or i<stageNumber and "Concluída" or i==stageNumber and "Disponível" or "Bloqueada"
            row(string.format("%d  •  %s",i,stage.name),string.format("%s • %d/%d marcas • %d/%d estrelas",status,done,#stage.targets,stars,#stage.stars),canTravel and function() send("stageTravel",i); panel.Visible=false; current=nil end or nil,canTravel and lime or muted,i==activeStage and "Voltar ao checkpoint" or "Viajar para fase")
            if i==stageNumber then
                local names={}
                for _,kind in C.HazardPatterns[i] do table.insert(names,C.HazardNames[kind]) end
                if #names>0 then row("Armadilhas",table.concat(names," • ")..". Desvie para preservar pigmento.",nil,Color3.fromRGB(255,171,111)) end
                local best=profile.trials[tostring(i)]
                row("Circuito cronometrado",string.format("Limite %ds • prêmio %d moedas • recorde %s",C.TrialDuration(i),C.TrialReward(i),best and best.."s" or "—"),nil,lime)
                row(stage.description,"Ajude com uma marca, recolha suas estrelas e conclua com o grupo. +"..stage.reward.." moedas.")
                if stage.recipes then
                    for j,recipe in stage.recipes do
                        row(C.Modes[C.TargetMode(stage,j)].name.." "..j.." • "..recipe.label,string.format("Ligue A a B • traço mínimo %dm%s",recipe.minLength,recipe.minSize and " • pincel M/G" or ""),nil,world:GetAttribute("Stage_"..i.."_"..j) and lime or muted)
                    end
                end
            end
        end
        row("Estruturas temporárias",string.format("Estruturas %ds • tinta %ds • aviso nos últimos 8s.",player:GetAttribute("BuildDuration") or 55,player:GetAttribute("PaintDuration") or 24))
        for i,m in C.Missions do local progress=m.metric=="stars" and countStars() or profile[m.metric] or 0; row(m.name,string.format("Missão bônus %d/%d • +%d moedas",math.min(progress,m.target),m.target,m.reward),nil,i<profile.mission and lime or white) end
    elseif name=="Guia" then
        row("Como construir","Selecione uma ferramenta e arraste a partir de uma superfície. Você pode continuar a partir da última construção.",nil,lime)
        for i,m in C.Modes do
            row(m.name,m.description..(m.stars>0 and (" • requer "..m.stars.." estrelas") or " • disponível desde o início"),nil,unlocked(i) and white or muted)
        end
        row("Corra por moedas","Aproxime-se do relógio de cada fase e inicie o circuito. Passe pelas marcas na ordem antes do tempo acabar.",nil,lime)
        local active=player:GetAttribute("ActiveStage") or 1
        row("Circuito desta fase",string.format("%ds • %d moedas e XP na primeira vitória. Recorde: %s",C.TrialDuration(active),C.TrialReward(active),profile.trials[tostring(active)] and profile.trials[tostring(active)].."s" or "—"))
        row("Construções temporárias","Aumente capacidade, duração e recarga com nível, equipamentos e consumíveis.")
    elseif name=="Missões" then
        for i,m in C.Missions do local progress=m.metric=="stars" and countStars() or profile[m.metric] or 0; row(m.name,string.format("%s  %d/%d  •  +%d moedas",i<profile.mission and "Concluída" or "Desafio",math.min(progress,m.target),m.target,m.reward),nil,i<profile.mission and lime or white) end
        for i,m in C.Modes do row(m.name,"Desbloqueio com "..m.stars.." estrelas • "..m.description,nil,unlocked(i) and lime or muted) end
    elseif name=="Loja" then
        for _,p in C.Products do
            local b=row(p.name,p.description or "Pacote fixo de moedas",function() if p.id>0 then MarketplaceService:PromptProductPurchase(player,p.id) else toast("Disponível após configuração da loja Roblox") end end,lime,p.price.." Robux")
            updatePrice(b,p.id,Enum.InfoType.Product)
        end
        for _,pass in C.Passes do
            local owned=player:GetAttribute(pass.key)
            local b=row(pass.name,pass.description,function()
                if pass.id>0 and not player:GetAttribute(pass.key) then MarketplaceService:PromptGamePassPurchase(player,pass.id) end
            end,Color3.fromRGB(255,204,96),owned and "Já possui" or pass.price.." Robux")
            if not owned then updatePrice(b,pass.id,Enum.InfoType.GamePass) end
        end
    end
end
panel.Close.Activated:Connect(function() current=nil; panel.Visible=false; if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(panel) then GuiService.SelectedObject=nil end end)
panel:GetPropertyChangedSignal("Visible"):Connect(function()
    tools.Visible=not panel.Visible
    ui.Hint.Visible=not panel.Visible
    stats.Visible=not panel.Visible
    ui.StageCard.Visible=not panel.Visible and (not compact or not menuOpen)
    ui.MenuToggle.Visible=compact and not panel.Visible
end)
for _,b in ui.Navigation:GetChildren() do if b:IsA("TextButton") then b.Activated:Connect(function() if panel.Visible and current==b.Text then panel.Visible=false; current=nil else open(b.Text) end end) end end
local function ray(screenPos)
    local camera=workspace.CurrentCamera; local cast=camera:ScreenPointToRay(screenPos.X,screenPos.Y)
    local params=RaycastParams.new(); params.FilterType=Enum.RaycastFilterType.Include
    params.FilterDescendantsInstances={world.Islands,world.Creations}; params.RespectCanCollide=not erase
    local hit=workspace:Raycast(cast.Origin,cast.Direction*240,params)
    if C.FreeSpan(mode) and points and #points>0 then
        local y=points[1].Y
        if hit and hit.Normal.Y>.3 and math.abs(hit.Position.Y-y)<15 then
            return Vector3.new(hit.Position.X,y,hit.Position.Z),hit
        end
        if math.abs(cast.Direction.Y)>.01 then
            local t=(y-cast.Origin.Y)/cast.Direction.Y
            if t>0 then return cast.Origin+cast.Direction*t,hit end
        end
        return nil,hit
    end
    return hit and hit.Position,hit
end
local function drawPreview()
    clearPreview()
    local affordable,cost,clipped=C.ClipStroke(points,mode,size,player:GetAttribute("Ink") or 0,(player:GetAttribute("DiluentUses") or 0)>0)
    local width=C.StrokeWidth(mode,size)
    local run=0
    for i=2,#affordable do
        local a,b=affordable[i-1],affordable[i]
        local length=(b-a).Magnitude
        if mode==3 then
            a+=Vector3.new(0,math.min(run*.23,12)+.4,0)
            b+=Vector3.new(0,math.min((run+length)*.23,12)+.4,0)
        elseif mode==4 then
            a+=Vector3.new(0,.23,0); b+=Vector3.new(0,.23,0)
        else
            a+=Vector3.new(0,.25,0); b+=Vector3.new(0,.25,0)
        end
        local part=Instance.new("Part"); part.Name="Preview"
        part.Size=Vector3.new(width,.15,(b-a).Magnitude+width*.55)
        part.CFrame=CFrame.lookAt((a+b)/2,(a+b)/2+(b-a))
        part.Color=C.Colors[color].color; part.Transparency=.25; part.Material=Enum.Material.Neon
        part.CanCollide=false; part.CanQuery=false; part.CanTouch=false; part.Anchored=true; part.Parent=preview
        run+=length
    end
    if cost>0 then
        ui.Hint.Text=string.format("PIGMENTO DO TRAÇO  %d%s",cost,clipped and " • limite atingido" or "")
    end
end
local function addPoint(pos,final)
    local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if not root or #points>=25 then return end
    local delta=pos-root.Position
    if delta.Magnitude>75 then
        if not C.FreeSpan(mode) or #points==0 then return end
        local y=points[1].Y
        local horizontal=Vector3.new(delta.X,0,delta.Z)
        local radius=math.sqrt(math.max(0,75^2-(root.Position.Y-y)^2))
        pos=Vector3.new(root.Position.X,y,root.Position.Z)+horizontal.Unit*radius
    end
    local last=points[#points]
    if not last then table.insert(points,pos); return end
    local distance=(pos-last).Magnitude
    if distance<(final and .4 or 4) then return end
    if not C.FreeSpan(mode) and distance>14 then return end
    if not C.FreeSpan(mode) then
        table.insert(points,pos)
        drawPreview()
        return
    end
    local count=math.min(25-#points,math.max(1,math.ceil(distance/5)))
    for index=1,count do
        table.insert(points,last:Lerp(pos,math.min(1,index*5/distance)))
    end
    drawPreview()
end
local activeInput=nil
UserInputService.InputBegan:Connect(function(input,processed)
    if processed or panel.Visible then return end
    local k=input.KeyCode
    if k.Value>=Enum.KeyCode.One.Value and k.Value<=Enum.KeyCode.Six.Value then choose(k.Value-Enum.KeyCode.One.Value+1); return end
    if k==Enum.KeyCode.Z then send("undo"); return elseif k==Enum.KeyCode.X then erase=not erase; refresh(); return end
    if not drawEnabled or (input.UserInputType~=Enum.UserInputType.MouseButton1 and input.UserInputType~=Enum.UserInputType.Touch) then return end
    local at=Vector2.new(input.Position.X,input.Position.Y); local pos,hit=ray(at)
    if erase then if hit then local m=hit.Instance:FindFirstAncestorOfClass("Model"); if m and m.Parent==world.Creations then send("erase",m) end end; return end
    if not pos then return end
    stopStroke(); activeInput=input; points={}; addPoint(pos)
end)
UserInputService.InputChanged:Connect(function(input)
    if not points then return end
    if input.UserInputType==Enum.UserInputType.MouseMovement or input==activeInput then local p=ray(Vector2.new(input.Position.X,input.Position.Y)); if p then addPoint(p) end end
end)
UserInputService.InputEnded:Connect(function(input)
    if input~=activeInput or not points then return end
    local position=ray(Vector2.new(input.Position.X,input.Position.Y))
    if position then addPoint(position,true) end
    local final=points; activeInput=nil; stopStroke(); refresh()
    if #final==1 then local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart"); if root then table.insert(final,final[1]+root.CFrame.LookVector*1.6*Vector3.new(1,0,1)) end end
    if #final>=2 then send("draw",{mode=mode,color=color,size=size,points=final}) end
end)
local function updatePickupVisuals()
    local now=workspace:GetServerTimeNow()
    for _,group in pickupFolder:GetChildren() do
        for _,node in group:GetChildren() do
            local hidden=(profile.pickupTimes[node.Name] or 0)>now
            node.LocalTransparencyModifier=hidden and 1 or 0
            local gui=node:FindFirstChildOfClass("BillboardGui"); if gui then gui.Enabled=false end
        end
    end
end
local function hideStars() for _,s in world.Stars:GetChildren() do local found=profile.stars[tostring(s:GetAttribute("StarId") or tonumber(s.Name:match("%d+$")))]; s.LocalTransparencyModifier=found and 1 or 0; local g=s:FindFirstChildOfClass("BillboardGui"); if g then g.Enabled=false end; local l=s:FindFirstChildOfClass("PointLight"); if l then l.Enabled=not found end end end
event.OnClientEvent:Connect(function(kind,a,b)
    if kind=="Profile" then profile=a; refresh(); hideStars(); updatePickupVisuals(); if current then open(current) end
    elseif kind=="Toast" then toast(a)
    elseif kind=="Created" then toast(C.Modes[b].name.." criada!")
    elseif kind=="Pickup" then
        if typeof(a)=="Instance" then profile.pickupTimes[a.Name]=b;updatePickupVisuals() end
    elseif kind=="HazardPush" then
        local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if root and typeof(a)=="Vector3" then root.AssemblyLinearVelocity=a end
    elseif kind=="Star" then hideStars()
    elseif kind=="Bounce" then
        local character=player.Character
        local root=character and character:FindFirstChild("HumanoidRootPart")
        local humanoid=character and character:FindFirstChildOfClass("Humanoid")
        if root and humanoid and typeof(a)=="Instance" and a:IsA("BasePart") and (root.Position-a.Position).Magnitude<=a.Size.Magnitude+8 then
            local velocity=root.AssemblyLinearVelocity
            humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
            root.AssemblyLinearVelocity=Vector3.new(velocity.X,72,velocity.Z)
        end
    end
end)
player.AttributeChanged:Connect(refresh)
world.AttributeChanged:Connect(function(key)
    if key:sub(1,6)=="Stage_" then
        refresh()
        if current=="Fases" then open(current) end
    end
end)
local function layout()
    local v=workspace.CurrentCamera.ViewportSize
    compact=v.X<1050 or v.Y<530
    local scale=compact and math.clamp(math.min(v.X/940,v.Y/490),.62,.9) or 1
    tools.Scale.Scale=scale; stats.Scale.Scale=scale; ui.Navigation.Scale.Scale=scale
    ui.StageCard.Scale.Scale=scale;ui.Trial.Scale.Scale=scale
    ui.MenuToggle.Visible=compact and not panel.Visible
    ui.Navigation.Visible=not compact or menuOpen
    ui.Navigation.Size=compact and UDim2.fromOffset(304,88) or UDim2.fromOffset(584,44)
    ui.Navigation.AnchorPoint=Vector2.new(1,0)
    ui.Navigation.Position=UDim2.new(1,-14,0,compact and 58 or 10)
    for i=1,8 do
        local b=ui.Navigation["Tab"..i]
        b.Position=compact and UDim2.fromOffset(6+((i-1)%4)*74,5+math.floor((i-1)/4)*40) or UDim2.fromOffset(6+(i-1)*72,5)
    end
    ui.StageCard.Visible=not panel.Visible and (not compact or not menuOpen)
    ui.StageCard.Position=UDim2.new(1,-14,0,compact and 59 or 64)
    ui.Trial.Position=UDim2.new(.5,0,0,compact and math.floor(124*scale) or (v.X<1450 and 65 or 10))
    local bottom=compact and 4 or 12
    tools.Position=UDim2.new(.5,0,1,-bottom)
    ui.Hint.Size=UDim2.fromOffset(math.floor(614*scale),math.floor(31*scale))
    ui.Hint.TextSize=math.max(11,math.floor(13*scale))
    ui.Hint.Position=UDim2.new(.5,0,1,-(bottom+math.floor(122*scale)+6))
    ui.Toast.Size=UDim2.fromOffset(math.min(480,math.floor(v.X*.78)),44)
    ui.Toast.Position=UDim2.new(.5,0,1,-(bottom+math.floor(153*scale)+13))
    panel.Size=compact and UDim2.new(.78,0,.76,0) or UDim2.new(.9,0,.79,0)
    panel.Position=UDim2.fromScale(.5,compact and .46 or .49)
end
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(layout); layout()
ui.MenuToggle.Activated:Connect(function() menuOpen=not menuOpen; layout() end)
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(refresh)
local function updateWorldLabels()
    local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local stage=player:GetAttribute("ActiveStage") or 1
    local nearest,nearestDistance=nil,16
    for _,groupName in {"StageMarkers","AltitudeGoals","AltitudeDecor","ChallengeGates","RebirthWorlds"} do
        local group=world:FindFirstChild(groupName)
        if group then
            for _,part in group:GetChildren() do
                local gui=part:FindFirstChildOfClass("BillboardGui")
                if gui and part:IsA("BasePart") then
                    gui.Enabled=false
                    local distance=(part.Position-root.Position).Magnitude
                    if distance<nearestDistance then nearest,nearestDistance=gui,distance end
                end
            end
        end
    end
    if nearest then nearest.Enabled=true end
    local trials=world:FindFirstChild("WorldTrials")
    if trials then
        for _,group in trials:GetChildren() do
            for _,part in group:GetChildren() do
                local gui=part:FindFirstChildOfClass("BillboardGui")
                if gui then
                    gui.Enabled=tonumber(group.Name)==stage and player:GetAttribute("TrialActive")==true
                        and tonumber(part.Name)==(player:GetAttribute("TrialProgress") or 0)+1
                end
            end
        end
    end
end
task.spawn(function() while task.wait(.5) do updatePickupVisuals(); updateWorldLabels() end end)
refresh(); send("sync"); task.delay(2,function() send("sync") end)
