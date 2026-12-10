if minetest.get_mapgen_setting("mg_name") ~= "singlenode" then
    return
end
local M=dofile(minetest.get_modpath("moomoo_mapgen").."/layout.lua")
local C={}
local names={air="air",stone="mcl_core:stone",dirt="mcl_core:dirt",grass="mcl_core:dirt_with_grass",
    snowy="mcl_core:dirt_with_grass_snow",sand="mcl_core:sand",sandstone="mcl_core:sandstone",
    water="mcl_core:water_source",bedrock="mcl_core:bedrock",tree="mcl_core:tree",
    leaves="mcl_core:leaves",spruce="mcl_core:sprucetree",needles="mcl_core:spruceleaves",
    iron="mcl_core:stone_with_iron",gold="mcl_core:stone_with_gold",coal="mcl_core:stone_with_coal",
    cactus="mcl_core:cactus",apple="mcl_core:apple"}
minetest.register_on_mods_loaded(function()
    for k,v in pairs(names) do
        if minetest.registered_nodes[v] then C[k]=minetest.get_content_id(v)
        elseif k=="apple" then C[k]=minetest.get_content_id("mcl_core:leaves")
        else error("MooMoo mapgen: missing node "..v) end
    end
end)
local biomes={plains="Plains",forest="Forest",snow="ColdTaiga",desert="Desert",river="MooRiver",lake="MooRiver",outside="MooOutside"}
mcl_mobs.custom_biomecheck=function(pos)
    return biomes[M.column(math.floor(pos.x+0.5),math.floor(pos.z+0.5))]
end
local function generate(vm,data,data2,emin,emax,area,minp,maxp)
    for z=minp.z,maxp.z do for x=minp.x,maxp.x do
        local b,h,w=M.column(x,z)
        local top=b=="snow" and C.snowy or b=="desert" and C.sand or w and C.sand or C.grass
        for y=minp.y,maxp.y do
            local c=C.air
            if b=="outside" then
                if y<=0 then c=C.water end
            elseif y<=-24 then c=C.bedrock
            elseif y<h-3 then
                c=C.stone
                local r=M.hash(x+y*31,z-y*19,8)
                if r<0.012 then c=C.coal elseif r<0.018 then c=C.iron elseif r<0.020 then c=C.gold end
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
        local i=area:index(x,y,z)
        if replace or data[i]==C.air then data[i]=c;data2[i]=0 end
    end
    -- Read anchors beyond this chunk, but write only within it. Trees and
    -- rocks remain continuous across chunk boundaries in any generation order.
    if minp.y<=24 and maxp.y>=0 then
        for gz=math.floor((minp.z-4)/7),math.floor((maxp.z+4)/7) do
        for gx=math.floor((minp.x-4)/7),math.floor((maxp.x+4)/7) do
            local x=gx*7+math.floor(M.hash(gx,gz,10)*5)
            local z=gz*7+math.floor(M.hash(gx,gz,11)*5)
            local b,h,w=M.column(x,z)
            local r=M.hash(gx,gz,12)
            if M.inside(x,z) and not w and math.abs(z)>12 and x*x+(z-40)^2>196 then
                local density=b=="forest" and 0.72 or b=="snow" and 0.35 or b=="plains" and 0.13 or 0
                if r<density then
                    local pine=b=="snow"; local height=pine and 6 or 4
                    for dy=height-2,height+1 do
                        local rad=dy==height+1 and 1 or 2
                        for dz=-rad,rad do for dx=-rad,rad do
                            if math.abs(dx)+math.abs(dz)<=rad+1 then
                                place(x+dx,h+dy,z+dz,pine and C.needles or C.leaves,false)
                            end
                        end end
                    end
                    for dy=1,height do place(x,h+dy,z,pine and C.spruce or C.tree,true) end
                elseif b=="desert" and r<0.16 then
                    for dy=1,2 do place(x,h+dy,z,C.cactus,false) end
                elseif r>0.84 then
                    local ore=M.hash(gx,gz,13)
                    local rock=ore<0.12 and C.gold or ore<0.35 and C.iron or C.stone
                    for dz=-1,1 do for dx=-1,1 do
                        if math.abs(dx)+math.abs(dz)<=1 then place(x+dx,h+1,z+dz,rock,false) end
                    end end
                    place(x,h+2,z,C.stone,false)
                end
            end
        end end
    end
    return true,true
end
mcl_mapgen_core.register_generator("moomoo_world",generate,nil,9000,true)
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
