if minetest.get_mapgen_setting("mg_name") ~= "singlenode" then
    return
end
local M=dofile(minetest.get_modpath("moomoo_mapgen").."/layout.lua")
local path=minetest.get_modpath("moomoo_mapgen")
local R=dofile(path.."/resources.lua")
local U=dofile(path.."/underground.lua")
dofile(path.."/bush.lua")
dofile(path.."/environment.lua")
local C={}
local names={air="air",stone="mcl_core:stone",dirt="mcl_core:dirt",grass="mcl_core:dirt_with_grass",
    snowy="mcl_core:dirt_with_grass_snow",sand="mcl_core:sand",sandstone="mcl_core:sandstone",
    water="mcl_core:water_source",bedrock="mcl_core:bedrock",tree="mcl_core:tree",
    leaves="mcl_core:leaves",spruce="mcl_core:sprucetree",needles="mcl_core:spruceleaves",
    iron="mcl_core:stone_with_iron",gold="mcl_core:stone_with_gold",coal="mcl_core:stone_with_coal",
    diamond="mcl_core:stone_with_diamond",
    cactus="mcl_core:cactus",bush="moomoo_mapgen:fruit_bush"}
minetest.register_on_mods_loaded(function()
    -- The agreed floor is a hard world limit, including Creative mode.
    local bedrock=minetest.registered_nodes["mcl_core:bedrock"]
    local groups=table.copy(bedrock.groups)
    groups.creative_breakable=nil
    minetest.override_item("mcl_core:bedrock",{
        groups=groups,diggable=false,can_dig=function() return false end,
    })
    for k,v in pairs(names) do
        if minetest.registered_nodes[v] then C[k]=minetest.get_content_id(v)
        else error("MooMoo mapgen: missing node "..v) end
    end
end)
mcl_mobs.moomoo_safe=function(pos)
    return pos and (pos.x*pos.x+(pos.z-40)^2<=400)
end
local biomes={plains="Plains",forest="Forest",snow="ColdTaiga",desert="Desert",river="MooRiver",lake="MooRiver",outside="MooOutside"}
mcl_mobs.custom_biomecheck=function(pos)
    if mcl_mobs.moomoo_safe(pos) then return "MooSpawn" end
    return biomes[M.column(math.floor(pos.x+0.5),math.floor(pos.z+0.5))]
end
local function generate(vm,data,data2,emin,emax,area,minp,maxp)
    for z=minp.z,maxp.z do for x=minp.x,maxp.x do
        local b,h,w=M.column(x,z)
        local caves=U.column(M,x,z,h,w)
        local top=b=="snow" and C.snowy or b=="desert" and C.sand or w and C.sand or C.grass
        for y=minp.y,maxp.y do
            local c=C.air
            if b=="outside" then
                if y<=0 then c=C.water end
            elseif y<=U.floor then c=C.bedrock
            elseif U.is_cave(caves,y,h,w) then c=C.air
            elseif y<h-3 then c=C[U.ore(M,x,y,z)]
            elseif y<h then c=(b=="desert" or w) and C.sandstone or C.dirt
            elseif y==h then c=top
            elseif w and y<=w then c=C.water end
            local i=area:index(x,y,z);data[i]=c;data2[i]=0
        end
    end end
    local function place(x,y,z,c,replace)
        if x<minp.x or x>maxp.x or y<minp.y or y>maxp.y or z<minp.z or z>maxp.z then return end
        if not M.inside(x,z) then return end
        local b,h,w=M.column(x,z)
        if w or y<=h then return end
        if U.is_cave(U.column(M,x,z,h,w),h,h,w) then return end
        local i=area:index(x,y,z)
        if replace or data[i]==C.air then data[i]=c;data2[i]=0 end
    end
    -- Read anchors beyond this chunk, but write only within it. Trees and
    -- rocks remain continuous across chunk boundaries in any generation order.
    if minp.y<=24 and maxp.y>=0 then
        for gz=math.floor((minp.z-4)/7),math.floor((maxp.z+4)/7) do
        for gx=math.floor((minp.x-4)/7),math.floor((maxp.x+4)/7) do
            local plan=R.plan(M,gx,gz)
            if plan then
                for _,n in ipairs(plan.nodes) do
                    local trunk=n.name=="mcl_core:tree" or n.name=="mcl_core:sprucetree"
                    place(n.x,n.y,n.z,minetest.get_content_id(n.name),trunk)
                end
            end
        end end
    end
    return true,true
end
mcl_mapgen_core.register_generator("moomoo_world",generate,nil,9000,true)
assert(loadfile(path.."/regrowth.lua"))(M,R)
-- Hard horizontal boundary; keep the engine generation margin outside the arena.
local elapsed=0
minetest.register_globalstep(function(dt)
    elapsed=elapsed+dt
    if elapsed<0.25 then return end
    elapsed=0
    for _,p in ipairs(minetest.get_connected_players()) do
        local pos=p:get_pos()
        if not M.inside(pos.x,pos.z) then
            pos.x=math.max(M.min+1,math.min(M.max-1,pos.x))
            pos.z=math.max(M.min+1,math.min(M.max-1,pos.z))
            pos.y=math.max(pos.y, M.water+2)
            local _,h=M.column(math.floor(pos.x+0.5),math.floor(pos.z+0.5))
            pos.y=math.max(pos.y,h+2)
            p:set_pos(pos)
        end
    end
end)
