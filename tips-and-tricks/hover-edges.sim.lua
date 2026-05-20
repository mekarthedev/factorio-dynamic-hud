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

local research_progress_size = {w = 4, h = 2.2}
local research_progress = add_ui_sprite(own"mock-research-progress", {
    viewport.w/2-research_progress_size.w/2,
    -viewport.h/2+research_progress_size.h/2,
})
local minimap_size = {w = 4, h = 3.94}
local minimap = add_ui_sprite(own"mock-minimap", {
    viewport.w/2-minimap_size.w/2,
    research_progress.position.y + research_progress_size.h/2 + minimap_size.h/2,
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
    research_progress.render_object.visible = show
    minimap.render_object.visible = show
    toolbar.render_object.visible = show
    quickbar.render_object.visible = show
    shortcuts.render_object.visible = show
end

local tick = 0
local move_cursor = nil
local cursor_initial_position = {sim.camera_position.x + 2, sim.camera_position.y}
sim.hide_cursor = false
sim.camera_player_cursor_position = cursor_initial_position
-- Workaround for control press notifications not rendered properly in the first cycle.
sim.move_cursor{position = cursor_initial_position}
show_all(false)

script.on_event(defines.events.on_tick, function ()
    tick = tick + 1

    if tick == 1*60 then
        move_cursor = {
            target = {sim.camera_position.x - viewport.w/3, sim.camera_position.y + viewport.h/2},
            on_finish = function ()
                toolbar.render_object.visible = true
                move_cursor = {
                    target = {sim.camera_position.x, sim.camera_position.y + 2},
                    on_finish = function () tick = 1000 end
                }
            end
        }
    end
    if tick - 1000 == 1 then
        move_cursor = {
            target = {sim.camera_position.x, sim.camera_position.y + viewport.h/2},
            on_finish = function ()
                quickbar.render_object.visible = true
                move_cursor = {
                    target = {sim.camera_position.x, sim.camera_position.y + 2},
                    on_finish = function () tick = 2000 end
                }
            end
        }
    end
    if tick - 2000 == 1 then
        move_cursor = {
            target = {sim.camera_position.x + viewport.w/3, sim.camera_position.y + viewport.h/2},
            on_finish = function ()
                shortcuts.render_object.visible = true
                move_cursor = {
                    target = cursor_initial_position,
                    on_finish = function () tick = 3000 end
                }
            end
        }
    end
    if tick - 3000 == 2*60 then
        show_all(false)
    end

    if tick - 3000 == 2*60+30 then
        move_cursor = {
            target = {sim.camera_position.x + viewport.w/4, sim.camera_position.y - viewport.h/2},
            on_finish = function ()
                research_progress.render_object.visible = true
                move_cursor = {
                    target = {sim.camera_position.x + 6, sim.camera_position.y - 1},
                    on_finish = function () tick = 4000 end
                }
            end
        }
    end
    if tick - 4000 == 1 then
        move_cursor = {
            target = {sim.camera_position.x + viewport.w/2, sim.camera_position.y},
            on_finish = function ()
                minimap.render_object.visible = true
                move_cursor = {
                    target = cursor_initial_position, on_finish = function () tick = 5000 end
                }
            end
        }
    end
    if tick - 5000 == 2*60 then
        show_all(false)
    end

    if tick - 5000 == 2*60+30 then
        move_cursor = {
            target = {sim.camera_position.x, sim.camera_position.y - viewport.h/2},
            on_finish = function ()
                show_all(true)
                move_cursor = {
                    target = cursor_initial_position, on_finish = function () tick = 6000 end
                }
            end
        }
    end
    if tick - 6000 == 2*60 then
        show_all(false)
    end

    if tick - 6000 == 3*60 then
        tick = 0
    end

    if move_cursor then
        if sim.move_cursor{position = move_cursor.target, speed = move_cursor.speed} then
            local old_move_cursor = move_cursor
            move_cursor = nil
            if old_move_cursor.on_finish then
                old_move_cursor.on_finish()
            end
        end
    end
end)
