local DSS=game:GetService("DataStoreService")
local RunService=game:GetService("RunService")
local Catalog=require(game:GetService("ReplicatedStorage").ChromaticCatalog)
local Profiles={Data={}, Busy={}}
local live=not RunService:IsStudio() and game.GameId~=0
local store=live and DSS:GetDataStore("ChromaticIslesProfiles_v1")
local rank=live and DSS:GetOrderedDataStore("ChromaticIslesXP_v1")
local session=game.JobId
local function defaults()
    return {coins=150,xp=0,stars={},starsSpent=0,bonusStars=0,palette={['1']=true,['2']=true,['3']=true,['4']=true},brushes={['1']=true},brush=1,selectedColor=1,brushFinish=1,brushFinishes={["1"]=true},strokes=0,builds=0,sold=0,mission=1,stage=1,artistBag=true,rebirths=0,lifetimeXP=0,stageTargets={},powerCores={},equipped={Reservoir=1,Resin=1,Mixer=1},upgrades={Reservoir={["1"]=true},Resin={["1"]=true},Mixer={["1"]=true}},inventory={},loot={},pickupTimes={},trials={},fixerReady=false,diluentUses=0,receipts={},gallery={}}
end
local function copy(t)
    local out={}; for k,v in t do out[k]=type(v)=="table" and copy(v) or v end; return out
end
local function merge(data)
    if type(data)~="table" then return defaults() end
    local legacyStars=data.bonusStars==nil
    for k,v in defaults() do if type(data[k])~=type(v) then data[k]=v end end
    -- Rename prior equipment without losing purchases or the equipped tier.
    for old,new in {Trail="Reservoir",Aura="Resin",Trainer="Mixer"} do
        if type(data.upgrades[old])=="table" and data.upgrades[new]==nil then data.upgrades[new]=data.upgrades[old] end
        if data.equipped[old] and data.equipped[new]==nil then data.equipped[new]=data.equipped[old] end
        data.upgrades[old]=nil; data.equipped[old]=nil
    end
    local collected=0; for _,found in data.stars do if found then collected+=1 end end
    data.bonusStars=math.isfinite(data.bonusStars) and math.max(0,math.floor(data.bonusStars)) or 0
    if legacyStars and math.isfinite(data.stage) then
        for stage=1,math.clamp(math.floor(data.stage)-1,0,#Catalog.Stages) do data.bonusStars+=Catalog.StageStars(stage) end
    end
    data.starsSpent=math.isfinite(data.starsSpent) and math.clamp(math.floor(data.starsSpent),0,collected+data.bonusStars) or 0
    data.rebirths=math.clamp(math.floor(data.rebirths),0,10)
    if not math.isfinite(data.selectedColor) or data.selectedColor<1 or data.selectedColor%1~=0 then data.selectedColor=1 end
    for i=1,4 do data.palette[tostring(i)]=true end
    data.brushFinishes["1"]=true
    if not Catalog.BrushFinishes[data.brushFinish] or not data.brushFinishes[tostring(data.brushFinish)] then data.brushFinish=1 end
    local now=workspace:GetServerTimeNow()
    for key,expires in data.pickupTimes do
        if type(expires)~="number" or not math.isfinite(expires) or expires<=now or expires>now+76 then data.pickupTimes[key]=nil end
    end
    data.diluentUses=math.clamp(math.floor(data.diluentUses),0,3)
    data.lifetimeXP=math.max(data.lifetimeXP,data.xp)
    for _,category in {"Reservoir","Resin","Mixer"} do
        if type(data.upgrades[category])~="table" then data.upgrades[category]={["1"]=true} end
        if type(data.equipped[category])~="number" or not data.upgrades[category][tostring(data.equipped[category])] then data.equipped[category]=1 end
    end
    return data
end
-- Preserve legacy numeric coin receipts and recover durable kit grants after retries.
local function grantReceipt(data,grant)
    if type(grant)=="number" then
        data.coins+=grant
    elseif type(grant)=="table" then
        data.bonusStars+=(grant.stars or 0)
        for key,amount in grant.inventory or {} do
            data.inventory[key]=(data.inventory[key] or 0)+amount
        end
    end
end
local function reconcileReceipts(data,durable)
    for id,grant in durable or {} do
        if not data.receipts[id] then
            grantReceipt(data,grant)
            data.receipts[id]=grant
        end
    end
end
function Profiles.Load(player)
    if not live then Profiles.Data[player]=defaults(); return true end
    for attempt=1,3 do
        local ok,data=pcall(function()
            return store:UpdateAsync("User_"..player.UserId,function(old)
                if type(old)=="table" and old.session and old.session~=session and (old.lease or 0)>os.time() then return nil end
                local value=merge(old); value.session=session; value.lease=os.time()+180
                return value,{player.UserId}
            end)
        end)
        if ok and data then Profiles.Data[player]=data; return true end
        task.wait(attempt)
    end
    return false
end
function Profiles.Save(player,release)
    if not Profiles.Data[player] then return false end
    if not live then return true end
    while Profiles.Busy[player] do task.wait(.1) end
    Profiles.Busy[player]=true
    local data=Profiles.Data[player]; if not data then Profiles.Busy[player]=nil; return false end
    local snapshot=copy(data); snapshot.session=not release and session or nil; snapshot.lease=release and 0 or os.time()+180
    local ok,result=pcall(function()
        return store:UpdateAsync("User_"..player.UserId,function(old)
            if not old or old.session~=session then return nil end
            local value=copy(snapshot)
            reconcileReceipts(value,old.receipts)
            return value,{player.UserId}
        end)
    end)
    if ok and result then reconcileReceipts(data,result.receipts) end
    Profiles.Busy[player]=nil
    if ok and result then pcall(function() rank:UpdateAsync(tostring(player.UserId),function(old) return math.max(old or 0,snapshot.lifetimeXP,snapshot.xp) end) end) end
    return ok and result~=nil
end
function Profiles.Receipt(player,id,amount)
    if not live or not Profiles.Data[player] then return false end
    while Profiles.Busy[player] do task.wait(.1) end
    local data=Profiles.Data[player]; if not data then return false end
    Profiles.Busy[player]=true
    local snapshot=copy(data)
    local ok,result=pcall(function()
        return store:UpdateAsync("User_"..player.UserId,function(old)
            if not old or old.session~=session then return nil end
            local value=copy(snapshot)
            reconcileReceipts(value,old.receipts)
            if not value.receipts[id] then grantReceipt(value,amount); value.receipts[id]=amount end
            value.session=session; value.lease=os.time()+180
            return value,{player.UserId}
        end)
    end)
    if ok and result then reconcileReceipts(data,result.receipts) end
    Profiles.Busy[player]=nil
    return ok and result~=nil
end
function Profiles.Release(player)
    for i=1,3 do if Profiles.Save(player,true) then break end; task.wait(i) end
    Profiles.Data[player]=nil
end
return Profiles
