-- MooMoo fauna policy. Loaded at the end of mcl_mobs/init.lua.
local allowed = {
    ["mobs_mc:pig"] = true,
    ["mobs_mc:cow"] = true,
    ["mobs_mc:wolf"] = true,
    ["mobs_mc:fox"] = true,
    ["mobs_mc:cod"] = true,
    ["mobs_mc:salmon"] = true,
    ["mobs_mc:tropical_fish"] = true,
}
local register = mcl_mobs.register_mob
local spawn = mcl_mobs.spawn_setup
local egg = mcl_mobs.register_egg

function mcl_mobs.register_mob(name, def)
    -- Copy before upstream registration mutates the definition.
    local fox = name == "mobs_mc:wolf" and table.copy(def) or nil
    if allowed[name] then
        -- Preserve feeding/breeding and milk, not ownership or mounts.
        if name == "mobs_mc:wolf" then
            def.on_rightclick = nil
            def.follow = nil
        elseif name == "mobs_mc:pig" then
            def.on_rightclick = function(self, clicker)
                if clicker and clicker:is_player() then
                    self:feed_tame(clicker, 1, true, false)
                end
            end
            def.on_breed = function(parent1)
                mcl_mobs.spawn_child(parent1.object:get_pos(), parent1.name)
                return false
            end
            def.after_activate = nil
        end
        local previous = def.after_activate
        def.after_activate = function(self, ...)
            self.owner = ""
            self.tamed = false
            if name == "mobs_mc:pig" then
                self.saddle = nil
                self.driver = nil
            end
            if previous then previous(self, ...) end
        end
    end
    register(name, def)
    if not allowed[name] then
        -- Keep compatibility registrations for recipes and old saves, but
        -- never let these mobs become active or execute their AI.
        local entity = minetest.registered_entities[name]
        entity.on_activate = function(self)
            local object = self.object
            minetest.after(0, function()
                if object:get_pos() then object:remove() end
            end)
        end
        entity.on_step = function(self) self.object:remove() end
        entity.on_punch = function() end
        entity.on_rightclick = function() end
        mcl_mobs.spawning_mobs[name] = nil
    end
    if fox then
        fox.description = "Raposa"
        fox.textures = {{"mobs_mc_wolf.png^[multiply:#D88B42"}}
        fox.visual_size = {x = 0.75, y = 0.75}
        fox.passive = true
        fox.group_attack = false
        fox.spawn_in_group = 2
        fox.attacks_monsters = false
        fox.attack_animals = false
        fox.specific_attack = nil
        fox.on_rightclick = nil
        fox.after_activate = function(self) self.owner = ""; self.tamed = false end
        fox.follow = nil
        fox.sounds = {}
        fox.walk_velocity = 2.5
        fox.run_velocity = 4
        register("mobs_mc:fox", fox)
    end
end

function mcl_mobs:spawn_setup(def)
    if not allowed[def.name] then return end
    local fox = def.name == "mobs_mc:wolf" and table.copy(def) or nil
    spawn(self, def)
    if fox then
        fox.name = "mobs_mc:fox"
        fox.chance = 160
        fox.aoc = 3
        spawn(self, fox)
    end
end

function mcl_mobs.register_egg(name, ...)
    if not allowed[name] then return end
    egg(name, ...)
    if name == "mobs_mc:wolf" then
        egg("mobs_mc:fox", "Raposa", "#D88B42", "#F6E8D5", 0)
    end
end
