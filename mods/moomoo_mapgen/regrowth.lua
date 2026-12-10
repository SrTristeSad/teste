-- Persistent regrowth of natural surface resources, without replacing builds.
local M,R=...
local storage=minetest.get_mod_storage()
local pending=minetest.deserialize(storage:get_string("resource_regrowth"),true) or {}
local delay={tree=180,rock=120,cactus=120,bush=60}
local function save() storage:set_string("resource_regrowth",minetest.serialize(pending)) end
local function equivalent(expected,actual)
    return expected==actual or (expected=="moomoo_mapgen:fruit_bush" and actual=="moomoo_mapgen:empty_bush")
end
minetest.register_on_dignode(function(pos,oldnode,digger)
    if not M.inside(pos.x,pos.z) then return end
    for gz=math.floor((pos.z-4)/7),math.floor((pos.z+4)/7) do
        for gx=math.floor((pos.x-4)/7),math.floor((pos.x+4)/7) do
            local plan=R.plan(M,gx,gz)
            if plan then
                for _,n in ipairs(plan.nodes) do
                    if n.x==pos.x and n.y==pos.y and n.z==pos.z and equivalent(n.name,oldnode.name) then
                        local k=gx..":"..gz
                        pending[k]={gx=gx,gz=gz,due=os.time()+delay[plan.kind]}
                        save()
                        return
                    end
                end
            end
        end
    end
end)
local function restore(plan)
    local ground=minetest.get_node_or_nil({x=plan.x,y=plan.h,z=plan.z})
    if not ground then return false end
    local b=M.column(plan.x,plan.z)
    local expected=b=="snow" and "mcl_core:dirt_with_grass_snow" or b=="desert" and "mcl_core:sand" or "mcl_core:dirt_with_grass"
    if ground.name~=expected then return false end
    local missing={}
    for _,n in ipairs(plan.nodes) do
        local pos={x=n.x,y=n.y,z=n.z}
        local node=minetest.get_node_or_nil(pos)
        if not node or node.name=="ignore" or minetest.is_protected(pos,"") then return false end
        if node.name=="air" then
            -- Avoid regrowth into a player or animal.
            if #minetest.get_objects_inside_radius(pos,0.8)>0 then return false end
            missing[#missing+1]=n
        elseif not equivalent(n.name,node.name) then return false end
    end
    for _,n in ipairs(missing) do minetest.set_node({x=n.x,y=n.y,z=n.z},{name=n.name}) end
    return true
end
local elapsed=0
minetest.register_globalstep(function(dt)
    elapsed=elapsed+dt
    if elapsed<5 then return end
    elapsed=0
    local now=os.time()
    local changed=false
    local count=0
    for k,v in pairs(pending) do
        if v.due<=now then
            local plan=R.plan(M,v.gx,v.gz)
            if not plan or restore(plan) then pending[k]=nil
            else v.due=now+30 end
            changed=true; count=count+1
            if count>=32 then break end
        end
    end
    if changed then save() end
end)
