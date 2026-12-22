-- Native Roblox terrain art for a place where the Blender kit has not yet been imported.
-- Keep floor raycast targets identical; BuildIslandTerrain.lua can replace these parts later.
local world=workspace.ChromaticWorld
local oldRock={RockBase=true,LowerRock=true,BottomRock=true,UpperCliff=true,LowerCliff=true,Core=true,Stone=true,Pillar=true}
local profiles={
    Atelier={kind='Terraced',width=.97,taper=.65,depth=.82}, Forest={kind='Organic',width=1.01,taper=.59,depth=1.05},
    Coral={kind='Reef',width=.97,taper=.78,depth=.78}, Garden={kind='Crystal',width=.92,taper=.55,depth=1.12},
    Observatory={kind='Terraced',width=.94,taper=.50,depth=.90}, Emerald={kind='Organic',width=1.02,taper=.65,depth=1},
    Ruby={kind='Crystal',width=.94,taper=.50,depth=1.12}, Citadel={kind='Terraced',width=.94,taper=.64,depth=.90},
    Glass={kind='Reef',width=.96,taper=.66,depth=.94}, Amber={kind='Basalt',width=1,taper=.73,depth=.94},
    Nebula={kind='Organic',width=.98,taper=.71,depth=.91}, Wind={kind='Crystal',width=.92,taper=.51,depth=1.06},
    Crown={kind='Terraced',width=.96,taper=.60,depth=1.05},
}
local count=0
for _,m in world.Islands:GetDescendants() do
    if not m:IsA('Model') or not m.PrimaryPart or m:FindFirstChild('TerrainArt') then continue end
    local style=profiles[m:GetAttribute('Biome')];if not style then continue end
    local floor=m.PrimaryPart;local top=floor.Position.Y-floor.Size.Y/2
    local rocks={};local bottom=top-8;local color
    for _,p in m:GetChildren() do
        if p:IsA('BasePart') and not p.CanCollide and oldRock[p.Name] then
            color=color or p.Color;bottom=math.min(bottom,p.Position.Y-p.Size.Y/2);table.insert(rocks,p)
        end
    end
    if #rocks==0 then continue end
    local depth=m:GetAttribute('TerrainDepth') or top+floor.Size.Y-bottom
    m:SetAttribute('TerrainDepth',depth);m:SetAttribute('TerrainRockColor',color)
    for _,p in rocks do p:Destroy() end
    local total=math.max(5,(depth-floor.Size.Y)*style.depth)
    local w,d=floor.Size.X,floor.Size.Z
    local function rock(name,size,offset,shape,rotation,tint)
        local p=Instance.new('Part');p.Name=name;p.Size=size;p.CFrame=CFrame.new(floor.Position.X,top,floor.Position.Z)*CFrame.new(offset)*rotation
        local halfY=(math.abs(p.CFrame.RightVector.Y)*size.X+math.abs(p.CFrame.UpVector.Y)*size.Y+math.abs(p.CFrame.LookVector.Y)*size.Z)*.5
        local overlap=p.Position.Y+halfY-top
        if overlap>0 then p.Position-=Vector3.new(0,overlap,0) end
        p.Shape=shape;p.Color=color:Lerp(tint or Color3.fromRGB(45,50,77),name=='LowerRock' and .22 or .04)
        p.Material=Enum.Material.SmoothPlastic;p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.CastShadow=name=='RockBase';p.Parent=m
    end
    local cyl=Enum.PartType.Cylinder;local ball=Enum.PartType.Ball;local block=Enum.PartType.Block
    local vertical=CFrame.Angles(0,0,math.pi/2)
    if style.kind=='Organic' or style.kind=='Reef' then
        rock('RockBase',Vector3.new(total*.36,w*style.width,d*style.width),Vector3.new(0,-total*.18,0),cyl,vertical)
        rock('LowerRock',Vector3.new(w*style.taper,total*.87,d*.65),Vector3.new(w*.06,-total*.55,-d*.05),ball,CFrame.Angles(.12,0,.15))
        if style.kind=='Reef' then
            rock('BottomRock',Vector3.new(w*.63,total*.22,d*.65),Vector3.new(-w*.08,-total*.66,d*.08),ball,CFrame.identity,Color3.fromRGB(110,119,166))
        end
    elseif style.kind=='Crystal' then
        rock('RockBase',Vector3.new(total*.34,w*.95,d*.95),Vector3.new(0,-total*.15,0),cyl,vertical)
        rock('LowerRock',Vector3.new(w*style.taper,total*.81,d*.47),Vector3.new(0,-total*.51,0),block,CFrame.Angles(.15,math.pi/4,.20))
        rock('BottomRock',Vector3.new(w*.22,total*.68,d*.22),Vector3.new(w*.09,-total*.66,-d*.07),block,CFrame.Angles(-.24,.7,-.26))
    elseif style.kind=='Basalt' then
        rock('RockBase',Vector3.new(total*.45,w*.98,d*.98),Vector3.new(0,-total*.2,0),cyl,vertical)
        rock('LowerRock',Vector3.new(w*.56,total*.70,d*.61),Vector3.new(w*.08,-total*.48,0),block,CFrame.Angles(.08,.39,-.12))
        rock('BottomRock',Vector3.new(w*.35,total*.58,d*.44),Vector3.new(-w*.17,-total*.48,d*.04),block,CFrame.Angles(-.12,-.32,.08))
    else
        rock('RockBase',Vector3.new(total*.35,w*style.width,d*style.width),Vector3.new(0,-total*.16,0),cyl,vertical)
        rock('LowerRock',Vector3.new(total*.39,w*style.taper,d*style.taper),Vector3.new(0,-total*.47,0),cyl,vertical)
        rock('BottomRock',Vector3.new(total*.25,w*.35,d*.35),Vector3.new(0,-total*.78,0),cyl,vertical)
    end
    count+=1
end
game:GetService('ChangeHistoryService'):SetWaypoint('Sculpted native island terrain')
return {islands=count}
