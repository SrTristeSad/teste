-- Surface daylight and turbid water. Keep water node IDs and mechanics.
local function muddy_tiles(tiles)
    local copy=table.copy(tiles)
    for i,tile in ipairs(copy) do
        if type(tile)=="string" then
            copy[i]=tile.."^[colorize:#68764C:190"
        elseif type(tile)=="table" and tile.name then
            tile.name=tile.name.."^[colorize:#68764C:190"
        end
    end
    return copy
end
for _,name in ipairs({"mcl_core:water_source","mcl_core:water_flowing"}) do
    local def=minetest.registered_nodes[name]
    if def then
        minetest.override_item(name,{
            tiles=muddy_tiles(def.tiles or {}),
            special_tiles=muddy_tiles(def.special_tiles or {}),
            post_effect_color={a=160,r=58,g=70,b=42},
        })
    end
end
local function daylight()
    if math.abs(minetest.get_timeofday()-0.5)>0.0001 then
        minetest.set_timeofday(0.5)
    end
end
minetest.after(0,daylight)
minetest.register_on_joinplayer(function() daylight() end)
local elapsed=0
minetest.register_globalstep(function(dt)
    elapsed=elapsed+dt
    if elapsed>=1 then elapsed=0;daylight() end
end)
