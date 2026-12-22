-- Static biome dressing. Existing paintable collision parts retain their positions and sizes.
local world=workspace.ChromaticWorld
local function rgb(r,g,b) return Color3.fromRGB(r,g,b) end
local themes={
    Atelier={cap=rgb(136,205,158),rock=rgb(83,113,132),accent=rgb(236,186,105),style="Terrace"},
    Forest={cap=rgb(112,180,118),rock=rgb(71,106,89),accent=rgb(244,192,112),style="Grove"},
    Coral={cap=rgb(239,178,157),rock=rgb(154,91,122),accent=rgb(245,102,146),style="Reef"},
    Garden={cap=rgb(167,171,225),rock=rgb(95,98,164),accent=rgb(195,225,255),style="Crystal"},
    Observatory={cap=rgb(124,192,213),rock=rgb(65,92,137),accent=rgb(255,204,108),style="Orrery"},
    Emerald={cap=rgb(95,199,146),rock=rgb(42,122,105),accent=rgb(190,241,134),style="Grove"},
    Ruby={cap=rgb(201,127,128),rock=rgb(126,56,80),accent=rgb(255,154,122),style="Crystal"},
    Citadel={cap=rgb(186,187,208),rock=rgb(80,83,116),accent=rgb(236,203,137),style="Arch"},
    Glass={cap=rgb(110,214,213),rock=rgb(47,113,151),accent=rgb(154,241,239),style="Reef"},
    Amber={cap=rgb(192,134,94),rock=rgb(92,55,68),accent=rgb(255,166,72),style="Vent"},
    Nebula={cap=rgb(157,132,215),rock=rgb(70,56,124),accent=rgb(221,160,255),style="Orrery"},
    Wind={cap=rgb(155,205,225),rock=rgb(72,109,151),accent=rgb(241,230,169),style="Wind"},
    Crown={cap=rgb(229,209,166),rock=rgb(116,100,162),accent=rgb(255,221,126),style="Arch"},
}
local first={['Ateliê']='Atelier',['Bosque Prisma']='Forest',['Costa Coral']='Coral',['Jardim Celeste']='Garden',['Observatório']='Observatory'}
local function biome(model)
    if first[model.Name] then return first[model.Name] end
    if model.Name:find('Esmeralda') then return 'Emerald' end
    if model.Name:find('Rubi') then return 'Ruby' end
    if model.Name:find('Cidadela') then return 'Citadel' end
    local stage=tonumber(model.Parent.Name:match('Stage_(%d+)'))
    if stage then
        if stage<=10 then return 'Glass' end
        if stage<=12 then return 'Amber' end
        if stage<=14 then return 'Nebula' end
        if stage<=16 then return 'Wind' end
        return 'Crown'
    end
end

local function piece(parent,name,size,frame,color,shape,material)
    local part=Instance.new('Part');part.Name=name;part.Size=size;part.CFrame=frame;part.Color=color
    part.Material=material or Enum.Material.SmoothPlastic
    part.Anchored=true;part.CanCollide=false;part.CanQuery=false;part.CanTouch=false;part.CastShadow=false
    if shape then part.Shape=shape end
    part.Parent=parent;return part
end
local function marker(parent,theme,origin,scale)
    local group=Instance.new('Model',parent);group.Name=theme.style
    local function p(name,size,offset,color,shape,rotation,material)
        return piece(group,name,size*scale,CFrame.new(origin+offset*scale)*(rotation or CFrame.identity),color,shape,material)
    end
    local V=Vector3.new;local cylinder=Enum.PartType.Cylinder;local ball=Enum.PartType.Ball
    local up=CFrame.Angles(0,0,math.pi/2)
    local style=theme.style;local a=theme.accent;local r=theme.rock
    if style=='Reef' then
        for i=-1,1 do
            local height=4.4-math.abs(i)*1.4
            p('Coral branch',V(height,1,1),V(i*1.35,height*.46,0),a,cylinder,CFrame.Angles(0,0,math.pi/2-i*.38))
            p('Coral growth',V(1.6,1.6,1.6),V(i*1.7,height,0),a:Lerp(theme.cap,.35),ball)
        end
    elseif style=='Vent' then
        for i=-1,1 do
            local h=3.9-math.abs(i)*1.15
            p('Basalt chimney',V(h,1.7,1.7),V(i*1.7,h/2,0),r,cylinder,up,Enum.Material.Basalt)
            p('Hot rim',V(.35,1.9,1.9),V(i*1.7,h,0),a,cylinder,up,Enum.Material.Neon)
        end
    elseif style=='Orrery' then
        p('Celestial sphere',V(3.1,3.1,3.1),V(0,3.8,0),a,ball,nil,Enum.Material.SmoothPlastic)
        for i=0,5 do
            local angle=i*math.pi/3
            p('Orbital frame',V(2.5,.23,.28),V(math.cos(angle)*2.2,3.8+math.sin(angle)*.75,math.sin(angle)*2.2),r,nil,CFrame.Angles(0,-angle-math.pi/2,.12))
        end
        p('Stand',V(3,1.25,1.25),V(0,1.5,0),r,cylinder,up)
    elseif style=='Wind' then
        p('Wind spire',V(6,.8,.8),V(0,3,0),r,cylinder,up)
        for i=1,3 do
            local angle=i*math.pi*2/3
            p('Fixed sail',V(.25,2.9,1.15),V(math.cos(angle)*1.2,5,math.sin(angle)*1.2),a,nil,CFrame.Angles(0,-angle,math.rad(23)))
        end
    elseif style=='Arch' then
        for i=-1,1,2 do
            p('Column',V(5,1.25,1.25),V(i*2,2.5,0),r,cylinder,up)
            p('Capital',V(.4,1.9,1.9),V(i*2,5,0),a,cylinder,up)
        end
        p('Lintel',V(5,.6,1.3),V(0,5.5,0),a)
        p('Crest',V(1.3,1.3,1.3),V(0,6.5,0),theme.cap,nil,CFrame.Angles(.7,.7,.7))
    elseif style=='Grove' then
        p('Trunk',V(3,.65,.65),V(0,1.5,0),r,cylinder,up)
        for i=-1,1 do
            p('Leaf',V(2.5,3.1,2.5),V(i*1.3,3.3-math.abs(i)*.45,0),theme.cap:Lerp(a,.18+math.abs(i)*.12),ball)
        end
    elseif style=='Crystal' then
        for i=-1,1 do
            local h=5-math.abs(i)*1.45
            p('Mineral spire',V(1.4,h,1.4),V(i*1.35,h*.45,0),a:Lerp(theme.cap,math.abs(i)*.3),nil,CFrame.Angles(i*.13,math.pi/4,i*.24),Enum.Material.Glass)
        end
    else
        p('Foundation',V(.35,3.4,3.4),V(0,.18,0),r,cylinder,up)
        p('Pigment vessel',V(2.5,1.4,1.4),V(0,1.55,0),a,cylinder,up)
        p('Top',V(1.5,1.5,1.5),V(0,3.1,0),theme.cap,ball)
    end
end

local old=world:FindFirstChild('BiomeScenery');if old then old:Destroy() end
local scenery=Instance.new('Folder',world);scenery.Name='BiomeScenery'
local count=0
local islands=world.Islands:GetDescendants()
local islandModels={}
for _,model in islands do
    if not model:IsA('Model') or not model.PrimaryPart or not model.PrimaryPart:GetAttribute('PaintSurface') then continue end
    local name=biome(model);if not name then continue end
    local theme=themes[name];local floor=model.PrimaryPart
    model:SetAttribute('Biome',name)
    table.insert(islandModels,model)
    floor.Color=theme.cap;floor.Material=Enum.Material.SmoothPlastic
    -- Small walkable scallops break up rectangular shorelines outside the main course axis.
    -- They have real queryable collision and never overlap the required altitude route.
    local rim=model:FindFirstChild('BiomeRim');if rim then rim:Destroy() end
    if floor.Size.X>=30 and floor.Size.Z>=30 and model.Parent.Parent.Name~='AltitudeCourses' then
        rim=Instance.new('Folder',model);rim.Name='BiomeRim'
        local wingCount=(name=='Forest' or name=='Coral' or name=='Glass' or name=='Nebula') and 2 or 1
        for i=1,wingCount do
            local diameter=math.min(13,floor.Size.X*.34,floor.Size.Z*.25)
            local x=wingCount==1 and 0 or (i-1.5)*floor.Size.X*.45
            local z=floor.Size.Z/2-diameter*.30
            local part=piece(rim,'PaintableShore',Vector3.new(floor.Size.Y,diameter,diameter),CFrame.new(floor.Position+Vector3.new(x,.035,z))*CFrame.Angles(0,0,math.pi/2),theme.cap,Enum.PartType.Cylinder)
            part.CanCollide=true;part.CanQuery=true;part:SetAttribute('PaintSurface',true)
        end
    end
    for _,p in model:GetChildren() do
        if p:IsA('BasePart') and not p.CanCollide and ({RockBase=true,LowerRock=true,BottomRock=true,UpperCliff=true,LowerCliff=true,Core=true,Stone=true,Pillar=true})[p.Name] then
            p.Color=theme.rock:Lerp(Color3.new(.1,.12,.2),p.Name=='BottomRock' and .24 or .05)
        end
    end
    -- Edge landmarks avoid the authored route, star locations and landing positions.
    local entrance=first[model.Name] or model.Name=='Entrance' or model.Name=='Terrace_1' or model.Name:find('Entrada') or model.Name:find('Vale') or model.Name:find('Praça')
    if entrance and floor.Size.X>=24 and floor.Size.Z>=24 then
        local side=count%2==0 and 1 or -1
        local origin=floor.Position+Vector3.new(side*(floor.Size.X*.38),floor.Size.Y*.5,-floor.Size.Z*.40)
        marker(scenery,theme,origin,math.clamp(math.min(floor.Size.X,floor.Size.Z)/48,.65,1.2))
        count+=1
    end
end
-- Keep the tree models in the woodland and studio. Other regions receive their own silhouettes.
local replacements=world:FindFirstChild('BiomeTreeReplacements') or Instance.new('Folder',world)
replacements.Name='BiomeTreeReplacements'
local byIsland={}
local replaced=0
for _,tree in world:GetDescendants() do
    if not tree:IsA('Model') or tree.Name~='PrismTree' then continue end
    local pos=tree:GetPivot().Position
    local nearest,distance=nil,math.huge
    for _,island in islandModels do
        local floor=island.PrimaryPart
        local relative=floor.CFrame:PointToObjectSpace(pos)
        if math.abs(relative.X)<=floor.Size.X/2+1 and math.abs(relative.Z)<=floor.Size.Z/2+1 and math.abs(relative.Y)<8 and relative.Magnitude<distance then
            nearest=island;distance=relative.Magnitude
        end
    end
    if not nearest then continue end
    local themeName=nearest:GetAttribute('Biome')
    if themeName=='Atelier' or themeName=='Forest' or themeName=='Emerald' then continue end
    local index=(byIsland[nearest] or 0)+1;byIsland[nearest]=index
    if index%2==1 then marker(replacements,themes[themeName],pos,.83) end
    tree:Destroy();replaced+=1
end
game:GetService('ChangeHistoryService'):SetWaypoint('Chromatic biome scenery')
return {landmarks=count,styles=13,replacedTrees=replaced}
