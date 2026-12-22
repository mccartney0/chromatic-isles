local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local UserInputService=game:GetService("UserInputService")
local GuiService=game:GetService("GuiService")
local MarketplaceService=game:GetService("MarketplaceService")
local TweenService=game:GetService("TweenService")
local Lighting=game:GetService("Lighting")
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
local profile={palette={['1']=true,['2']=true,['3']=true,['4']=true},selectedColor=1,brushFinish=1,brushFinishes={["1"]=true},brushes={['1']=true},brush=1,stars={},mission=1,strokes=0,builds=0,sold=0,gallery={},stageTargets={},powerCores={},inventory={},loot={},trials={},pickupTimes={},equipped={Reservoir=1,Resin=1,Mixer=1},upgrades={Reservoir={["1"]=true},Resin={["1"]=true},Mixer={["1"]=true}}}
local mode,color,size=1,1,1
local drawEnabled=true
local erase=false
local points=nil
local strokeMode=nil
local landingY=nil
local spatialStroke=false
local forceSpatial=false
local startOnGround=false
local endOnGround=false
local airPlaneOrigin,airPlaneNormal
local activeInput=nil
local preview=Instance.new("Folder",workspace); preview.Name="LocalStrokePreview"
local previewParts={}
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
local function clearPreview()
    for _,part in previewParts do part.Transparency=1 end
end
local function stopStroke()
    points=nil;strokeMode=nil;landingY=nil;spatialStroke=false;startOnGround=false;endOnGround=false
    airPlaneOrigin=nil;airPlaneNormal=nil;activeInput=nil;clearPreview()
end
local modeButtons={}
local function refreshInk()
    local ink=player:GetAttribute("Ink") or 0
    local cap=math.max(1,player:GetAttribute("InkMax") or 100)
    stats.Ink.Text=string.format("Pigmento   %d / %d",ink,cap)
    stats.Bar.Fill.Size=UDim2.fromScale(math.clamp(ink/cap,0,1),1)
end
local function refresh()
    stats.Balance.Text=tostring(player:GetAttribute("Coins") or 0)
    stats.Stars.Text=string.format("%d livres",player:GetAttribute("StarBalance") or 0)
    stats.Level.Text=string.format("NV. %d • R%d",player:GetAttribute("Level") or 1,player:GetAttribute("Rebirths") or 0)
    refreshInk()
    local stageNumber=player:GetAttribute("Stage") or 1
    local activeStage=player:GetAttribute("ActiveStage") or 1
    local active=C.Stages[activeStage]
    ui.StageCard.NameLabel.Text=active and active.name or "Explore as ilhas"
    if active then
        local marks,stars=0,0
        for i in active.targets do
            if world:GetAttribute("Stage_"..activeStage.."_"..i) or (activeStage==stageNumber and profile.stageTargets[tostring(i)]) then marks+=1 end
        end
        for _,id in active.stars do if profile.stars[tostring(id)] then stars+=1 end end
        ui.StageCard.Objective.Text=string.format("%d/%d marcas  •  %d/%d estrelas%s",marks,#active.targets,stars,#active.stars,(active.requireTrial and (profile.trials[tostring(activeStage)] and " • corrida ✓" or " • corrida pendente") or "")..(active.power and ((stageNumber>activeStage or profile.powerCores[tostring(activeStage)]) and " • núcleo ✓" or " • núcleo") or ""))
    end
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
    tools.Controls.Space.Text=forceSpatial and "3D: Livre" or "3D: Auto"
    tools.Controls.Space.BackgroundColor3=forceSpatial and Color3.fromRGB(72,104,145) or card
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
        local description=mode==1 and forceSpatial and "3D Livre • arraste no espaço; gire a câmera entre traços" or C.Modes[mode].description
        ui.Hint.Text=(erase and "Toque na sua criação para apagar" or (drawEnabled and description or "Modo exploração • ative Pintar para criar"))..buffs
        ui.Hint.TextColor3=white
    end
end
local function choose(i)
    if not unlocked(i) then toast(C.Modes[i].description.." • requer "..C.Modes[i].stars.." estrelas."); return end
    stopStroke(); mode=i; erase=false; drawEnabled=true; refresh()
end
for i=1,#C.Modes do local b=tools.Modes:FindFirstChild("Mode"..i); modeButtons[i]=b; b.Activated:Connect(function() choose(i) end) end
tools.Controls:FindFirstChild("Size").Activated:Connect(function() size=size%#C.Sizes+1; refresh() end)
tools.Controls.Draw.Activated:Connect(function() stopStroke(); drawEnabled=not drawEnabled; refresh() end)
local function toggleSpatial()
    stopStroke();forceSpatial=not forceSpatial;mode=1;erase=false;drawEnabled=true;refresh()
end
tools.Controls.Space.Activated:Connect(toggleSpatial)
tools.Controls.Erase.Activated:Connect(function() stopStroke(); erase=not erase; drawEnabled=true; refresh() end)
tools.Controls.Undo.Activated:Connect(function() send("undo") end)
local current=nil
local compact=false
local menuOpen=false
local rebirthConfirm=0
local paintFilter="Todas"
local function clearRows() for _,v in content:GetChildren() do if v:IsA("GuiObject") then v:Destroy() end end end
local function row(text,detail,callback,colorValue,buttonText)
    local f=Instance.new("Frame"); f.Name="Item"; f.Size=UDim2.new(1,-8,0,0); f.AutomaticSize=Enum.AutomaticSize.Y
    f.BackgroundColor3=card; f.BorderSizePixel=0; round(f); f.Parent=content
    local padding=Instance.new("UIPadding",f);padding.PaddingLeft=UDim.new(0,13);padding.PaddingRight=UDim.new(0,13);padding.PaddingTop=UDim.new(0,9);padding.PaddingBottom=UDim.new(0,9)
    local list=Instance.new("UIListLayout",f);list.SortOrder=Enum.SortOrder.LayoutOrder;list.Padding=UDim.new(0,5)
    local l=Instance.new("TextLabel",f); l.LayoutOrder=1;l.Text=text;l.Font=Enum.Font.GothamBold;l.TextSize=15;l.TextColor3=colorValue or white;l.BackgroundTransparency=1;l.TextXAlignment=Enum.TextXAlignment.Left;l.TextWrapped=true;l.Size=UDim2.new(1,0,0,19);l.AutomaticSize=Enum.AutomaticSize.Y
    local d=Instance.new("TextLabel",f); d.LayoutOrder=2;d.Text=detail;d.TextSize=13;d.Font=Enum.Font.Gotham;d.TextColor3=muted;d.BackgroundTransparency=1;d.TextWrapped=true;d.TextXAlignment=Enum.TextXAlignment.Left;d.TextYAlignment=Enum.TextYAlignment.Top;d.Size=UDim2.new(1,0,0,17);d.AutomaticSize=Enum.AutomaticSize.Y
    if callback then local b=button(f,"Action",buttonText or "Selecionar",callback);b.LayoutOrder=3;b.Size=UDim2.new(1,0,0,34);b.BackgroundColor3=bg;b.Selectable=true;return b,f end
    return nil,f
end
local priceCache={}
local rarityColors={
    ["Básica"]=Color3.fromRGB(192,200,224),["Incomum"]=Color3.fromRGB(129,235,198),
    ["Rara"]=Color3.fromRGB(111,193,255),["Épica"]=Color3.fromRGB(199,155,255),
    ["Lendária"]=Color3.fromRGB(255,204,96),["Premium"]=Color3.fromRGB(255,159,224),
}
local function updatePrice(b,id,infoType)
    if not b or id<=0 then return end
    local key=tostring(infoType)..":"..id
    local cached=priceCache[key]
    if cached and os.clock()-cached.time<60 then
        b.Text=cached.text;b.Active=cached.available;return
    end
    task.spawn(function()
        local ok,info=pcall(function() return MarketplaceService:GetProductInfoAsync(id,infoType) end)
        if ok then
            local value={text=info.IsForSale and tostring(info.PriceInRobux).." Robux" or "Indisponível",available=info.IsForSale,time=os.clock()}
            priceCache[key]=value
            if b.Parent then b.Text=value.text;b.Active=value.available end
        end
    end)
end
local function paintCard(index)
    local tint=C.Colors[index]
    local owned=available(index)
    local equipped=color==index and owned
    local pass=tint.pass and C.PassByKey(tint.pass)
    local level=player:GetAttribute("Level") or 1
    local rebirths=player:GetAttribute("Rebirths") or 0
    local unlocked=C.CanUnlockColor(index,level,rebirths)
    local refund=C.ColorRefund(index)
    local f=Instance.new("Frame");f.Name="Tint_"..index;f.LayoutOrder=index+10;f.Size=UDim2.new(1,-8,0,117);f.BackgroundColor3=card;f.BorderSizePixel=0;round(f,10);f.Parent=content
    local swatch=Instance.new("Frame");swatch.Name="PigmentSwatch";swatch.Size=UDim2.fromOffset(44,48);swatch.Position=UDim2.fromOffset(10,10);swatch.BackgroundColor3=tint.color;swatch.BorderSizePixel=0;round(swatch,8);swatch.Parent=f
    local outline=Instance.new("UIStroke",swatch);outline.Color=equipped and lime or white;outline.Transparency=equipped and 0 or .7
    local function textLine(name,text,y, fontSize,textColor)
        local l=Instance.new("TextLabel");l.Name=name;l.Size=UDim2.new(1,-72,0,20);l.Position=UDim2.fromOffset(62,y);l.Font=Enum.Font.GothamBold;l.TextSize=fontSize;l.TextXAlignment=Enum.TextXAlignment.Left;l.TextTruncate=Enum.TextTruncate.AtEnd;l.TextColor3=textColor;l.BackgroundTransparency=1;l.Text=text;l.Parent=f
    end
    textLine("Title",tint.name,7,15,white)
    textLine("Rarity",tint.rarity.." • +"..C.ColorDuration(index).."s de duração",25,12,rarityColors[tint.rarity] or muted)
    local status=owned and (equipped and "Equipada" or "Na coleção") or pass and pass.name or string.format("%d moedas • Nv. %d • R%d",tint.price,tint.level or 1,tint.rebirth or 0)
    textLine("Status",status,45,12,muted)
    local actionLabel=owned and (equipped and "Equipada" or "Equipar") or pass and (pass.price.." Robux") or unlocked and ("Comprar • "..tint.price) or "Bloqueada"
    local function action()
        if owned then
            color=index;send("selectColor",index);refresh();panel.Visible=false;current=nil
        elseif pass then
            MarketplaceService:PromptGamePassPurchase(player,pass.id)
        elseif unlocked then send("buyColor",index)
        else toast("Requer Nv. "..(tint.level or 1).." • R"..(tint.rebirth or 0)) end
    end
    local resale=owned and refund>0
    local chooseButton=button(f,"EquipOrBuy",actionLabel,action);chooseButton.Position=UDim2.fromOffset(10,69);chooseButton.Size=resale and UDim2.new(.56,-14,0,39) or UDim2.new(1,-20,0,39)
    chooseButton.TextSize=12;chooseButton.BackgroundColor3=equipped and Color3.fromRGB(59,97,91) or bg;chooseButton.Selectable=true
    if pass and not owned then updatePrice(chooseButton,pass.id,Enum.InfoType.GamePass) end
    if resale then
        local sellButton
        local confirmUntil=0
        sellButton=button(f,"Sell","Vender • "..refund,function()
            if confirmUntil>os.clock() then confirmUntil=0;send("sellColor",index)
            else confirmUntil=os.clock()+7;sellButton.Text="Confirmar venda";toast("Projetos desta tinta exigem que você a possua para recriar.") end
        end)
        sellButton.Position=UDim2.new(.56,1,0,69);sellButton.Size=UDim2.new(.44,-11,0,39);sellButton.TextSize=12;sellButton.BackgroundColor3=Color3.fromRGB(78,52,70);sellButton.Selectable=true
    end
end
local function open(name)
    local previousScroll=current==name and content.CanvasPosition or Vector2.zero
    stopStroke();current=name;panel.Visible=true;panel.Title.Text=name;clearRows()
    for _,tab in ui.Navigation:GetChildren() do
        if tab:IsA("TextButton") then tab.BackgroundColor3=tab.Text==name and Color3.fromRGB(76,75,112) or card end
    end
    if compact then menuOpen=false; ui.Navigation.Visible=false end
    panel.Size=compact and UDim2.new(.78,0,(name=="Tintas" or name=="Acabamentos") and .88 or .76,0) or UDim2.new(.9,0,.79,0)
    if UserInputService.PreferredInput==Enum.PreferredInput.Gamepad then GuiService.SelectedObject=panel.Close end
    if name=="Ateliê" then
        row("Evolução do artista",string.format("%d pigmentos • %.1f/s • estruturas %ds",player:GetAttribute("InkMax") or 100,player:GetAttribute("InkRegen") or 8,player:GetAttribute("BuildDuration") or 55))
        if player:GetAttribute("PassBag") then row("Mochila Artista","Visual cosmético permanente",function() send("toggleBag") end,lime,profile.artistBag and "Retirar mochila" or "Equipar mochila") end
        row("Melhore com estrelas","Conclua fases e repita circuitos para comprar pincéis, capacidade, regeneração e duração.",function() open("Melhorias") end,lime,"Melhorias")
        for i,b in C.Brushes do
            local owned=profile.brushes[tostring(i)]
            local unlocked=(player:GetAttribute("Rebirths") or 0)>=(b.rebirth or 0)
            local detail=string.format("%d pigmentos • %.1f/s • +%ds duração • %d estrelas%s",b.capacity,b.regen,C.BrushDuration(i),b.starCost,b.rebirth and (" • R"..b.rebirth) or "")
            row(b.name,detail,(owned or unlocked) and function() send("brush",i) end or nil,unlocked and lime or muted,profile.brush==i and "Equipado" or owned and "Equipar" or "Comprar")
        end
        row("Coleção de tintas", "Compre, equipe e revenda pigmentos. Cores especiais aumentam a duração.",function() open("Tintas") end,C.Colors[color].color,"Abrir paleta")
        row("Acabamentos do pincel","Personalize o cabo e os detalhes metálicos com moedas.",function() open("Acabamentos") end,lime,"Ver coleção")
    elseif name=="Acabamentos" then
        row("Acabamentos do pincel",string.format("%d moedas disponíveis • Mude o visual do pincel no personagem.",player:GetAttribute("Coins") or 0),nil,lime)
        for i,finish in C.BrushFinishes do
            local owned=profile.brushFinishes[tostring(i)]==true
            local equipped=profile.brushFinish==i
            local unlocked=(player:GetAttribute("Stage") or 1)>=finish.stage
            local detail=owned and "Na coleção permanente" or string.format("%d moedas • fase %d",finish.price,finish.stage)
            local _,cardFrame=row(finish.name,detail,(owned or unlocked) and function() send("brushFinish",i) end or nil,finish.trim,equipped and "Equipado" or owned and "Equipar" or "Comprar")
            if cardFrame and cardFrame:IsA("Frame") then
                local preview=Instance.new("ViewportFrame");preview.Name="FinishPreview";preview.LayoutOrder=0;preview.Size=UDim2.new(1,0,0,64);preview.BackgroundTransparency=1;preview.Ambient=Color3.fromRGB(185,185,185);preview.LightColor=Color3.fromRGB(255,245,230);preview.Parent=cardFrame
                local camera=Instance.new("Camera");camera.FieldOfView=34;camera.CFrame=CFrame.lookAt(Vector3.new(.2,.3,3.1),Vector3.zero);camera.Parent=preview;preview.CurrentCamera=camera
                local pose=CFrame.Angles(0,0,math.rad(75))
                local function cylinder(y,length,width,c,mat)
                    local part=Instance.new("Part");part.Shape=Enum.PartType.Cylinder;part.Size=Vector3.new(length,width,width);part.CFrame=pose*CFrame.new(0,y,0)*CFrame.Angles(0,0,math.pi/2);part.Color=c;part.Material=mat;part.Anchored=true;part.Parent=preview
                end
                cylinder(.22,1.5,.28,finish.handle,finish.material);cylinder(-.76,.39,.48,finish.trim,Enum.Material.Metal)
                for band=1,finish.bands do cylinder(.86-(band-1)*.31,.095,.36,finish.trim,Enum.Material.Metal) end
                local tip=Instance.new("Part");tip.Shape=Enum.PartType.Ball;tip.Size=Vector3.new(.55,.72,.55);tip.CFrame=pose*CFrame.new(0,-1.16,0);tip.Color=C.Colors[color].color;tip.Material=C.Colors[color].material or Enum.Material.SmoothPlastic;tip.Anchored=true;tip.Parent=preview
            end
        end
    elseif name=="Tintas" then
        local count=0;for i in C.Colors do if available(i) then count+=1 end end
        row("Paleta cromática • "..count.."/"..#C.Colors,string.format("%s equipada • tinta %ds • estruturas %ds",C.Colors[color].name,player:GetAttribute("PaintDuration") or 24,player:GetAttribute("BuildDuration") or 55),nil,lime)
        local filters=Instance.new("Frame");filters.Name="Filters";filters.LayoutOrder=1;filters.Size=UDim2.new(1,-8,0,34);filters.BackgroundTransparency=1;filters.Parent=content
        for i,name in {"Todas","Coleção","Loja","Premium"} do
            local b=button(filters,"Filter_"..i,name,function() paintFilter=name;open("Tintas");content.CanvasPosition=Vector2.zero end)
            b.TextSize=12;b.Position=UDim2.new((i-1)*.25,0,0,0);b.Size=UDim2.new(.25,-4,1,0);b.BackgroundColor3=paintFilter==name and Color3.fromRGB(68,106,109) or card
        end
        for i,tint in C.Colors do
            local owned=available(i)
            if paintFilter=="Todas" or (paintFilter=="Coleção" and owned) or (paintFilter=="Loja" and not owned and not tint.pass) or (paintFilter=="Premium" and tint.pass) then paintCard(i) end
        end
    elseif name=="Melhorias" then
        row("Equipamentos permanentes","Combine reservatório, resina e misturador com o seu pincel.",nil,lime)
        row("Estrelas para melhorias",string.format("%d disponíveis • %d/%d descobertas. Repita circuitos para ganhar mais.",player:GetAttribute("StarBalance") or 0,countStars(),C.StarCount),nil,lime)
        local currentStage=C.Stages[player:GetAttribute("Stage") or 1]
        if currentStage and currentStage.power then
            local metrics=C.PowerStats(C.Stats(player:GetAttribute("XP") or 0,profile.brush,profile.equipped,player:GetAttribute("Rebirths") or 0,ownedPasses()),color)
            row("Seu poder",C.PowerText(metrics),nil,C.MeetsPower(currentStage.power,metrics) and lime or muted)
            row("Próxima prova",C.PowerText(currentStage.power).." • carga "..currentStage.power.charge.." pigmentos",nil,lime)
        end
        row("Comprar estrelas","Pacotes de 25, 100 e 300 estrelas.",function() open("Loja") end,lime,"Ver pacotes")
        for _,category in {"Reservoir","Mixer","Resin"} do
            local heading=category=="Reservoir" and "Reservatórios • capacidade" or category=="Resin" and "Resinas • duração" or "Misturadores • recarga e destilação"
            row(heading,category=="Mixer" and "Explore cristais de pigmento para destilar e ganhar XP." or "Equipamento físico visível no personagem.",nil,lime)
            for i,item in C.Upgrades[category] do
                local equipped=profile.equipped[category]==i
                local owned=profile.upgrades[category][tostring(i)]
                local detail=category=="Reservoir" and "+"..item.capacity.." pigmentos" or category=="Resin" and "+"..item.duration.."s de duração" or "+"..item.regen.." pigmentos/s • +"..item.harvest.." destilação"
                local price=item.starCost.." estrelas"
                local requirement=(item.rebirth or 0)>0 and (" • R"..item.rebirth) or ""
                local unlocked=(player:GetAttribute("Rebirths") or 0)>=(item.rebirth or 0)
                row(item.name,detail..requirement.." • "..price,(owned or unlocked) and function()
                    send("upgrade",{category=category,index=i})
                end or nil,unlocked and item.color or muted,equipped and "Equipado" or owned and "Equipar" or "Comprar")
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
        for _,region in C.Worlds do
            if region.rebirth>0 then row(region.name,string.format("Renascimento %d • fases %d a %d",region.rebirth,region.first,region.last)) end
        end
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
    elseif name=="Mundos" then
        local unlockedStage=player:GetAttribute("Stage") or 1
        local rebirths=player:GetAttribute("Rebirths") or 0
        row("Portais cromáticos","Viaje entre as regiões descobertas e reencontre seus amigos no mesmo servidor.",nil,lime)
        for _,region in C.Worlds do
            local canTravel=C.CanTravel(region.first,unlockedStage,rebirths)
            local status=canTravel and "Disponível" or ("Requer fase "..(region.first-1).." e R"..region.rebirth)
            row(region.name,string.format("Fases %d–%d • %s",region.first,region.last,status),canTravel and function() send("stageTravel",region.first);panel.Visible=false;current=nil end or nil,canTravel and lime or muted,"Viajar")
        end
        row("Todas as fases","Escolha um checkpoint específico.",function() open("Fases") end,lime,"Ver fases")
    elseif name=="Fases" then
        row("Viajar entre mundos","Portais e regiões desbloqueadas.",function() open("Mundos") end,lime,"Ver mundos")
        local stageNumber=player:GetAttribute("Stage") or 1
        local activeStage=player:GetAttribute("ActiveStage") or 1
        local rebirths=player:GetAttribute("Rebirths") or 0
        row("Checkpoint atual",C.Stages[activeStage].name,function()send("stageTravel",activeStage);panel.Visible=false;current=nil end,lime,"Voltar ao checkpoint")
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
                row(stage.requireTrial and "Circuito obrigatório" or "Circuito cronometrado",string.format("Limite %ds • +%d estrelas por vitória • recorde %s",C.TrialDuration(i),C.TrialStars(i),best and best.."s" or "—"),nil,lime)
                row(stage.description,"Ajude com uma marca, recolha suas estrelas e conclua com o grupo. +"..stage.reward.." moedas e +"..C.StageStars(i).." estrelas.")
                if stage.power then
                    local metrics=C.PowerStats(C.Stats(player:GetAttribute("XP") or 0,profile.brush,profile.equipped,rebirths,ownedPasses()),color)
                    local done=stageNumber>i or profile.powerCores[tostring(i)]
                    local title=done and "Núcleo estabilizado" or C.MeetsPower(stage.power,metrics) and "Núcleo: poder suficiente" or "Núcleo: melhore seu equipamento"
                    row(title,C.PowerText(stage.power).." • Consome "..stage.power.charge.." pigmentos na última ilha.",function() open("Melhorias") end,done and lime or muted,"Ver melhorias")
                    row("Seu poder",C.PowerText(metrics),nil,C.MeetsPower(stage.power,metrics) and lime or muted)
                end
                if stage.recipes then
                    for j,recipe in stage.recipes do
                        row(C.Modes[C.TargetMode(stage,j)].name.." "..j.." • "..recipe.label,string.format("%s • traço mínimo %dm%s",recipe.displayGoal and "Arraste A até o patamar B" or "Ligue A a B",recipe.minLength,(recipe.minSize and (recipe.minSize==3 and " • pincel G" or " • pincel M/G") or "")..(recipe.color and (" • tinta "..C.Colors[recipe.color].name) or "")),nil,world:GetAttribute("Stage_"..i.."_"..j) and lime or muted)
                    end
                end
            end
        end
        row("Estruturas temporárias",string.format("Estruturas %ds • tinta %ds • aviso nos últimos 8s.",player:GetAttribute("BuildDuration") or 55,player:GetAttribute("PaintDuration") or 24))
        for i,m in C.Missions do local progress=m.metric=="stars" and countStars() or profile[m.metric] or 0; row(m.name,string.format("Missão bônus %d/%d • +%d moedas",math.min(progress,m.target),m.target,m.reward),nil,i<profile.mission and lime or white) end
    elseif name=="Guia" then
        row("Como construir","Selecione uma ferramenta e arraste a partir de uma superfície. Você pode continuar a partir da última construção.",nil,lime)
        row("Atravesse qualquer vão","Use Tinta ou Ponte e arraste da borda até a outra ilha. A ponte inclina automaticamente para alcançar plataformas mais altas ou baixas.",nil,lime)
        for i,m in C.Modes do
            row(m.name,m.description..(m.stars>0 and (" • requer "..m.stars.." estrelas") or " • disponível desde o início"),nil,unlocked(i) and white or muted)
        end
        row("Corra por estrelas","Aproxime-se do relógio de cada fase e inicie o circuito. Passe pelas marcas na ordem antes do tempo acabar. Ganhe estrelas em todas as vitórias.",nil,lime)
        local active=player:GetAttribute("ActiveStage") or 1
        row("Circuito desta fase",string.format("%ds • +%d estrelas por vitória • recorde %s",C.TrialDuration(active),C.TrialStars(active),profile.trials[tostring(active)] and profile.trials[tostring(active)].."s" or "—"))
        row("Construções temporárias","Use estrelas para melhorar capacidade, duração e recarga. Tintas, equipamentos e consumíveis também ajudam.")
    elseif name=="Missões" then
        for i,m in C.Missions do local progress=m.metric=="stars" and countStars() or profile[m.metric] or 0; row(m.name,string.format("%s  %d/%d  •  +%d moedas",i<profile.mission and "Concluída" or "Desafio",math.min(progress,m.target),m.target,m.reward),nil,i<profile.mission and lime or white) end
        for i,m in C.Modes do row(m.name,"Desbloqueio com "..m.stars.." estrelas • "..m.description,nil,unlocked(i) and lime or muted) end
    elseif name=="Loja" then
        row("Tintas especiais", "Adquira pigmentos com moedas ou desbloqueie as paletas Premium.",function() open("Tintas") end,C.Colors[color].color,"Abrir coleção de tintas")
        row("Acabamentos 3D", "Use moedas para personalizar o cabo do pincel.",function() open("Acabamentos") end,lime,"Ver acabamentos")
        row("Pacotes de estrelas","Melhorias de capacidade, regeneração e duração.",nil,lime)
        local group="stars"
        for _,p in C.Products do
            local nextGroup=p.stars and "stars" or p.amount and "coins" or "kits"
            if nextGroup~=group then
                group=nextGroup
                if group=="coins" then row("Pacotes de moedas","Tintas, acabamentos e suprimentos.",nil,lime)
                elseif group=="kits" then row("Kits de consumíveis","Conteúdo fixo para guardar na mochila.",nil,lime) end
            end
            local b=row(p.name,p.description or "Pacote fixo de moedas",function() if p.id>0 then MarketplaceService:PromptProductPurchase(player,p.id) else toast("Disponível após configuração da loja Roblox") end end,lime,p.price.." Robux")
            updatePrice(b,p.id,Enum.InfoType.Product)
        end
        row("Passes permanentes","Benefícios associados à sua conta Roblox.",nil,Color3.fromRGB(255,204,96))
        for _,pass in C.Passes do
            local owned=player:GetAttribute(pass.key)
            local b=row(pass.name,pass.description,function()
                if pass.id>0 and not player:GetAttribute(pass.key) then MarketplaceService:PromptGamePassPurchase(player,pass.id) end
            end,Color3.fromRGB(255,204,96),owned and "Já possui" or pass.price.." Robux")
            if not owned then updatePrice(b,pass.id,Enum.InfoType.GamePass) end
        end
    end
    task.defer(function() if current==name and panel.Visible then content.CanvasPosition=previousScroll end end)
end
tools.Controls.Color.Activated:Connect(function() paintFilter="Todas";open("Tintas") end)
panel.Close.Activated:Connect(function() current=nil; panel.Visible=false; if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(panel) then GuiService.SelectedObject=nil end end)
panel:GetPropertyChangedSignal("Visible"):Connect(function()
    tools.Visible=not panel.Visible
    ui.Hint.Visible=not panel.Visible
    stats.Visible=not panel.Visible
    ui.StageCard.Visible=not panel.Visible and (not compact or not menuOpen)
    ui.MenuToggle.Visible=compact and not panel.Visible
    if not panel.Visible then
        for _,tab in ui.Navigation:GetChildren() do if tab:IsA("TextButton") then tab.BackgroundColor3=card end end
    end
end)
for _,b in ui.Navigation:GetChildren() do if b:IsA("TextButton") then b.Activated:Connect(function() if panel.Visible and current==b.Text then panel.Visible=false; current=nil else open(b.Text) end end) end end
local limits=C.StrokeLimits
local surfaceParams=RaycastParams.new()
surfaceParams.FilterType=Enum.RaycastFilterType.Include
surfaceParams.FilterDescendantsInstances={world.Islands,world.Creations}
surfaceParams.RespectCanCollide=true
local function supportAt(pos,up,down)
    return workspace:Raycast(pos+Vector3.new(0,up or 3,0),Vector3.new(0,-(down or 7),0),surfaceParams)
end
local function ray(screenPos)
    -- InputObject.Position reports viewport coordinates, including on emulated touch.
    local camera=workspace.CurrentCamera;local cast=camera:ViewportPointToRay(screenPos.X,screenPos.Y)
    surfaceParams.RespectCanCollide=not erase
    local hit=workspace:Raycast(cast.Origin,cast.Direction*360,surfaceParams)
    surfaceParams.RespectCanCollide=true
    if erase then return hit and hit.Position,hit end
    if mode==1 then
        if hit and not forceSpatial then
            local airborne=hit.Normal.Y<.3
            if not airborne then airPlaneOrigin=nil;airPlaneNormal=nil end
            return hit.Position,hit,hit.Position.Y,airborne,hit.Instance
        end
        -- A camera-facing plane lets the player draw horizontally or vertically in space.
        local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if not root then return nil end
        if not airPlaneOrigin then
            airPlaneOrigin=points and points[#points] or root.Position
            airPlaneNormal=camera.CFrame.LookVector
        end
        local denominator=cast.Direction:Dot(airPlaneNormal)
        if math.abs(denominator)<.01 then return nil end
        local distance=(airPlaneOrigin-cast.Origin):Dot(airPlaneNormal)/denominator
        if distance<=0 then return nil end
        return cast.Origin+cast.Direction*distance,nil,nil,true,nil
    end
    local surface=hit and hit.Position
    local surfacePart=hit and hit.Instance
    if hit and hit.Normal.Y<.3 then
        local top=supportAt(hit.Position-hit.Normal*.08,8,15)
        surface=top and top.Position or nil
        surfacePart=top and top.Instance or nil
    end
    if not points or #points==0 then return surface,hit,surface and surface.Y,false,surfacePart end
    local span=C.FreeSpan(strokeMode)
    if surface then
        if span then return Vector3.new(surface.X,points[1].Y,surface.Z),hit,surface.Y,false,surfacePart end
        return surface,hit,surface.Y,false,surfacePart
    end
    if not span and strokeMode~=1 then return nil,hit end
    local y=points[1].Y
    local projected
    if math.abs(cast.Direction.Y)>.01 then
        local t=(y-cast.Origin.Y)/cast.Direction.Y
        if t>0 then projected=cast.Origin+cast.Direction*t end
    end
    if not projected then
        local horizontal=Vector3.new(cast.Direction.X,0,cast.Direction.Z)
        if horizontal.Magnitude>.01 then projected=points[1]+horizontal.Unit*(limits.reach-8) end
    end
    if not projected then return nil,hit end
    local landing=supportAt(projected,36,76)
    if landing and math.abs(landing.Position.Y-y)<=35 then
        return projected,hit,landing.Position.Y,true,landing.Instance
    end
    return projected,hit,nil,true
end
local function resolvedPath()
    if strokeMode~=4 then return points,false end
    if not spatialStroke then return C.BridgePath(points,landingY),false end
    -- A direct stroke that starts and ends on land is still a convenient walking bridge.
    -- Curves, vertical gestures and Free 3D preserve every sampled position.
    if not forceSpatial and startOnGround and endOnGround and #points>=2 then
        local delta=points[#points]-points[1]
        local chord=Vector3.new(delta.X,0,delta.Z).Magnitude
        local length=0
        for i=2,#points do
            local step=points[i]-points[i-1]
            length+=Vector3.new(step.X,0,step.Z).Magnitude
        end
        if chord>=4 and length<=chord*1.035 and math.abs(delta.Y)<=length*limits.bridgeSlope then
            return C.BridgePath(points,points[#points].Y),false
        end
    end
    return points,true
end
local function drawPreview()
    local resolved,spatial=resolvedPath()
    local affordable,cost,clipped=C.ClipStroke(resolved,strokeMode,size,player:GetAttribute("Ink") or 0,(player:GetAttribute("DiluentUses") or 0)>0)
    local used=0
    if #affordable>=2 then
        local path,width,height=C.GeometryPoints(affordable,strokeMode,size,spatial)
        for i=2,#path do
            local a,b=path[i-1],path[i]
            if (b-a).Magnitude<=.05 then continue end
            used+=1
            local part=previewParts[used]
            if not part then
                part=Instance.new("Part");part.Name="Preview"
                part.Material=Enum.Material.SmoothPlastic;part.CastShadow=false
                part.CanCollide=false;part.CanQuery=false;part.CanTouch=false;part.Anchored=true
                part.Parent=preview;previewParts[used]=part
            end
            part.Size=Vector3.new(width,math.max(.12,height),(b-a).Magnitude+width*.65)
            part.CFrame=C.StrokeFrame(a,b)
            part.Color=C.Colors[color].color;part.Material=C.Colors[color].material or Enum.Material.SmoothPlastic;part.Transparency=.45
        end
    end
    for i=used+1,#previewParts do previewParts[i].Transparency=1 end
    local toolName=spatial and "Tinta 3D" or strokeMode~=mode and "Ponte automática" or C.Modes[strokeMode].name
    ui.Hint.Text=cost>0 and string.format("%s • %d pigmentos%s",toolName,cost,clipped and " • limite atingido" or "")
        or "Recuperando pigmento — mínimo 4"
end
local function addPoint(pos,final,surfaceY,overAir,surfacePart)
    local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if not root then return end
    if mode==1 and (overAir or spatialStroke) then
        -- Match the server's finite construction area and reach, even when aiming at the sky.
        local delta=pos-root.Position
        if delta.Magnitude>limits.reach-2 then pos=root.Position+delta.Unit*(limits.reach-2);overAir=true end
        local bounded=Vector3.new(math.clamp(pos.X,C.MapMin.X,C.MapMax.X),math.clamp(pos.Y,C.MapMin.Y,C.MapMax.Y),math.clamp(pos.Z,C.MapMin.Z,C.MapMax.Z))
        if bounded~=pos then pos=bounded;overAir=true end
    end
    local first=points[1]
    if not first then
        if (pos-root.Position).Magnitude<=limits.reach then
            if mode==1 then
                startOnGround=not overAir
                endOnGround=startOnGround
                if overAir then spatialStroke=true;strokeMode=4 end
            end
            table.insert(points,pos);landingY=pos.Y
        end
        return
    end
    local last=points[#points]
    local horizontal=Vector3.new(pos.X-last.X,0,pos.Z-last.Z)
    if strokeMode==1 then
        local crossesGap=overAir or math.abs(pos.Y-last.Y)>2.5
        if not crossesGap and horizontal.Magnitude>1 then
            for i=1,math.ceil(horizontal.Magnitude/4) do
                local sample=last:Lerp(pos,math.min(1,i*4/horizontal.Magnitude))
                local support=supportAt(sample)
                if not support or math.abs(support.Position.Y-sample.Y)>3.5 then crossesGap=true;break end
            end
        end
        if crossesGap then
            strokeMode=4
            spatialStroke=true
        end
    end
    if C.FreeSpan(strokeMode) and not spatialStroke then
        if strokeMode==4 then
            if surfaceY then landingY=surfaceY end
            if final and surfaceY then pos=C.SnapLanding(last,pos,surfacePart) end
        end
        pos=Vector3.new(pos.X,first.Y,pos.Z)
        local delta=Vector3.new(pos.X-root.Position.X,0,pos.Z-root.Position.Z)
        local vertical=math.max(math.abs(first.Y-root.Position.Y),math.abs((landingY or first.Y)-root.Position.Y))
        local radius=math.sqrt(math.max(0,(limits.reach-2)^2-vertical^2))
        if delta.Magnitude>radius and delta.Magnitude>.01 then
            pos=Vector3.new(root.Position.X,first.Y,root.Position.Z)+delta.Unit*radius
        end
    elseif (pos-root.Position).Magnitude>limits.reach then return end
    if mode==1 then
        endOnGround=not overAir
    end
    local distance=(pos-last).Magnitude
    local spacing=mode==1 and 1.15 or 3
    if distance<(final and .4 or spacing) or #points>=limits.points then
        if final then drawPreview() end
        return
    end
    local count=math.min(limits.points-#points,math.ceil(distance/5))
    for i=1,count do
        local sample=last:Lerp(pos,math.min(1,i*5/distance))
        if not C.FreeSpan(strokeMode) then
            local support=supportAt(sample)
            if not support or math.abs(support.Position.Y-sample.Y)>3.5 then break end
        end
        local previous=points[#points-1]
        local current=points[#points]
        if mode==1 and previous and (sample-previous).Magnitude<=10 then
            local a=current-previous;local b=sample-current
            if a.Magnitude>.05 and b.Magnitude>.05 and a.Unit:Dot(b.Unit)>.9995 then
                points[#points]=sample
            else table.insert(points,sample) end
        else table.insert(points,sample) end
    end
    drawPreview()
end
UserInputService.InputBegan:Connect(function(input,processed)
    if processed or panel.Visible then return end
    local k=input.KeyCode
    if k.Value>=Enum.KeyCode.One.Value and k.Value<=Enum.KeyCode.Six.Value then choose(k.Value-Enum.KeyCode.One.Value+1); return end
    if k==Enum.KeyCode.Z then send("undo"); return elseif k==Enum.KeyCode.X then erase=not erase; refresh(); return end
    if k==Enum.KeyCode.F then toggleSpatial();return end
    if not drawEnabled or (input.UserInputType~=Enum.UserInputType.MouseButton1 and input.UserInputType~=Enum.UserInputType.Touch) then return end
    if activeInput then return end
    if not erase then stopStroke();points={};strokeMode=mode end
    local at=Vector2.new(input.Position.X,input.Position.Y); local pos,hit,height,overAir,surfacePart=ray(at)
    if erase then if hit then local m=hit.Instance:FindFirstAncestorOfClass("Model"); if m and m.Parent==world.Creations then send("erase",m) end end; return end
    if not pos and C.FreeSpan(mode) then
        local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        local floor=root and supportAt(root.Position,0,8)
        pos=floor and floor.Position
    end
    if not pos then stopStroke();return end
    activeInput=input;addPoint(pos,false,height,overAir,surfacePart)
    if #points==0 then stopStroke() end
end)
local function samplePointer(position,final)
    if not points then return end
    local pos,_,height,overAir,surfacePart=ray(position)
    if pos then addPoint(pos,final,height,overAir,surfacePart) end
end
UserInputService.InputChanged:Connect(function(input)
    if not points or not activeInput then return end
    if input==activeInput or (activeInput.UserInputType==Enum.UserInputType.MouseButton1 and input.UserInputType==Enum.UserInputType.MouseMovement) then
        samplePointer(Vector2.new(input.Position.X,input.Position.Y),false)
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if not points or not activeInput then return end
    local mouse=activeInput.UserInputType==Enum.UserInputType.MouseButton1
    if input~=activeInput and not (mouse and input.UserInputType==Enum.UserInputType.MouseButton1) then return end
    local position=Vector2.new(input.Position.X,input.Position.Y)
    samplePointer(position,true)
    local final,spatial=resolvedPath();local finalMode=strokeMode;stopStroke();refresh()
    if #final==1 and mode~=1 then local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart"); if root then table.insert(final,final[1]+root.CFrame.LookVector*1.6*Vector3.new(1,0,1)) end end
    if #final>=2 then send("draw",{mode=finalMode,color=color,size=size,points=final,auto=mode==1 and finalMode==4,spatial=spatial}) end
end)
UserInputService.WindowFocusReleased:Connect(stopStroke)
local function updatePickupVisuals()
    local now=workspace:GetServerTimeNow()
    for _,group in pickupFolder:GetChildren() do
        for _,node in group:GetChildren() do
            local hidden=(profile.pickupTimes[node.Name] or 0)>now
            local transparency=hidden and 1 or 0
            if node.LocalTransparencyModifier~=transparency then node.LocalTransparencyModifier=transparency end
            local gui=node:FindFirstChildOfClass("BillboardGui"); if gui and gui.Enabled then gui.Enabled=false end
        end
    end
end
local function hideStars()
    local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    for _,star in world.Stars:GetChildren() do
        local found=profile.stars[tostring(star:GetAttribute("StarId") or tonumber(star.Name:match("%d+$")))]
        local transparency=found and 1 or 0
        if star.LocalTransparencyModifier~=transparency then star.LocalTransparencyModifier=transparency end
        local gui=star:FindFirstChildOfClass("BillboardGui");if gui and gui.Enabled then gui.Enabled=false end
        local light=star:FindFirstChildOfClass("PointLight")
        if light then
            local enabled=not found and root~=nil and (star.Position-root.Position).Magnitude<55
            if light.Enabled~=enabled then light.Enabled=enabled end
        end
    end
end
event.OnClientEvent:Connect(function(kind,a,b)
    if kind=="Profile" then profile=a;color=C.Colors[a.selectedColor] and available(a.selectedColor) and a.selectedColor or 1; refresh(); hideStars(); updatePickupVisuals(); if current then open(current) end
    elseif kind=="WorldTravel" then open("Mundos")
    elseif kind=="Travel" then toast("Chegada: "..a)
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
local refreshQueued=false
local function queueRefresh()
    if refreshQueued then return end
    refreshQueued=true
    task.defer(function() refreshQueued=false;refresh() end)
end
player.AttributeChanged:Connect(function(name)
    if name=="Ink" then refreshInk()
    else queueRefresh() end
end)
world.AttributeChanged:Connect(function(key)
    if key:sub(1,6)=="Stage_" then
        queueRefresh()
        if current=="Fases" then open(current) end
    end
end)
local function layout()
    local v=ui.AbsoluteSize
    compact=v.X<1050 or v.Y<530
    local scale=compact and math.clamp(math.min(v.X/940,v.Y/420),.62,.9) or 1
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
    panel.Size=compact and UDim2.new(.78,0,current=="Tintas" and .88 or .76,0) or UDim2.new(.9,0,.79,0)
    panel.Position=UDim2.fromScale(.5,compact and .46 or .49)
end
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(layout); layout()
ui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
ui.MenuToggle.Activated:Connect(function() menuOpen=not menuOpen; layout() end)
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(refresh)
local expiryNotified=setmetatable({}, {__mode="k"})
-- Each player sees the atmosphere of the island they are actually exploring.
-- Only two tweens run on biome transitions; no per-frame lighting updates.
local biomeAtmospheres={
    {Color3.fromRGB(205,232,255),Color3.fromRGB(224,218,250),Color3.fromRGB(255,255,255),.16},
    {Color3.fromRGB(188,236,196),Color3.fromRGB(214,229,152),Color3.fromRGB(239,255,236),.18},
    {Color3.fromRGB(255,209,193),Color3.fromRGB(230,163,174),Color3.fromRGB(255,244,232),.17},
    {Color3.fromRGB(205,204,255),Color3.fromRGB(163,177,236),Color3.fromRGB(241,239,255),.19},
    {Color3.fromRGB(158,209,247),Color3.fromRGB(148,175,239),Color3.fromRGB(225,244,255),.17},
    {Color3.fromRGB(171,235,205),Color3.fromRGB(138,205,179),Color3.fromRGB(230,255,240),.17},
    {Color3.fromRGB(250,184,183),Color3.fromRGB(214,136,153),Color3.fromRGB(255,236,232),.19},
    {Color3.fromRGB(231,225,208),Color3.fromRGB(185,176,211),Color3.fromRGB(255,248,232),.16},
    {Color3.fromRGB(158,228,235),Color3.fromRGB(108,189,219),Color3.fromRGB(226,253,255),.22},
    {Color3.fromRGB(251,186,135),Color3.fromRGB(205,108,89),Color3.fromRGB(255,237,217),.22},
    {Color3.fromRGB(193,165,244),Color3.fromRGB(133,111,221),Color3.fromRGB(237,225,255),.24},
    {Color3.fromRGB(191,225,255),Color3.fromRGB(144,191,223),Color3.fromRGB(233,249,255),.17},
    {Color3.fromRGB(255,230,180),Color3.fromRGB(210,192,230),Color3.fromRGB(255,247,218),.17},
    {Color3.fromRGB(112,208,173),Color3.fromRGB(54,109,102),Color3.fromRGB(217,255,210),.27},
    {Color3.fromRGB(255,201,132),Color3.fromRGB(194,120,102),Color3.fromRGB(255,237,204),.20},
    {Color3.fromRGB(145,156,226),Color3.fromRGB(81,75,165),Color3.fromRGB(219,226,255),.24},
}
local function biomeIndex(stage)
    if stage<=8 then return stage end
    return math.min(#biomeAtmospheres,9+math.floor((stage-9)/2))
end
local ambient=Lighting:FindFirstChildOfClass("Atmosphere")
local biomeColor=Instance.new("ColorCorrectionEffect")
biomeColor.Name="LocalBiomeColor";biomeColor.Parent=Lighting
local ambientTween,colorTween
local visualStage,visualBiome
local function updateBiome(position)
    local nearest,dist=nil,math.huge
    for i,stage in C.Stages do
        local d=(position-stage.center).Magnitude
        if d<dist then nearest,dist=i,d end
    end
    if visualStage then
        local priorDistance=(position-C.Stages[visualStage].center).Magnitude
        if priorDistance<dist+12 then nearest=visualStage end
    end
    visualStage=nearest
    local biome=biomeIndex(nearest)
    if visualBiome==biome then return end
    visualBiome=biome
    local colors=biomeAtmospheres[biome]
    local info=TweenInfo.new(1.3,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut)
    if colorTween then colorTween:Cancel() end
    colorTween=TweenService:Create(biomeColor,info,{TintColor=colors[3]});colorTween:Play()
    if ambient then
        if ambientTween then ambientTween:Cancel() end
        ambientTween=TweenService:Create(ambient,info,{Color=colors[1],Decay=colors[2],Density=colors[4]});ambientTween:Play()
    end
end
local currentWorldLabel,currentTrialLabel
local function showLabel(previous,nextLabel)
    if previous~=nextLabel and previous and previous.Parent then previous.Enabled=false end
    if nextLabel and not nextLabel.Enabled then nextLabel.Enabled=true end
    return nextLabel
end
local function updateWorldLabels()
    local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if not root then return end
    updateBiome(root.Position)
    local floor=supportAt(root.Position,0,7)
    local owner=floor and floor.Instance:FindFirstAncestorOfClass("Model")
    if owner and owner.Parent==world.Creations and owner:GetAttribute("Fading") and not expiryNotified[owner] then
        expiryNotified[owner]=true
        toast("A construção sob seus pés vai desaparecer. Continue para uma área segura.")
    end
    local stage=player:GetAttribute("ActiveStage") or 1
    local nearest,nearestDistance=nil,16
    for _,groupName in {"StageMarkers","AltitudeGoals","AltitudeDecor","ChallengeGates","RebirthWorlds"} do
        local group=world:FindFirstChild(groupName)
        if group then
            for _,part in group:GetChildren() do
                local gui=part:FindFirstChildOfClass("BillboardGui")
                if gui and part:IsA("BasePart") then
                    local distance=(part.Position-root.Position).Magnitude
                    if distance<nearestDistance then nearest,nearestDistance=gui,distance end
                end
            end
        end
    end
    currentWorldLabel=showLabel(currentWorldLabel,nearest)
    local trials=world:FindFirstChild("WorldTrials")
    local trialLabel
    if trials and player:GetAttribute("TrialActive")==true then
        local group=trials:FindFirstChild(tostring(stage))
        local node=group and group:FindFirstChild(tostring((player:GetAttribute("TrialProgress") or 0)+1))
        trialLabel=node and node:FindFirstChildOfClass("BillboardGui")
    end
    currentTrialLabel=showLabel(currentTrialLabel,trialLabel)
end
task.spawn(function() while task.wait(.65) do updatePickupVisuals();hideStars();updateWorldLabels() end end)
refresh(); send("sync"); task.delay(2,function() send("sync") end)
