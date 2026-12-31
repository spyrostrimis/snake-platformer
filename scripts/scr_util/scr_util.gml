/// Tile collision shared by the snake and the enemies. The level is a grid of tile types
/// (obj_game.grid); the GameMaker tilemap only draws it.

#macro TILE 32
#macro PICKUP_X 18       // an item is taken when the snake's middle is this near it, side to side
#macro PICKUP_Y 20       // ...and up and down
#macro BODY_MAX 9        // the longest a snake looks, in pieces of body, however many letters it has eaten
#macro T_EMPTY 0
#macro T_SOLID 1
#macro T_ONEWAY 2
#macro T_SPIKES 3
#macro T_CRACK 4
#macro T_SPEED 5        // a speed block: only a snake flung by SNUG-ATTACK is fast enough to smash it
#macro T_PIPE 6         // a fire pipe's machine (obj_firepipe draws it): solid, snakes stand on it

#macro PARRY_WIND 6      // Parry: frames of wind-up while the tail swings round (0.1 s, not safe yet)...
#macro PARRY_TIME 18     // ...frames the tail shield then stays up (0.3 s: it's about timing)...
#macro PARRY_SAFE 12     // ...frames it stays safe after the shield drops, if the shield blocked a hit (0.2 s)...
#macro PARRY_CD 30       // ...and the wait after the shield drops before the next parry

/// Tile type at grid cell (_tx, _ty). The level's sides are walls; above and below are open.
function grid_type(_tx, _ty)
{
    var _g = obj_game;
    if (_tx < 0 || _tx >= _g.lvl_w) return T_SOLID;
    if (_ty < 0 || _ty >= _g.lvl_h) return T_EMPTY;
    return _g.grid[_tx][_ty];
}

function tile_at(_px, _py)
{
    return grid_type(floor(_px / TILE), floor(_py / TILE));
}

function is_blocking(_t)
{
    return _t == T_SOLID || _t == T_CRACK || _t == T_SPEED || _t == T_PIPE;
}

/// True if any tile in the column at _px, between _y1 and _y2, blocks.
function col_blocked(_px, _y1, _y2)
{
    var _tx = floor(_px / TILE);
    for (var _ty = floor(_y1 / TILE); _ty <= floor(_y2 / TILE); _ty++) if (is_blocking(grid_type(_tx, _ty))) return true;
    return false;
}

/// True if any tile in the row at _py, between _x1 and _x2, blocks.
function row_blocked(_py, _x1, _x2)
{
    var _ty = floor(_py / TILE);
    for (var _tx = floor(_x1 / TILE); _tx <= floor(_x2 / TILE); _tx++) if (is_blocking(grid_type(_tx, _ty))) return true;
    return false;
}

function row_oneway(_py, _x1, _x2)
{
    var _ty = floor(_py / TILE);
    for (var _tx = floor(_x1 / TILE); _tx <= floor(_x2 / TILE); _tx++) if (grid_type(_tx, _ty) == T_ONEWAY) return true;
    return false;
}

/// True if any tile in the row at _py, between _x1 and _x2, is a lava pool (lava levels only:
/// the lava is level with the ground, so it is walked on, not sunk into).
function row_lava(_py, _x1, _x2)
{
    if (!obj_game.lava_pools) return false;
    var _ty = floor(_py / TILE);
    for (var _tx = floor(_x1 / TILE); _tx <= floor(_x2 / TILE); _tx++) if (grid_type(_tx, _ty) == T_SPIKES) return true;
    return false;
}

/// Moves the calling instance by (vx, vy) against the tiles, one axis at a time.
/// The instance needs x, y (centre), hw, hh (half size), vx, vy and drop_through.
/// Sets on_ground, hit_wall (-1, 0 or 1) and hit_ceiling.
function entity_move()
{
    on_ground = false;
    hit_wall = 0;
    hit_ceiling = false;

    var _nx = x + vx;
    if (vx > 0 && col_blocked(_nx + hw, y - hh + 1, y + hh - 1))
    {
        _nx = floor((_nx + hw) / TILE) * TILE - hw - 0.01;
        hit_wall = 1;
        vx = 0;
    }
    else if (vx < 0 && col_blocked(_nx - hw, y - hh + 1, y + hh - 1))
    {
        _nx = (floor((_nx - hw) / TILE) + 1) * TILE + hw + 0.01;
        hit_wall = -1;
        vx = 0;
    }
    x = _nx;

    var _ny = y + vy;
    if (vy >= 0)
    {
        var _foot_old = y + hh;
        var _foot = _ny + hh;
        var _row_top = floor(_foot / TILE) * TILE;
        var _land = row_blocked(_foot, x - hw + 1, x + hw - 1);
        // One-way logs: only land on them from above, unless dropping through.
        if (!_land && !drop_through && _foot_old <= _row_top + 0.5) _land = row_oneway(_foot, x - hw + 1, x + hw - 1);
        // Lava pools: their surface is a floor (it burns: see touching_spikes).
        if (!_land && _foot_old <= _row_top + 0.5) _land = row_lava(_foot, x - hw + 1, x + hw - 1);
        if (_land)
        {
            _ny = _row_top - hh;
            vy = 0;
            on_ground = true;
        }
    }
    else if (row_blocked(_ny - hh, x - hw + 1, x + hw - 1))
    {
        _ny = (floor((_ny - hh) / TILE) + 1) * TILE + hh + 0.01;
        vy = 0;
        hit_ceiling = true;
    }
    y = _ny;
}

/// True if the point (_px, _py) is in water.
/// True if the point (_px, _py) is in sticky mud (the swamps).
function mud_at(_px, _py)
{
    var _g = obj_game;
    if (!variable_instance_exists(_g, "mud")) return false;
    var _tx = floor(_px / TILE);
    var _ty = floor(_py / TILE);
    if (_tx < 0 || _ty < 0 || _tx >= _g.lvl_w || _ty >= _g.lvl_h) return false;
    return _g.mud[_tx][_ty];
}

function water_at(_px, _py)
{
    var _g = obj_game;
    var _tx = floor(_px / TILE);
    var _ty = floor(_py / TILE);
    if (_tx < 0 || _ty < 0 || _tx >= _g.lvl_w || _ty >= _g.lvl_h) return false;
    return _g.water[_tx][_ty];
}

/// The current at the point (_px, _py) (a struct with vx, vy), or undefined.
function current_at(_px, _py)
{
    var _c = obj_game.currents;
    for (var _i = 0; _i < array_length(_c); _i++)
    {
        var _k = _c[_i];
        if (_px >= _k.x1 && _px < _k.x2 && _py >= _k.y1 && _py < _k.y2) return _k;
    }
    return undefined;
}

/// True if the calling instance's box overlaps a spike tile, or (lava levels) it stands on lava.
function touching_spikes()
{
    if (tile_at(x - hw + 2, y + hh - 2) == T_SPIKES || tile_at(x + hw - 2, y + hh - 2) == T_SPIKES || tile_at(x, y + hh - 6) == T_SPIKES) return true;
    return obj_game.lava_pools && (tile_at(x - hw + 6, y + hh + 2) == T_SPIKES || tile_at(x + hw - 6, y + hh + 2) == T_SPIKES);
}

/// Moves _value towards _target by at most _step.
function approach(_value, _target, _step)
{
    return (_value < _target) ? min(_value + _step, _target) : max(_value - _step, _target);
}

/// Shortest distance from point (_px, _py) to the segment (_x1, _y1)-(_x2, _y2).
function point_segment_distance(_px, _py, _x1, _y1, _x2, _y2)
{
    var _dx = _x2 - _x1;
    var _dy = _y2 - _y1;
    var _len2 = _dx * _dx + _dy * _dy;
    var _t = (_len2 == 0) ? 0 : clamp(((_px - _x1) * _dx + (_py - _y1) * _dy) / _len2, 0, 1);
    return point_distance(_px, _py, _x1 + _t * _dx, _y1 + _t * _dy);
}

/// Cartoon text with the HUD bitmap font (font_add_sprite_ext), scaled.
function hud_text(_x, _y, _text, _scale = 0.5, _halign = fa_left, _col = c_white, _alpha = 1)
{
    draw_set_font(obj_game.font_hud);
    draw_set_halign(_halign);
    draw_set_valign(fa_top);
    draw_text_transformed_colour(_x, _y, string_upper(_text), _scale, _scale, 0, _col, _col, _col, _col, _alpha);
    draw_set_halign(fa_left);
}

/// True in the browser version (GameMaker's "Opera GX" target, which runs in any browser). It has no
/// online play (browsers have no UDP), no QUIT GAME, no full screen option and no F3 notes.
function web_build() { return os_type == os_operagx; }

/// The title menu's lines (at Christmas, xmas_menu_items adds CHRISTMAS TIME).
function title_menu_items()
{
    var _items = ["1 PLAYER", "2 PLAYERS", "WORDS", "OPTIONS", "ABOUT"];
    if (!web_build()) array_push(_items, "QUIT GAME");
    return xmas_menu_items(_items);
}

/// Plain readable text (Comic Sans MS from Windows) with a dark outline. Coordinates are in
/// the 640 x 360 HUD space; the text itself is drawn at full window resolution so it stays sharp.
function body_text(_x, _y, _text, _col = c_white, _halign = fa_left)
{
    if (os_type == os_ios || web_build())
    {
        // No Comic Sans there: the chat font instead, which comes with the game (its outline is baked in).
        var _w = (_halign == fa_left) ? 0 : rich_text(0, 0, _text, _col, 1, false);
        rich_text(_x - ((_halign == fa_center) ? _w / 2 : _w), _y, _text, _col);
        return;
    }
    var _m = matrix_get(matrix_world);
    matrix_set(matrix_world, matrix_build_identity());
    _x *= 2;
    _y *= 2;
    draw_set_font(obj_game.font_body);
    draw_set_halign(_halign);
    draw_set_valign(fa_top);
    draw_set_colour(make_colour_rgb(16, 26, 64));
    for (var _dx = -2; _dx <= 2; _dx += 2) for (var _dy = -2; _dy <= 2; _dy += 2) if (_dx != 0 || _dy != 0) draw_text(_x + _dx, _y + _dy, _text);
    draw_set_colour(_col);
    draw_text(_x, _y, _text);
    draw_set_halign(fa_left);
    matrix_set(matrix_world, _m);
}

/// Makes a copy of sprite _spr with its red and green colour channels swapped (a green snake
/// becomes a red one; whites, blacks and blues stay as they are). Every frame and the origin
/// are kept. Used to build the red snake's sprites at start-up.
function sprite_swap_red_green(_spr)
{
    var _w = sprite_get_width(_spr);
    var _h = sprite_get_height(_spr);
    var _xo = sprite_get_xoffset(_spr);
    var _yo = sprite_get_yoffset(_spr);
    var _surf = surface_create(_w, _h);
    var _buf = buffer_create(_w * _h * 4, buffer_fixed, 1);

    // Surface bytes are RGBA on some platforms and BGRA on others: find where red lives.
    surface_set_target(_surf);
    draw_clear_alpha(c_red, 1);
    surface_reset_target();
    buffer_get_surface(_buf, _surf, 0);
    var _ri = (buffer_peek(_buf, 0, buffer_u8) > 127) ? 0 : 2;

    var _new = -1;
    for (var _f = 0; _f < sprite_get_number(_spr); _f++)
    {
        // Copy the frame exactly, alpha included.
        surface_set_target(_surf);
        draw_clear_alpha(c_black, 0);
        gpu_set_blendmode_ext(bm_one, bm_zero);
        draw_sprite(_spr, _f, _xo, _yo);
        gpu_set_blendmode(bm_normal);
        surface_reset_target();

        buffer_get_surface(_buf, _surf, 0);
        for (var _i = 0; _i < _w * _h * 4; _i += 4)
        {
            var _r = buffer_peek(_buf, _i + _ri, buffer_u8);
            buffer_poke(_buf, _i + _ri, buffer_u8, buffer_peek(_buf, _i + 1, buffer_u8));
            buffer_poke(_buf, _i + 1, buffer_u8, _r);
        }
        buffer_set_surface(_buf, _surf, 0);

        if (_f == 0) _new = sprite_create_from_surface(_surf, 0, 0, _w, _h, false, false, _xo, _yo);
        else sprite_add_from_surface(_new, _surf, 0, 0, _w, _h, false, false);
    }
    buffer_delete(_buf);
    surface_free(_surf);
    return _new;
}

// ---------- Two players: controls, gamepads and split screen ----------

// Each half of the split screen shows this much of the level (a little more than half of
// the 640 x 360 single view, so the shorter view still shows a good jump's height).
#macro SPLIT_VIEW_W 800
#macro SPLIT_VIEW_H 225

/// The gamepads plugged in now (GameMaker slots 0-11), in slot order.
function gamepads_connected()
{
    var _pads = [];
    for (var _i = 0; _i < gamepad_get_device_count(); _i++) if (gamepad_is_connected(_i)) array_push(_pads, _i);
    return _pads;
}

/// The key set player _pid plays with: "p1" alone (and online, whichever snake this PC plays),
/// "p1" / "p2" with two on one PC.
function control_set(_pid, _players)
{
    return (_players == 1 || _pid == 0) ? "p1" : "p2";
}

/// The controllers player _pid reads (an array; empty if it plays with the keyboard). Alone,
/// or with only one of two players on a controller, every controller plugged in plays for it.
/// With both players on controllers, player 1 gets the first and player 2 the second.
function player_pads(_pid, _players)
{
    if (!set_uses_pad(control_set(_pid, _players))) return [];
    var _pads = gamepads_connected();
    var _dev = obj_game.settings.devices;
    if (_players == 2 && _dev.p1 == "pad" && _dev.p2 == "pad")
    {
        var _k = (_pid == 0) ? 0 : 1;
        return (_k < array_length(_pads)) ? [_pads[_k]] : [];
    }
    return _pads;
}

/// Player _pid's controls this step, as a struct. Each key set plays with the keyboard or with
/// a controller (Options > Change keys), never both: a controller player's buttons don't move a
/// keyboard player's snake, and the other way round. The keys and buttons come from the Options
/// (see key_defaults and pad_defaults in scr_settings); on a controller the left stick moves too.
/// On a phone the touch controls play for player 1 besides (see scr_touch).
function read_controls(_pid, _players)
{
    var _c = { left: false, right: false, down: false, jump_pressed: false, jump_held: false, tongue: false, tongue_held: false, roll_held: false, boost: false, parry: false };
    // While the chat or note box is up, keys are letters, not moves: the snake stands still.
    // So it does while the partner (one player) is thrown and does its job (see scr_buddy).
    if (obj_game.chat_open || obj_game.note_open || instance_exists(obj_game.buddy_focus)) return _c;
    var _set = control_set(_pid, _players);
    if (set_uses_pad(_set))
    {
        var _pads = player_pads(_pid, _players);
        var _b = obj_game.settings.pads[$ _set];
        var _ax = 0;
        var _ay = 0;
        for (var _i = 0; _i < array_length(_pads); _i++)
        {
            var _sx = gamepad_axis_value(_pads[_i], gp_axislh);
            var _sy = gamepad_axis_value(_pads[_i], gp_axislv);
            if (abs(_sx) > abs(_ax)) _ax = _sx;
            if (abs(_sy) > abs(_ay)) _ay = _sy;
        }
        _c.left  = pad_held(_pads, _b.left) || _ax < -0.4;
        _c.right = pad_held(_pads, _b.right) || _ax > 0.4;
        _c.down  = pad_held(_pads, _b.down) || _ay > 0.5;
        _c.jump_pressed = pad_pressed(_pads, _b.jump);
        _c.jump_held    = pad_held(_pads, _b.jump);
        _c.tongue      = pad_pressed(_pads, _b.tongue);
        _c.tongue_held = pad_held(_pads, _b.tongue);
        _c.roll_held = pad_held(_pads, _b.roll);
        _c.boost     = pad_pressed(_pads, _b.boost);
        _c.parry     = pad_pressed(_pads, _b.parry);
        return touch_play(_c, _set);
    }
    var _k = obj_game.settings.keys[$ _set];
    _c.left  = keys_held(_k.left);
    _c.right = keys_held(_k.right);
    _c.down  = keys_held(_k.down);
    _c.jump_pressed = keys_pressed(_k.jump);
    _c.jump_held    = keys_held(_k.jump);
    _c.tongue      = keys_pressed(_k.tongue);
    _c.tongue_held = keys_held(_k.tongue);
    _c.roll_held = keys_held(_k.roll);
    _c.boost     = keys_pressed(_k.boost);
    _c.parry     = keys_pressed(_k.parry);
    return touch_play(_c, _set);
}

/// True if any gamepad pressed button _btn this step.
function any_pad_pressed(_btn)
{
    var _pads = gamepads_connected();
    for (var _i = 0; _i < array_length(_pads); _i++) if (gamepad_button_check_pressed(_pads[_i], _btn)) return true;
    return false;
}

/// True while an Alt key is down. (On Windows it asks the keyboard itself: after Alt+Tab the
/// game can miss Alt coming back up.)
function alt_held() { return (os_type == os_windows) ? keyboard_check_direct(vk_alt) : keyboard_check(vk_alt); }

/// True if Enter was pressed this step on its own: Alt+Enter is for full screen, never an "OK".
/// (On a phone, a tap on OK is Enter.)
function enter_pressed() { return (keyboard_check_pressed(vk_enter) && !alt_held()) || touch_key("ok"); }

/// True if Alt+Enter was pressed this step (full screen on / off).
function alt_enter_pressed() { return !web_build() && keyboard_check_pressed(vk_enter) && alt_held(); }

/// Stops Alt (with Space, which is Jump, or another key) from opening the menu in the corner of
/// the window. That menu is Windows' own, so a small DLL does it: see native/snag_window.c.
function window_alt_menu_off()
{
    if (os_type != os_windows || !file_exists("snag_window.dll")) return false;
    var _f = external_define("snag_window.dll", "snag_alt_menu_off", dll_cdecl, ty_real, 0);
    return external_call(_f) > 0;
}

/// "OK" on the menus: Enter or Space, or A / Start on any gamepad.
function menu_confirm()
{
    return enter_pressed() || keyboard_check_pressed(vk_space) || any_pad_pressed(gp_face1) || any_pad_pressed(gp_start);
}

/// The run state (score, lives, hearts...) of the snake instance _inst. Without one
/// (a creature hit by nothing in particular) it falls back to player 1, or undefined.
function stats_of(_inst)
{
    if (_inst != noone && instance_exists(_inst)) return _inst.stats;
    var _g = obj_game;
    return (array_length(_g.pl) > 0) ? _g.pl[0] : undefined;
}

/// Layer begin script of the sky layer: runs before each view draws, and moves the
/// parallax background layers for that view's camera (each half has its own).
function parallax_for_view()
{
    var _cam = view_camera[view_current];
    obj_game.place_parallax(camera_get_view_x(_cam), camera_get_view_y(_cam));
}

#macro MENU_GREY make_colour_rgb(84, 90, 112)

/// True for a menu's item that can't be chosen on phones and tablets: two players on one screen, and
/// (for now) joining by IP. There two players play online, with a room code. The browser version has
/// no online play, so on a phone it has nothing for two players.
function menu_off(_item)
{
    if (!touch_device()) return false;
    switch (_item)
    {
        case "LOCAL":
        case "PLAY ON THIS PC":
        case "JOIN BY IP":     return true;
        case "2 PLAYERS":
        case "CHRISTMAS TIME": return web_build();
    }
    return false;
}

/// A vertical menu of _items (strings) centred on _x from _y down, _gap apart; item _sel is
/// highlighted between two blinking arrows. Items that menu_off() are grey.
function menu_list(_x, _y, _items, _sel, _gap = 26, _scale = 0.5)
{
    var _blink = (obj_game.frame div 25) mod 2 == 0;
    var _gold = make_colour_rgb(255, 230, 120);
    var _dim = make_colour_rgb(150, 160, 200);
    for (var _i = 0; _i < array_length(_items); _i++)
    {
        var _iy = _y + _i * _gap;
        var _on = _i == _sel;
        hud_text(_x, _iy, _items[_i], _scale, fa_center, menu_off(_items[_i]) ? MENU_GREY : (_on ? _gold : _dim));
        touch_item(_x - 130, _iy - 5, _x + 130, _iy - 5 + _gap, _i, _sel);
        if (_on)
        {
            draw_set_font(obj_game.font_hud);
            var _w = string_width(string_upper(_items[_i])) * _scale / 2;
            var _h = string_height("A") * _scale / 2;
            var _col = _blink ? c_white : make_colour_rgb(190, 210, 255);
            var _bob = sin(obj_game.frame * 0.15) * 2;
            title_arrow(_x - _w - 18 - _bob, _iy + _h, 1, _col);
            title_arrow(_x + _w + 18 + _bob, _iy + _h, -1, _col);
        }
    }
}

/// A dark see-through panel behind a menu's text, so it reads well over the scenery.
function menu_panel(_x1, _y1, _x2, _y2)
{
    draw_set_colour(make_colour_rgb(10, 16, 44));
    draw_set_alpha(0.72);
    draw_roundrect_ext(_x1, _y1, _x2, _y2, 14, 14, false);
    draw_set_alpha(1);
    draw_set_colour(make_colour_rgb(70, 90, 170));
    draw_roundrect_ext(_x1, _y1, _x2, _y2, 14, 14, true);
    draw_set_colour(c_white);
}

/// A small arrow on the title screen pointing left (_dir -1) or right (1), centred on (_x, _y).
function title_arrow(_x, _y, _dir, _col)
{
    draw_set_colour(make_colour_rgb(16, 26, 64));
    draw_triangle(_x - _dir * 8, _y - 10, _x - _dir * 8, _y + 10, _x + _dir * 10, _y, false);
    draw_set_colour(_col);
    draw_triangle(_x - _dir * 6, _y - 7, _x - _dir * 6, _y + 7, _x + _dir * 7, _y, false);
    draw_set_colour(c_white);
}

/// Sprite _spr's Collision Mask, as set in the Sprite Editor: half its width and height, and
/// where its middle is from the sprite's origin (dx, dy).
function mask_box(_spr)
{
    var _l = sprite_get_bbox_left(_spr), _r = sprite_get_bbox_right(_spr) + 1;
    var _t = sprite_get_bbox_top(_spr), _b = sprite_get_bbox_bottom(_spr) + 1;
    return { hw: (_r - _l) / 2, hh: (_b - _t) / 2, dx: (_l + _r) / 2 - sprite_get_xoffset(_spr), dy: (_t + _b) / 2 - sprite_get_yoffset(_spr) };
}

/// Draws a collision box in colour _col: its middle (_x, _y), half its width and height.
/// (For the Developer option "Show collision boxes": see obj_game's Draw End.)
function draw_hit_box(_x, _y, _hw, _hh, _col)
{
    var _x1 = _x - _hw, _y1 = _y - _hh, _x2 = _x + _hw, _y2 = _y + _hh;
    draw_set_colour(_col);
    draw_set_alpha(0.3);
    draw_rectangle(_x1, _y1, _x2, _y2, false);
    draw_set_alpha(1);
    // The outline, just inside the box, with a dark edge just outside it: it shows on any picture.
    for (var _i = 0; _i < 2; _i++)
    {
        var _o = (_i == 0) ? 1 : 0;     // how far outside the box this ring starts
        draw_set_colour((_i == 0) ? c_black : _col);
        draw_rectangle(_x1 - _o, _y1 - _o, _x2 + _o, _y1 - _o + 1, false);
        draw_rectangle(_x1 - _o, _y2 + _o - 1, _x2 + _o, _y2 + _o, false);
        draw_rectangle(_x1 - _o, _y1 - _o, _x1 - _o + 1, _y2 + _o, false);
        draw_rectangle(_x2 + _o - 1, _y1 - _o, _x2 + _o, _y2 + _o, false);
    }
}

/// Sets _name on this instance to _value, unless its Creation Code (Room Editor) already did.
function setting(_name, _value)
{
    if (!variable_instance_exists(id, _name)) variable_instance_set(id, _name, _value);
}
