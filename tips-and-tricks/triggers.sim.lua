local sim = game.simulation
local player = sim.create_test_player{name="Engineer"}
sim.camera_player = player
sim.camera_position = {0, -0.5}

local function own(name)
    return "dynamic-hud_" .. name
end

local function add_ui_sprite(name, position)
    return {
        render_object = rendering.draw_sprite{
            sprite = name,
            surface = player.surface,
            target = {
                sim.camera_position.x + position[1],
                sim.camera_position.y + position[2],
            }
        },
        position = { x = position[1], y = position[2] },
    }
end

-- Note: coordinate values are in tiles.
local viewport = {w = 22, h = 11}

local minimap_size = {w = 4, h = 3.94}
local minimap = add_ui_sprite(own"mock-minimap", {
    viewport.w/2-minimap_size.w/2,
    -viewport.h/2+minimap_size.h/2,
})
local quickbar_size = {w = 7.3, h = 1.5}
local quickbar_offset = -0.35
local quickbar = add_ui_sprite(own"mock-quickbar", {
    quickbar_offset,
    viewport.h/2-quickbar_size.h/2
})
local toolbar_size = {w = 2.95, h = 1.5}
local toolbar = add_ui_sprite(own"mock-toolbar", {
    quickbar.position.x - quickbar_size.w/2 - toolbar_size.w/2,
    quickbar.position.y
})
local shortcuts_size = {w = 2.88, h = 1.5}
local shortcuts = add_ui_sprite(own"mock-shortcuts", {
    quickbar.position.x + quickbar_size.w/2 + shortcuts_size.w/2,
    quickbar.position.y
})

local function show_all(show)
    minimap.render_object.visible = show
    toolbar.render_object.visible = show
    quickbar.render_object.visible = show
    shortcuts.render_object.visible = show
end

local enemy = player.surface.create_entity{name = "medium-biter", position = {-5, 0}, force = "neutral"}
enemy.commandable.set_command{type = defines.command.stop}
local car = player.surface.create_entity{name = "car", position = {2, 0}, force = "player"}
player.insert("pistol")
player.insert("piercing-rounds-magazine")

local tick = 0
local move_cursor = nil
local cursor_initial_position = {sim.camera_position.x + 2, sim.camera_position.y}
sim.hide_cursor = false
sim.camera_player_cursor_position = cursor_initial_position
-- Workaround for control press notifications not rendered properly in the first cycle.
sim.move_cursor{position = cursor_initial_position}
show_all(false)

local dbg_walk_log = {}

script.on_event(defines.events.on_tick, function ()
    tick = tick + 1

    if tick == 1*60 then
        move_cursor = {
            target = enemy.position,
            on_finish = function () tick = 1000 end
        }
    end

    if tick - 1000 == 1 then
        player.shooting_state = {state = defines.shooting.shooting_selected, position = enemy.position}
        toolbar.render_object.visible = true
    end
    if tick - 1000 == 2 then
        player.shooting_state = {state = defines.shooting.not_shooting, position = enemy.position}
        move_cursor = {
            target = {-2.5, 1.5},
            on_finish = function () tick = 2000 end
        }
    end
    if tick - 2000 == 1*60 then
        toolbar.render_object.visible = false
    end

    if tick - 2000 == 1*60+60 then
        sim.control_press{control = "quick-bar-button-1", notify = true}
        player.cursor_stack.set_stack{name = "small-electric-pole", count = 51}
        quickbar.render_object.visible = true
    end
    if tick - 2000 == 1*60+2*60 then
        player.cursor_stack.set_stack(nil)
    end
    if tick - 2000 == 5*60 then
        quickbar.render_object.visible = false
    end

    if tick - 2000 == 6*60 then
        sim.control_press{control = "toggle-driving", notify = true}
        minimap.render_object.visible = true
    end
    if tick - 2000 == 8*60 then
        sim.control_press{control = "toggle-driving", notify = true}
        player.character.teleport{0, 0}
        minimap.render_object.visible = false
    end

    if tick - 2000 == 9*60 then
        tick = 0
    end

    if move_cursor then
        if sim.move_cursor{position = move_cursor.target, speed = move_cursor.speed} then
            local old = move_cursor
            move_cursor = nil
            if old.on_finish then
                old.on_finish()
            end
        end
    end
end)
